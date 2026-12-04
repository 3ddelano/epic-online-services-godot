import re
from dataclasses import dataclass, field

DECLARATION = re.compile(r"^(?:static\s+)?(signal|var|func|const|enum)\b\s*([A-Za-z_]\w*)?")
ANNOTATION = re.compile(r"^(?:@\w+(?:\([^)]*\))?\s*)+")
CLASS_NAME = re.compile(r"^class_name\s+(\w+)(?:\s+extends\s+(\S+))?")
EXTENDS = re.compile(r"^extends\s+(\S+)")
INNER_CLASS = re.compile(r"^class\s+(\w+)(?:\s+extends\s+([^:\s]+))?\s*:\s*$")
DOC_TAG = re.compile(r"^@(deprecated|experimental|tutorial)\b(?:\([^)]*\))?:?\s*(.*)$")
OPENERS = "([{"
CLOSERS = {")": "(", "]": "[", "}": "{"}


class GdScriptError(Exception):
    pass


@dataclass
class Doc:
    lines: list
    line: int
    deprecated: str = None
    experimental: str = None

    def text(self):
        return "\n".join(self.lines).strip("\n")


@dataclass
class EnumValue:
    name: str
    value: str
    doc: Doc


@dataclass
class Member:
    kind: str
    name: str
    declaration: str
    doc: Doc
    line: int
    params: list = field(default_factory=list)
    values: list = field(default_factory=list)


@dataclass
class Script:
    path: str
    class_name: str
    extends: str
    doc: Doc
    members: list
    inner: list = field(default_factory=list)
    owner: str = None

    def public(self, kind=None):
        return [m for m in self.members if not m.name.startswith("_") and kind in (None, m.kind)]

    def has(self, kind, name):
        if kind == "constant":
            enums = self.public("enum")
            values = {v.name for e in enums for v in e.values} | {f"{e.name}.{v.name}" for e in enums for v in e.values}
            return name in values or any(m.name == name for m in self.public("const"))
        kind = {"method": "func", "member": "var"}.get(kind, kind)
        return any(m.name == name for m in self.public(kind))


def _scan(code, stack, path, number):
    quote = None
    i = 0
    while i < len(code):
        c = code[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == quote:
                quote = None
        elif c in "\"'":
            quote = c
        elif c == "#":
            return i
        elif c in OPENERS:
            stack.append(c)
        elif c in CLOSERS:
            if not stack or stack.pop() != CLOSERS[c]:
                raise GdScriptError(f"{path}:{number}: unbalanced '{c}'")
        i += 1
    return len(code)


def _split(line, stack, path, number):
    end = _scan(line, stack, path, number)
    return line[:end].rstrip(), line[end:]


def _doc(lines, line, path):
    doc = Doc([], line)
    in_block = False
    for raw in lines:
        text = raw[1:] if raw.startswith(" ") else raw
        stripped = text.strip()
        tag = None if in_block else DOC_TAG.match(stripped)
        if tag:
            kind, rest = tag.groups()
            if kind == "tutorial":
                raise GdScriptError(f"{path}:{line}: @tutorial is not supported, link with [url] instead")
            setattr(doc, kind, rest.strip())
            continue
        in_block = (in_block or "[codeblock" in stripped) and "[/codeblock]" not in stripped
        doc.lines.append(text.rstrip())
    return doc


def _statement(lines, start, first, path):
    stack = []
    codes = []
    comment = ""
    i = start
    while True:
        code, comment = _split(first if i == start else lines[i], stack, path, i + 1)
        codes.append(code)
        i += 1
        if not stack and not code.endswith("\\"):
            return codes, comment, i
        if i >= len(lines):
            raise GdScriptError(f"{path}:{start + 1}: statement is never closed")


def _split_top(text):
    parts = []
    depth = 0
    current = ""
    for c in text:
        if c == "," and depth == 0:
            parts.append(current)
            current = ""
            continue
        depth += (c in OPENERS) - (c in CLOSERS)
        current += c
    return [p.strip() for p in [*parts, current] if p.strip()]


def _params(text):
    start = text.index("(")
    depth = 0
    for end in range(start, len(text)):
        depth += (text[end] in OPENERS) - (text[end] in CLOSERS)
        if depth == 0:
            break
    names = [re.match(r"[A-Za-z_]\w*", p).group(0) for p in _split_top(text[start + 1:end])]
    return names, end


def _one_line(codes):
    text = " ".join(c.strip() for c in codes)
    return re.sub(r"\(\s+", "(", re.sub(r",?\s+\)", ")", text))


def _function(codes, path, number):
    text = _one_line(codes)
    names, close = _params(text)
    colon = text.find(":", close)
    if colon < 0:
        raise GdScriptError(f"{path}:{number}: function declaration has no ':'")
    return text[:colon].rstrip(), names


def _block(codes):
    if codes[-1].endswith(":"):
        codes = [*codes[:-1], codes[-1][:-1].rstrip()]
    rest = [c for c in codes[1:] if c.strip()]
    indent = min((len(c) - len(c.lstrip("\t ")) for c in rest), default=0)
    return "\n".join([codes[0].strip(), *(c[indent:].rstrip() for c in codes[1:])])


def _enum_values(lines, start, path):
    stack = []
    pending = []
    entries = []
    for offset, raw in enumerate(lines):
        number = start + offset + 1
        before = len(stack)
        code, comment = _split(raw, stack, path, number)
        if not code.strip():
            if comment.startswith("##"):
                pending.append(comment[2:])
            continue
        segment = code
        if before == 0 and "{" in segment:
            segment = segment[segment.index("{") + 1:]
        if not stack and "}" in segment:
            segment = segment[:segment.rindex("}")]
        parts = _split_top(segment)
        for index, part in enumerate(parts):
            docs = pending if index == 0 else []
            if index == len(parts) - 1 and comment.startswith("##"):
                docs = [*docs, comment[2:]]
            entries.append((number, part, docs))
        pending = []
    values = []
    counter = 0
    for number, part, docs in entries:
        name, _, value = (s.strip() for s in part.partition("="))
        if value:
            counter = int(value, 0) if re.fullmatch(r"-?(0x[0-9a-fA-F]+|\d+)", value) else None
        values.append(EnumValue(name, value or ("" if counter is None else str(counter)), _doc(docs, number, path)))
        counter = None if counter is None else counter + 1
    return values


def parse(text, path):
    lines = text.splitlines()
    members = []
    class_name = extends = None
    class_doc = Doc([], 1)
    inner_classes = []
    pending = []
    pending_line = 0
    header = True
    i = 0
    while i < len(lines):
        raw = lines[i]
        if raw[:1] in ("\t", " ") or not raw.strip() or (raw.startswith("#") and not raw.startswith("##")):
            pending = []
            i += 1
            continue
        if raw.startswith("##"):
            pending_line = pending_line if pending else i + 1
            pending.append(raw[2:])
            i += 1
            continue
        code = ANNOTATION.sub("", raw)
        heading = CLASS_NAME.match(code) or EXTENDS.match(code)
        if heading or not code.strip():
            if heading and header and pending:
                class_doc = _doc(pending, pending_line, path)
            if heading and heading.re is CLASS_NAME:
                class_name, extends = heading.group(1), heading.group(2) or extends
            elif heading:
                extends = heading.group(1)
            pending = [] if heading else pending
            i += 1
            continue
        header = False
        inner = INNER_CLASS.match(code)
        if inner:
            end = i + 1
            while end < len(lines) and (lines[end][:1] in ("\t", " ") or not lines[end].strip()):
                end += 1
            body = "\n".join(line[1:] if line[:1] == "\t" else line.lstrip(" ") for line in lines[i + 1:end])
            script = parse(body, path)
            script.class_name, script.extends = inner.group(1), inner.group(2)
            script.doc = _doc(pending, pending_line, path) if pending else Doc([], i + 1)
            _shift(script, i + 1)
            inner_classes.append(script)
            pending = []
            i = end
            continue
        decl = DECLARATION.match(code)
        start = i
        codes, comment, i = _statement(lines, start, code, path)
        if not decl:
            pending = []
            continue
        kind, name = decl.groups()
        docs = [*pending, *([comment[2:]] if comment.startswith("##") and kind in ("var", "const") else [])]
        doc = _doc(docs, pending_line if pending else start + 1, path)
        pending = []
        member = Member(kind, name or "", "", doc, start + 1)
        if kind == "func":
            member.declaration, member.params = _function(codes, path, start + 1)
        elif kind == "signal":
            member.declaration = _one_line(codes)
            member.params = _params(member.declaration)[0] if "(" in member.declaration else []
        elif kind == "enum":
            member.declaration = _block([c for c in codes if c.strip()])
            member.values = _enum_values(lines[start:i], start, path)
        else:
            member.declaration = _block(codes)
        if not name and kind != "enum":
            raise GdScriptError(f"{path}:{start + 1}: {kind} has no name")
        if kind == "enum" and not name:
            members += [Member("const", v.name, f"const {v.name} = {v.value}", v.doc, start + 1) for v in member.values]
        else:
            members.append(member)
    script = Script(path, class_name, extends, class_doc, members, inner_classes)
    for inner in inner_classes:
        inner.owner = class_name
    return script


def _shift(script, offset):
    for member in script.members:
        member.line += offset
        member.doc.line += offset
        for value in member.values:
            value.doc.line += offset
