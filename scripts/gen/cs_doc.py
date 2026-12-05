import re

TAG = re.compile(r"\[([^\[\]\n]*)\]")
REF_KINDS = ("method", "signal", "member", "constant", "enum", "param")
STYLE = {"b": "b", "i": "i", "u": "u"}
LIST_ITEM = re.compile(r"^\s*- (.*)$")
CODEBLOCK = re.compile(r"\[codeblock[^\]]*\](.*?)\[/codeblock\]", re.S)


def escape(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def code(text):
    return f"<c>{escape(text)}</c>"


def see(cref):
    return f'<see cref="{escape(cref)}"/>'


def href(url, label):
    return f'<see href="{escape(url)}">{label}</see>'


def _closing(text, start, tag):
    end = text.find(f"[/{tag}]", start)
    return end if end >= 0 else len(text)


def inline(text, resolve):
    out = []
    pos = 0
    while True:
        match = TAG.search(text, pos)
        if not match:
            out.append(escape(text[pos:]))
            break
        out.append(escape(text[pos:match.start()]))
        inner = match.group(1)
        pos = match.end()
        head, _, arg = inner.partition(" ")
        if inner in ("code", "kbd"):
            end = _closing(text, pos, inner)
            out.append(code(text[pos:end]))
            pos = end + len(f"[/{inner}]")
        elif inner == "url" or inner.startswith("url="):
            end = _closing(text, pos, "url")
            label = text[pos:end]
            out.append(href(inner[4:] or label, inline(label, resolve)))
            pos = end + len("[/url]")
        elif inner in STYLE or (inner.startswith("/") and inner[1:] in STYLE):
            out.append(f"<{'/' if inner.startswith('/') else ''}{STYLE[inner.lstrip('/')]}>")
        elif inner == "br":
            out.append("<br/>")
        elif inner in ("lb", "rb"):
            out.append("[" if inner == "lb" else "]")
        elif head in REF_KINDS and arg:
            out.append(resolve(head, arg.strip()))
        elif re.fullmatch(r"@?[A-Za-z_][\w.]*", inner):
            out.append(resolve("class", inner))
        else:
            out.append(escape(match.group(0)))
    return "".join(out)


def _paragraph(lines, resolve):
    blocks = []
    run, items = [], []

    def flush():
        if run:
            blocks.append(inline(" ".join(line.strip() for line in run).strip().removesuffix("[br]").rstrip(), resolve))
            run.clear()
        if items:
            entries = "".join(f"<item><description>{inline(i.strip().removesuffix('[br]').rstrip(), resolve)}</description></item>" for i in items)
            blocks.append(f'<list type="bullet">{entries}</list>')
            items.clear()

    for line in lines:
        item = LIST_ITEM.match(line)
        if item:
            if run:
                flush()
            items.append(item.group(1))
        else:
            if items:
                flush()
            run.append(line)
    flush()
    return [b for b in blocks if b]


def blocks(text, resolve):
    result = []
    pos = 0
    for match in CODEBLOCK.finditer(text):
        result += _blocks_of(text[pos:match.start()], resolve)
        body = match.group(1).strip("\n").splitlines()
        indent = min((len(line) - len(line.lstrip()) for line in body if line.strip()), default=0)
        result.append("<code>" + escape("\n".join(line[indent:] for line in body)) + "</code>")
        pos = match.end()
    return result + _blocks_of(text[pos:], resolve)


def _blocks_of(text, resolve):
    found = []
    for paragraph in re.split(r"\n\s*\n", text):
        found += _paragraph(paragraph.splitlines(), resolve)
    return found


def summary(parts, indent=""):
    parts = [p for p in parts if p]
    if not parts:
        return []
    lines = [f"{indent}/// <summary>"]
    for i, part in enumerate(parts):
        text = part if i == 0 or part.startswith(("<list", "<code>")) else f"<para>{part}</para>"
        lines += [f"{indent}/// {line}" if line else f"{indent}///" for line in text.split("\n")]
    return [*lines, f"{indent}/// </summary>"]
