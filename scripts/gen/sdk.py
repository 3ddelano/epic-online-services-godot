import re
from dataclasses import dataclass
from pathlib import Path

COMMENT_OR_STRING = re.compile(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*', re.S)
FUNCTION = re.compile(r"EOS_DECLARE_FUNC\(([^)]+)\)\s+(\w+)\s*\(([^;]*?)\)\s*;")
STRUCT = re.compile(r"EOS_STRUCT\(\s*(\w+)\s*,\s*\((.*?)\)\s*\)\s*;", re.S)
CALLBACK = re.compile(r"EOS_DECLARE_CALLBACK\(\s*(\w+)\s*,\s*const\s+(\w+)\s*\*\s*\w+\s*\)\s*;")
DEFINE = re.compile(r"^[ \t]*#define[ \t]+(\w+)[ \t]+(.+?)[ \t]*$", re.M)
UNION = re.compile(r"union\s*\{[^{}]*\}\s*(\w+)")
DECLARATION = re.compile(r"(.*?)\s*\b(\w+)\s*(\[[^\]]+\])?")
DIRECTIVE = re.compile(r"^[ \t]*#(?:[^\n]*\\\n)*[^\n]*", re.M)


class SdkError(Exception):
    pass


@dataclass(frozen=True)
class Variable:
    type: str
    name: str


@dataclass(frozen=True)
class Function:
    name: str
    result: str
    params_text: str
    params: tuple


@dataclass(frozen=True)
class Struct:
    name: str
    fields: tuple

    def field(self, name):
        return next((f for f in self.fields if f.name == name), None)


@dataclass(frozen=True)
class Sdk:
    functions: dict
    structs: dict
    callbacks: dict
    defines: dict

    def function(self, name):
        if name not in self.functions:
            raise SdkError(f"{name} is not declared in the EOS SDK headers")
        return self.functions[name]

    def struct(self, name):
        if name not in self.structs:
            raise SdkError(f"{name} is not declared in the EOS SDK headers")
        return self.structs[name]

    def define(self, name):
        if name not in self.defines:
            raise SdkError(f"{name} is not defined in the EOS SDK headers")
        return self.defines[name]


def normalize_type(text):
    text = " ".join(text.split())
    text = re.sub(r"\s*\*", "*", text)
    return re.sub(r"\*(?=\w)", "* ", text)


def strip_comments(source):
    return COMMENT_OR_STRING.sub(lambda m: m.group(0) if m.group(0).startswith('"') else " ", source)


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


def _add(table, name, value, where):
    if name in table and table[name] != value:
        raise SdkError(f"{where}: {name} is declared twice with different contents")
    table[name] = value


def load(include_dir):
    include_dir = Path(include_dir)
    headers = sorted([*include_dir.glob("*.h"), *include_dir.glob("*.inl")])
    if not headers:
        raise SdkError(f"no EOS SDK headers in {include_dir}, extract the SDK as described in AGENTS.md")
    functions, structs, callbacks, defines = {}, {}, {}, {}
    for header in headers:
        raw = header.read_text(encoding="utf-8")
        stripped = strip_comments(raw)
        source = DIRECTIVE.sub("", stripped)
        where = header.name
        found = FUNCTION.findall(source)
        if len(found) != source.count("EOS_DECLARE_FUNC("):
            raise SdkError(f"{where}: some EOS_DECLARE_FUNC declarations did not parse")
        for result, name, params in found:
            _add(functions, name, Function(name, normalize_type(result), " ".join(params.split()), _params(params, f"{where}:{name}")), where)
        found = STRUCT.findall(source)
        if len(found) != source.count("EOS_STRUCT("):
            raise SdkError(f"{where}: some EOS_STRUCT declarations did not parse")
        for name, body in found:
            body = UNION.sub(lambda m: f"union {m.group(1)}", body)
            fields = tuple(_declaration(f, f"{where}:{name}") for f in body.split(";") if f.strip())
            _add(structs, name, Struct(name, fields), where)
        found = CALLBACK.findall(source)
        if len(found) != source.count("EOS_DECLARE_CALLBACK("):
            raise SdkError(f"{where}: some EOS_DECLARE_CALLBACK declarations did not parse")
        for name, info in found:
            _add(callbacks, name, info, where)
        for name, value in DEFINE.findall(stripped):
            defines.setdefault(name, value)
    return Sdk(functions, structs, callbacks, defines)
