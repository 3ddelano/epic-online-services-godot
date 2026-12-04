import re
from dataclasses import dataclass, field

import gdscript
from gdscript import GdScriptError

ADDON = ("sample", "addons", "epic-online-services-godot")
DOCS = ("docs", "docs")
PAGES_DIR = "heos"
INDEX = "heos-reference.md"
AUTOLOAD = re.compile(r'add_autoload_singleton\("(\w+)",\s*"res://addons/epic-online-services-godot/heos/([\w.]+)"\)')
TAG = re.compile(r"\[([^\[\]\n]*)\]")
CLASS_REF = re.compile(r"@?[A-Za-z_]\w*(\.[A-Za-z_]\w*)*")
CONSTANT_NAME = re.compile(r"[A-Z0-9]+(_[A-Z0-9]+)+")
LOWERCASE_TYPES = ("bool", "int", "float")
REF_KINDS = ("method", "signal", "member", "constant", "enum", "param")
SECTIONS = (("var", "Properties"), ("func", "Methods"), ("signal", "Signals"), ("enum", "Enumerations"), ("const", "Constants"))
STYLE = {"b": "**", "i": "*"}
TEXT_ESCAPES = {c: "\\" + c for c in "\\{}*_`[]~|"} | {"<": "&lt;", ">": "&gt;"}


@dataclass
class Page:
    name: str
    file: str
    script: gdscript.Script
    autoload: bool
    position: int = 0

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
    paragraphs = re.split(r"\n\s*\n", text)
    return [_inline(ctx, " ".join(line.strip() for line in p.splitlines())).strip() for p in paragraphs if p.strip()]


def brief(ctx, doc):
    blocks = markdown(ctx, gdscript.Doc(doc.text().split("\n\n")[0].splitlines(), doc.line))
    return blocks[0] if blocks else ""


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
    lines = ["---", f"title: {page.name}", f"sidebar_position: {page.position}", "---", "", f"# {page.name}", ""]
    source = f"heos/{page.file}"
    origin = f"{kind}, defined in {_code(source)}" + (f", extends {_code(script.extends)}" if script.extends else "")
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
        pages[name] = Page(name, file, script, file in autoloads)
    order = list(autoloads.values())
    ranked = sorted(pages.values(), key=lambda p: (not p.autoload, order.index(p.name) if p.autoload else 0, p.name))
    for position, page in enumerate(ranked, 1):
        page.position = position
    return pages


def render(sources, autoloads):
    pages = load(sources, autoloads)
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
    return {docs / path: text for path, text in render(sources, autoloads).items()}
