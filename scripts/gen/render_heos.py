import json
import re
from dataclasses import dataclass, field

import gdscript
from gdscript import GdScriptError

ADDON = ("sample", "addons", "epic-online-services-godot")
DOCS = ("docs", "docs")
PAGES_DIR = "heos"
INDEX = "heos-reference.md"
AUTOLOAD = re.compile(r'"(\w+)"\s*[,:]\s*"res://addons/epic-online-services-godot/heos/([\w.]+)"')
TAG = re.compile(r"\[([^\[\]\n]*)\]")
CLASS_REF = re.compile(r"@?[A-Za-z_]\w*(\.[A-Za-z_]\w*)*")
CONSTANT_NAME = re.compile(r"[A-Z0-9]+(_[A-Z0-9]+)+")
LOWERCASE_TYPES = ("bool", "int", "float")
REF_KINDS = ("method", "signal", "member", "constant", "enum", "param")
KIND_NAMES = {"var": "property", "func": "method", "signal": "signal", "enum": "enum", "const": "constant"}
SECTIONS = (("var", "Properties"), ("func", "Methods"), ("signal", "Signals"), ("enum", "Enumerations"), ("const", "Constants"))
STYLE = {"b": "**", "i": "*"}
LIST_ITEM = re.compile(r"^\s*- (.*)$")
LIST_KEY = re.compile(r"^(\w+):\s")
OPERATION = re.compile(r'"(H\w*)\.(\w+)"')
REPORT = re.compile(r'_report_result\(\s*[^,()]+,\s*"([^"]*)"')
TOP_FUNC = re.compile(r"^(?:static\s+)?func\s+(\w+)")
SOURCE_URL = "https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/"
PLAIN_TOKEN = re.compile(r"(`+) ?(.*?) ?\1|\[([^\]]*)\]\([^)]*\)|\\(.)|\*\*?|</?kbd>|<br />|&lt;|&gt;")
PLAIN_TEXT = {"<br />": " ", "&lt;": "<", "&gt;": ">"}
TEXT_ESCAPES = {c: "\\" + c for c in "\\{}*_`[]~|"} | {"<": "&lt;", ">": "&gt;"}


@dataclass
class Page:
    name: str
    file: str
    script: gdscript.Script
    autoload: bool
    position: int = 0
    source: str = ""

    @property
    def slug(self):
        return self.name.lower()


@dataclass
class Context:
    pages: dict
    page: Page
    prefix: str
    params: list = field(default_factory=list)
    line: int = 0
    index: bool = False

    def fail(self, message):
        raise GdScriptError(f"{self.page.script.path}:{self.line}: {message}")


def _escape(text):
    return "".join(TEXT_ESCAPES.get(c, c) for c in text)


def _code(text):
    fence = "``" if "`" in text else "`"
    pad = " " if fence == "``" or text.startswith(" ") or text.endswith(" ") else ""
    return f"{fence}{pad}{text}{pad}{fence}"


def _link(ctx, text, page, anchor=None):
    target = "" if page is ctx.page and anchor and not ctx.index else f"{ctx.prefix}{page.slug}.md"
    return f"[{_code(text)}]({target}{'#' + anchor if anchor else ''})"


def _reference(ctx, kind, ref):
    shown = f"{ref}()" if kind == "method" else ref
    if kind == "param":
        if ref not in ctx.params:
            ctx.fail(f"[param {ref}] is not a parameter here")
        return _code(ref)
    if ctx.page.script.has(kind, ref):
        anchor = ref.split(".")[0] if kind == "constant" and "." in ref else ref
        return _link(ctx, shown, ctx.page, anchor)
    owner, _, name = ref.partition(".")
    page = ctx.pages.get(owner)
    if page and name and page.script.has(kind, name):
        return _link(ctx, shown, page, name.split(".")[0] if kind == "constant" else name)
    if page or not name:
        ctx.fail(f"[{kind} {ref}] does not name a public {kind} of {owner if page else ctx.page.name}")
    return _code(shown)


def _class_reference(ctx, ref):
    if ref in LOWERCASE_TYPES:
        return _code(ref)
    if not CLASS_REF.fullmatch(ref) or ref[0].islower() or CONSTANT_NAME.fullmatch(ref.split(".")[-1]):
        ctx.fail(f"[{ref}] is not a class, use [code], [method], [member], [signal], [constant] or [enum]")
    page = ctx.pages.get(ref)
    return _link(ctx, ref, page) if page else _code(ref)


def _closing(ctx, text, start, tag):
    end = text.find(f"[/{tag}]", start)
    if end < 0:
        ctx.fail(f"[{tag}] is never closed")
    return end


def _inline(ctx, text):
    out = []
    pos = 0
    open_styles = []
    while True:
        match = TAG.search(text, pos)
        if not match:
            out.append(_escape(text[pos:]))
            break
        out.append(_escape(text[pos:match.start()]))
        inner = match.group(1)
        pos = match.end()
        head, _, arg = inner.partition(" ")
        if inner == "code":
            end = _closing(ctx, text, pos, "code")
            out.append(_code(text[pos:end]))
            pos = end + len("[/code]")
        elif inner == "url" or inner.startswith("url="):
            end = _closing(ctx, text, pos, "url")
            label = text[pos:end]
            out.append(f"[{_inline(ctx, label)}]({inner[4:] or label})")
            pos = end + len("[/url]")
        elif inner in STYLE:
            open_styles.append(inner)
            out.append(STYLE[inner])
        elif inner.startswith("/") and inner[1:] in STYLE:
            if not open_styles or open_styles.pop() != inner[1:]:
                ctx.fail(f"[{inner}] does not close the last open tag")
            out.append(STYLE[inner[1:]])
        elif inner == "br":
            out.append("<br />")
        elif inner in ("lb", "rb"):
            out.append("\\[" if inner == "lb" else "\\]")
        elif inner == "kbd":
            end = _closing(ctx, text, pos, "kbd")
            out.append(f"<kbd>{_escape(text[pos:end])}</kbd>")
            pos = end + len("[/kbd]")
        elif head in REF_KINDS and arg:
            out.append(_reference(ctx, head, arg.strip()))
        elif " " in inner or "=" in inner or inner.startswith("/") or not inner:
            ctx.fail(f"[{inner}] is not a supported BBCode tag")
        else:
            out.append(_class_reference(ctx, inner))
    if open_styles:
        ctx.fail(f"[{open_styles[-1]}] is never closed")
    return "".join(out)


def _codeblock(ctx, body):
    lines = body.strip("\n").splitlines()
    while lines and not lines[-1].strip():
        lines.pop()
    indent = min((len(line) - len(line.lstrip()) for line in lines if line.strip()), default=0)
    if any("```" in line for line in lines):
        ctx.fail("[codeblock] cannot contain ```")
    return "```gdscript\n" + "\n".join(line[indent:] for line in lines) + "\n```"


def markdown(ctx, doc):
    ctx.line = doc.line
    text = doc.text()
    blocks = []
    pos = 0
    for match in re.finditer(r"\[codeblock\](.*?)\[/codeblock\]", text, re.S):
        blocks += _paragraphs(ctx, text[pos:match.start()])
        blocks.append(_codeblock(ctx, match.group(1)))
        pos = match.end()
    rest = text[pos:]
    if "[codeblock" in rest or "[/codeblock]" in rest:
        ctx.fail("[codeblock] is never closed or has options, which heos docs do not support")
    blocks += _paragraphs(ctx, rest)
    for label, note in (("Deprecated", doc.deprecated), ("Experimental", doc.experimental)):
        if note is not None:
            blocks.insert(0, f"**{label}.** " + _inline(ctx, note) if note else f"**{label}.**")
    return blocks


def _paragraphs(ctx, text):
    blocks = []
    for paragraph in re.split(r"\n\s*\n", text):
        run = []
        items = []
        for line in paragraph.splitlines():
            item = LIST_ITEM.match(line)
            if item:
                if run:
                    blocks.append(_text_block(ctx, run))
                    run = []
                items.append(item.group(1))
            else:
                if items:
                    blocks.append(_list_block(ctx, items))
                    items = []
                run.append(line)
        if run:
            blocks.append(_text_block(ctx, run))
        if items:
            blocks.append(_list_block(ctx, items))
    return [b for b in blocks if b]


def _strip_break(text):
    text = text.strip()
    return text[:-len("[br]")].rstrip() if text.endswith("[br]") else text


def _text_block(ctx, lines):
    text = " ".join(line.strip() for line in lines)
    return _inline(ctx, _strip_break(text)).strip()


def _list_block(ctx, items):
    lines = []
    for item in items:
        item = _strip_break(item)
        key = LIST_KEY.match(item)
        if key:
            lines.append(f"- {_code(key.group(1))}: {_inline(ctx, item[key.end():]).strip()}")
        else:
            lines.append(f"- {_inline(ctx, item).strip()}")
    return "\n".join(lines)


def brief(ctx, doc):
    blocks = markdown(ctx, gdscript.Doc(doc.text().split("\n\n")[0].splitlines(), doc.line))
    return blocks[0] if blocks else ""


def _plain_token(match):
    if match.group(1):
        return match.group(2)
    if match.group(3) is not None:
        return _plain(match.group(3))
    if match.group(4) is not None:
        return match.group(4)
    return PLAIN_TEXT.get(match.group(0), "")


def _plain(text):
    return " ".join(PLAIN_TOKEN.sub(_plain_token, text).split())


def _member(ctx, member):
    ctx.params = member.params
    lines = [f"### {member.name} {{#{member.name}}}", "", "```gdscript", member.declaration, "```", ""]
    for block in markdown(ctx, member.doc):
        lines += [block, ""]
    documented = [v for v in member.values if v.doc.lines or v.doc.deprecated is not None]
    if documented:
        for value in member.values:
            text = " ".join(markdown(ctx, value.doc))
            shown = f" = {_code(value.value)}" if value.value else ""
            lines.append(f"- {_code(value.name)}{shown}" + (f": {text}" if text else ""))
        lines.append("")
    return lines


def check_documented(pages):
    missing = [f"{inner.path}:{inner.doc.line}: add a ## class description above class {inner.class_name}"
               for page in pages.values() for inner in page.script.inner
               if inner.public() and not inner.doc.text() and not inner.class_name.startswith("_")]
    missing += [f"{page.script.path}:{member.line}: add a ## description to the public {KIND_NAMES[member.kind]} {page.name}.{member.name}"
               for page in pages.values() for member in page.script.public()
               if not member.doc.text() and member.doc.deprecated is None]
    if missing:
        raise GdScriptError("\n".join(missing))


def check_operations(pages):
    by_file = {page.file: page for page in pages.values() if not page.script.owner}
    for page in by_file.values():
        current = None
        for number, line in enumerate(page.source.splitlines(), 1):
            function = TOP_FUNC.match(line)
            if function:
                current = function.group(1)
            elif line[:1] not in ("", "\t", " ", "#", "@"):
                current = None
            code = line.split("##")[0] if line.lstrip().startswith("##") else line
            if code.lstrip().startswith("#"):
                continue
            where = f"{page.script.path}:{number}"
            for operation in REPORT.findall(code):
                if not OPERATION.fullmatch(f'"{operation}"'):
                    raise GdScriptError(f"{where}: _report_result operation \"{operation}\" is not <Class>.<method>")
            for owner, name in OPERATION.findall(code):
                if owner != page.name or not (page.script.has("method", name) or page.script.has("signal", name)):
                    raise GdScriptError(f"{where}: \"{owner}.{name}\" does not name a public method or signal of {page.name}")
                if current and not current.startswith("_") and name != current:
                    raise GdScriptError(f"{where}: {page.name}.{current} reports its failures as \"{owner}.{name}\", "
                                        f"use \"{page.name}.{current}\"")


def _check_unique(page):
    seen = {}
    for member in page.script.public():
        if member.name in seen:
            raise GdScriptError(f"{page.script.path}:{member.line}: {member.name} is declared twice")
        seen[member.name] = member


def render_page(pages, page):
    ctx = Context(pages, page, "./")
    script = page.script
    kind = "Autoload" if page.autoload else "Class"
    lines = ["---", f"title: {page.name}", f"sidebar_position: {page.position}",
             f"description: {json.dumps(_plain(brief(ctx, script.doc)), ensure_ascii=False)}",
             f"custom_edit_url: {SOURCE_URL}{page.file}", "---", "", f"# {page.name}", ""]
    source = f"heos/{page.file}"
    origin = f"{kind}, defined in {_code(source)}" + (f" inside [{_code(script.owner)}](./{script.owner.lower()}.md)" if script.owner else "")
    origin += f", extends {_code(script.extends)}" if script.extends else ""
    lines += [origin + ". Generated from the script's `##` comments.", ""]
    for block in markdown(ctx, script.doc):
        lines += [block, ""]
    _check_unique(page)
    for member_kind, title in SECTIONS:
        members = script.public(member_kind)
        if members:
            lines += [f"## {title}", ""]
            for member in members:
                lines += _member(ctx, member)
            ctx.params = []
    return "\n".join(lines).rstrip("\n") + "\n"


def _table(ctx, pages):
    rows = ["| Name | Description |", "| --- | --- |"]
    for page in pages:
        ctx.page = page
        text = brief(ctx, page.script.doc)
        if "\n" in text:
            ctx.fail("the first paragraph of a class description must not hold a [codeblock]")
        rows.append(f"| [{page.name}]({ctx.prefix}{page.slug}.md) | {text} |")
    return [*rows, ""]


def render_index(pages):
    ordered = sorted(pages.values(), key=lambda p: p.position)
    ctx = Context(pages, ordered[0], f"./{PAGES_DIR}/", index=True)
    lines = ["---", "title: High-level API reference", "---", "", "# High-level API reference", ""]
    lines += ["The high-level API in `addons/epic-online-services-godot/heos/`: autoloads with async methods and signals, "
              "and the classes they return. Generated by `scripts/gen` from the scripts' `##` comments, the same text "
              "Godot's editor help shows. For the EOS SDK bindings under `EOS.*`, see the [low-level API reference](./api-reference.md).", ""]
    for autoload, title in ((True, "Autoloads"), (False, "Classes")):
        group = [p for p in ordered if p.autoload == autoload]
        if group:
            lines += [f"## {title}", "", *_table(ctx, group)]
    return "\n".join(lines).rstrip("\n") + "\n"


def load(sources, autoloads):
    pages = {}
    for file, text in sorted(sources.items()):
        script = gdscript.parse(text, f"heos/{file}")
        name = autoloads.get(file) or script.class_name
        if not name:
            raise GdScriptError(f"heos/{file}: neither a class_name script nor an autoload registered in plugin.gd")
        if not script.public():
            continue
        if not script.doc.text():
            raise GdScriptError(f"heos/{file}: add a ## class description above its class_name or extends line")
        pages[name] = Page(name, file, script, file in autoloads, source=text)
        for inner in script.inner:
            inner.owner = name
            if inner.public() and inner.doc.text():
                pages[inner.class_name] = Page(inner.class_name, file, inner, False)
    order = list(autoloads.values())
    ranked = sorted(pages.values(), key=lambda p: (not p.autoload, order.index(p.name) if p.autoload else 0, p.name))
    for position, page in enumerate(ranked, 1):
        page.position = position
    return pages


def render(sources, autoloads, strict=False):
    pages = load(sources, autoloads)
    if strict:
        check_documented(pages)
        check_operations(pages)
    files = {INDEX: render_index(pages)}
    for page in pages.values():
        files[f"{PAGES_DIR}/{page.slug}.md"] = render_page(pages, page)
    return files


def read_autoloads(plugin_text):
    return {file: name for name, file in AUTOLOAD.findall(plugin_text)}


def emit(sdk, ifaces, repo, shared):
    addon = repo.joinpath(*ADDON)
    sources = {p.name: p.read_text(encoding="utf-8") for p in sorted((addon / "heos").glob("*.gd"))}
    autoloads = read_autoloads((addon / "plugin.gd").read_text(encoding="utf-8"))
    docs = repo.joinpath(*DOCS)
    return {docs / path: text for path, text in render(sources, autoloads, strict=True).items()}
