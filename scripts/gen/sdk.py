import re
from dataclasses import dataclass, field
from pathlib import Path

import clang.cindex as cindex

TYPEDEF_USE = re.compile(r"(const )?(\w+)(\*)?")
DOC_COMMENT = re.compile(r"/\*\*(.*?)\*/", re.S)


class SdkError(Exception):
    pass


@dataclass(frozen=True)
class Variable:
    type: str
    name: str
    members: tuple = ()


@dataclass(frozen=True)
class Function:
    name: str
    result: str
    params_text: str
    params: tuple
    doc: tuple = ()
    header: str = field(default="", compare=False)


@dataclass(frozen=True)
class Signature:
    result: str
    info: str
    params: tuple


@dataclass(frozen=True)
class Struct:
    name: str
    fields: tuple
    api_version: str | None = None

    def field(self, name):
        return next((f for f in self.fields if f.name == name), None)


@dataclass(frozen=True)
class EnumMember:
    name: str
    value: str | None


@dataclass(frozen=True)
class Sdk:
    functions: dict
    structs: dict
    callbacks: dict
    defines: dict
    enums: dict
    typedefs: dict
    macro_enums: frozenset = frozenset()
    signatures: dict = field(default_factory=dict)

    def function(self, name):
        if name not in self.functions:
            raise SdkError(f"{name} is not declared in the EOS SDK headers")
        return self.functions[name]

    def struct(self, name):
        if name not in self.structs:
            raise SdkError(f"{name} is not declared in the EOS SDK headers")
        return self.structs[name]

    def enum(self, name):
        if name not in self.enums:
            raise SdkError(f"{name} is not declared in the EOS SDK headers")
        return self.enums[name]

    def resolve(self, c_type):
        match = TYPEDEF_USE.fullmatch(c_type)
        if not match or match.group(2) not in self.typedefs:
            return c_type
        const, name, pointer = match.groups()
        base = self.typedefs[name]
        if not pointer:
            return base
        return normalize_type(f"{base} const*" if const and base.endswith("*") else f"{const or ''}{base}*")

    def define(self, name):
        if name not in self.defines:
            raise SdkError(f"{name} is not defined in the EOS SDK headers")
        return self.defines[name]


def normalize_type(text):
    text = " ".join(text.split())
    text = re.sub(r"\s*\*", "*", text)
    return re.sub(r"\*(?=\w)", "* ", text)


def _doc(text):
    comments = DOC_COMMENT.findall(text)
    if not comments:
        return ()
    lines = [re.sub(r"^\s*\*?\s?", "", line).rstrip() for line in comments[-1].split("\n")]
    while lines and not lines[0].strip():
        lines = lines[1:]
    while lines and not lines[-1].strip():
        lines = lines[:-1]
    return tuple(line.strip() for line in lines)


FAKE_DIR = "/eosg-gen-system"
FAKE_HEADERS = {
    "stddef.h": "typedef unsigned long size_t;\n#define NULL ((void*)0)\n",
    "stdint.h": "".join(f"typedef {c} {n};\n" for n, c in (
        ("int8_t", "signed char"), ("uint8_t", "unsigned char"), ("int16_t", "short"), ("uint16_t", "unsigned short"),
        ("int32_t", "int"), ("uint32_t", "unsigned int"), ("int64_t", "long long"), ("uint64_t", "unsigned long long"),
        ("intptr_t", "long"), ("uintptr_t", "unsigned long"))),
}
API_LATEST = re.compile(r"\bEOS_\w+_API_LATEST\b")
PADDING = re.compile(r"^__\w+_PAD_INT32__$")
CALLBACK_INFO = re.compile(r"^const (\w+) \*$")


def _type(t):
    return normalize_type(t.spelling)


def _field(cursor):
    declaration = cursor.type.get_declaration()
    if declaration.kind == cindex.CursorKind.UNION_DECL and declaration.is_anonymous():
        return Variable("union", cursor.spelling, tuple(Variable(_type(m.type), m.spelling) for m in cursor.type.get_fields()))
    return Variable(_type(cursor.type), cursor.spelling)


def _macro_value(cursor):
    tokens = list(cursor.get_tokens())
    if len(tokens) < 2:
        return None
    name, first = tokens[0].extent.end, tokens[1].extent.start
    if tokens[1].spelling == "(" and (name.line, name.column) == (first.line, first.column):
        return None
    text = tokens[1].spelling
    for previous, token in zip(tokens[1:], tokens[2:]):
        end, start = previous.extent.end, token.extent.start
        text += ("" if (end.line, end.column) == (start.line, start.column) else " ") + token.spelling
    return text


def load(include_dir):
    include_dir = Path(include_dir).resolve()
    headers = sorted(include_dir.glob("*.h"))
    if not headers:
        raise SdkError(f"no EOS SDK headers in {include_dir}, extract the SDK as described in AGENTS.md")
    source = "".join(f'#include "{h.name}"\n' for h in headers if "#pragma once" in h.read_text(encoding="utf-8"))
    unsaved = [("eosg_all.c", source), *((f"{FAKE_DIR}/{name}", text) for name, text in FAKE_HEADERS.items())]
    tu = cindex.Index.create().parse("eosg_all.c", args=["-x", "c", "-std=c11", "-target", "x86_64-unknown-linux-gnu", "-nostdinc", f"-I{FAKE_DIR}", f"-I{include_dir}", "-fparse-all-comments"],
                                     unsaved_files=unsaved, options=cindex.TranslationUnit.PARSE_DETAILED_PROCESSING_RECORD)
    errors = [str(d) for d in tu.diagnostics if d.severity >= cindex.Diagnostic.Error]
    if errors:
        raise SdkError("the EOS SDK headers did not parse: " + "; ".join(errors[:5]))
    functions, structs, callbacks, defines, enums, typedefs, signatures = {}, {}, {}, {}, {}, {}, {}
    for cursor in tu.cursor.get_children():
        location = cursor.location.file
        if location is None or Path(location.name).resolve().parent != include_dir:
            continue
        header = Path(location.name).name
        kind = cursor.kind
        if kind == cindex.CursorKind.FUNCTION_DECL and cursor.spelling.startswith("EOS_"):
            params = tuple(Variable(_type(a.type), a.spelling) for a in cursor.get_arguments())
            text = ", ".join(f"{p.type} {p.name}" for p in params)
            functions[cursor.spelling] = Function(cursor.spelling, _type(cursor.result_type), text, params,
                                                  _doc(cursor.raw_comment or ""), header)
        elif kind == cindex.CursorKind.MACRO_DEFINITION:
            value = _macro_value(cursor)
            if value is not None:
                defines.setdefault(cursor.spelling, value)
        elif kind == cindex.CursorKind.TYPEDEF_DECL:
            name = cursor.spelling
            underlying = cursor.underlying_typedef_type
            declaration = underlying.get_declaration()
            if declaration.kind == cindex.CursorKind.STRUCT_DECL and declaration.is_definition():
                fields = [f for f in declaration.get_children() if f.kind == cindex.CursorKind.FIELD_DECL]
                versions = {v for f in fields if f.spelling == "ApiVersion" for v in API_LATEST.findall(f.raw_comment or "")}
                structs[name] = Struct(name, tuple(_field(f) for f in fields), versions.pop() if len(versions) == 1 else None)
            elif declaration.kind == cindex.CursorKind.ENUM_DECL:
                enums[name] = tuple(EnumMember(m.spelling, str(m.enum_value)) for m in declaration.get_children()
                                    if m.kind == cindex.CursorKind.ENUM_CONSTANT_DECL and not PADDING.match(m.spelling))
            elif underlying.get_canonical().kind == cindex.TypeKind.POINTER and underlying.get_canonical().get_pointee().kind == cindex.TypeKind.FUNCTIONPROTO:
                proto = underlying.get_canonical().get_pointee()
                args = [a.spelling for a in proto.argument_types()]
                params = [c for c in cursor.get_children() if c.kind == cindex.CursorKind.PARM_DECL]
                match = CALLBACK_INFO.match(params[0].type.spelling if params else "")
                if proto.get_result().kind == cindex.TypeKind.VOID and len(args) == 1 and match:
                    callbacks[name] = match.group(1)
                if match:
                    result = normalize_type(underlying.get_pointee().get_result().spelling)
                    signatures[name] = Signature(result, match.group(1), tuple(Variable(_type(p.type), p.spelling) for p in params[1:]))
            else:
                spelling = normalize_type(underlying.spelling)
                if (re.fullmatch(r"\w+", spelling) or spelling == "const char*") and spelling != name and not spelling.startswith("struct"):
                    typedefs[name] = spelling
    return Sdk(functions, structs, callbacks, defines, enums, typedefs, frozenset(), signatures)
