import re
from dataclasses import dataclass, field, replace
from pathlib import Path

COMMENT_OR_STRING = re.compile(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*', re.S)
FUNCTION = re.compile(r"EOS_DECLARE_FUNC\(([^)]+)\)\s+(\w+)\s*\(([^;]*?)\)\s*;")
STRUCT = re.compile(r"EOS_STRUCT\(\s*(\w+)\s*,\s*\((.*?)\)\s*\)\s*;", re.S)
ENUM = re.compile(r"EOS_ENUM\(\s*(\w+)\s*,(.*?)\)\s*;", re.S)
MACRO_ENUM = re.compile(r"EOS_ENUM_START\(\s*(\w+)\s*\)")
ENUM_MEMBER = re.compile(r"(\w+)(?:\s*=\s*(.+?))?")
CALLBACK = re.compile(r"EOS_DECLARE_CALLBACK\(\s*(\w+)\s*,\s*const\s+(\w+)\s*\*\s*\w+\s*\)\s*;")
DEFINE = re.compile(r"^[ \t]*#define[ \t]+(\w+)[ \t]+(.+?)[ \t]*$", re.M)
UNION = re.compile(r"union\s*\{([^{}]*)\}\s*(\w+)")
DECLARATION = re.compile(r"(.*?)\s*\b(\w+)\s*(\[[^\]]+\])?")
TYPEDEF = re.compile(r"\btypedef\s+(const\s+char\s*\*|\w+)\s*\b(\w+)\s*;")
TYPEDEF_USE = re.compile(r"(const )?(\w+)(\*)?")
DIRECTIVE = re.compile(r"^[ \t]*#(?:[^\n]*\\\n)*[^\n]*", re.M)
DOC_COMMENT = re.compile(r"/\*\*(.*?)\*/", re.S)


class SdkError(Exception):
    pass


@dataclass(frozen=True)
class Variable:
    type: str
    name: str
    members: tuple = ()
    doc: tuple = field(default=(), compare=False)


@dataclass(frozen=True)
class Function:
    name: str
    result: str
    params_text: str
    params: tuple
    doc: tuple = ()
    header: str = field(default="", compare=False)


@dataclass(frozen=True)
class Struct:
    name: str
    fields: tuple

    def field(self, name):
        return next((f for f in self.fields if f.name == name), None)


@dataclass(frozen=True)
class EnumMember:
    name: str
    value: str | None
    doc: tuple = ()


@dataclass(frozen=True)
class Sdk:
    functions: dict
    structs: dict
    callbacks: dict
    defines: dict
    enums: dict
    typedefs: dict
    macro_enums: frozenset = frozenset()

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


def _blank(text):
    return re.sub(r"[^\n]", " ", text)


def strip_comments(source):
    return COMMENT_OR_STRING.sub(lambda m: m.group(0) if m.group(0).startswith('"') else _blank(m.group(0)), source)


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


def _function_doc(raw, start, end):
    comments = list(DOC_COMMENT.finditer(raw, start, end))
    if not comments or raw[comments[-1].end():end].strip():
        return ()
    return _doc(comments[-1].group(0))


def _field_docs(raw, stripped):
    docs, start, depth = {}, 0, 0
    for i, char in enumerate(stripped):
        depth += {"{": 1, "}": -1}.get(char, 0)
        if char != ";" or depth:
            continue
        names = re.findall(r"(\w+)\s*(?:\[[^\]]*\])?\s*$", stripped[start:i])
        if names:
            brace = stripped.find("{", start, i)
            docs[names[0]] = _doc(raw[start:brace if brace != -1 else i])
        start = i + 1
    return docs


def _declaration(text, where):
    text = " ".join(text.split())
    match = DECLARATION.fullmatch(text)
    if not match or not match.group(1):
        raise SdkError(f"{where}: cannot parse declaration {text!r}")
    type_ = normalize_type(match.group(1)) + (match.group(3) or "")
    return Variable(type_, match.group(2))


def _params(text, where):
    stripped = " ".join(text.split())
    if stripped in ("", "void"):
        return ()
    return tuple(_declaration(p, where) for p in stripped.split(","))


def _union(match, unions, where):
    body, name = match.groups()
    unions[name] = tuple(_declaration(f, f"{where}.{name}") for f in body.split(";") if f.strip())
    return f"union {name}"


def _enum_members(body, raw, where):
    members, start = [], 0
    for part in body.split(","):
        end = start + len(part)
        text = " ".join(part.split())
        if text:
            match = ENUM_MEMBER.fullmatch(text)
            if not match:
                raise SdkError(f"{where}: cannot parse enum member {text!r}")
            members.append(EnumMember(match.group(1), match.group(2), _doc(raw[start:end])))
        start = end + 1
    return tuple(members)


def _add(table, name, value, where):
    if name in table and table[name] != value:
        raise SdkError(f"{where}: {name} is declared twice with different contents")
    table[name] = value


def load(include_dir):
    include_dir = Path(include_dir)
    headers = sorted([*include_dir.glob("*.h"), *include_dir.glob("*.inl")])
    if not headers:
        raise SdkError(f"no EOS SDK headers in {include_dir}, extract the SDK as described in AGENTS.md")
    functions, structs, callbacks, defines, enums, typedefs, macro_enums = {}, {}, {}, {}, {}, {}, set()
    for header in headers:
        raw = header.read_text(encoding="utf-8")
        stripped = strip_comments(raw)
        source = DIRECTIVE.sub(lambda m: _blank(m.group(0)), stripped)
        where = header.name
        found = list(FUNCTION.finditer(source))
        if len(found) != source.count("EOS_DECLARE_FUNC("):
            raise SdkError(f"{where}: some EOS_DECLARE_FUNC declarations did not parse")
        previous = 0
        for match in found:
            result, name, params = match.groups()
            doc = _function_doc(raw, previous, match.start())
            previous = match.end()
            _add(functions, name, Function(name, normalize_type(result), " ".join(params.split()), _params(params, f"{where}:{name}"), doc, where), where)
        found = list(STRUCT.finditer(source))
        if len(found) != source.count("EOS_STRUCT("):
            raise SdkError(f"{where}: some EOS_STRUCT declarations did not parse")
        for match in found:
            name, body = match.groups()
            unions = {}
            body = UNION.sub(lambda m: _union(m, unions, f"{where}:{name}"), body)
            fields = tuple(_declaration(f, f"{where}:{name}") for f in body.split(";") if f.strip())
            fields = tuple(replace(f, members=unions[f.name]) if f.type == "union" else f for f in fields)
            docs = _field_docs(raw[match.start(2):match.end(2)], stripped[match.start(2):match.end(2)])
            fields = tuple(replace(f, doc=docs.get(f.name, ())) for f in fields)
            _add(structs, name, Struct(name, fields), where)
        found = CALLBACK.findall(source)
        if len(found) != source.count("EOS_DECLARE_CALLBACK("):
            raise SdkError(f"{where}: some EOS_DECLARE_CALLBACK declarations did not parse")
        for name, info in found:
            _add(callbacks, name, info, where)
        found = list(ENUM.finditer(source))
        if len(found) != source.count("EOS_ENUM("):
            raise SdkError(f"{where}: some EOS_ENUM declarations did not parse")
        for match in found:
            name, body = match.groups()
            members = _enum_members(body, raw[match.start(2):match.end(2)], f"{where}:{name}")
            _add(enums, name, members, where)
        macro_enums.update(MACRO_ENUM.findall(source))
        for base, name in TYPEDEF.findall(source):
            _add(typedefs, name, normalize_type(base), where)
        for name, value in DEFINE.findall(stripped):
            defines.setdefault(name, value)
    return Sdk(functions, structs, callbacks, defines, enums, typedefs, frozenset(macro_enums))
