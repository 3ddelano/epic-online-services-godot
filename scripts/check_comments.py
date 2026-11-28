#!/usr/bin/env python3
"""Fail when tracked files contain comments that are not in the ratchet baseline. See adr/0001-no-code-comments.md."""

import argparse
import io
import json
import re
import subprocess
import sys
import tokenize
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
BASELINE = REPO / "scripts" / "comment-baseline.json"
EXCLUDED_PREFIXES = ("thirdparty/", "godot-cpp/")
EXCLUDED_NAMES = {"package-lock.json"}

KINDS_BY_SUFFIX = {
    **dict.fromkeys((".c", ".cc", ".cpp", ".h", ".hpp", ".m", ".mm", ".rc"), "c"),
    **dict.fromkeys((".ts", ".js", ".mjs", ".cjs", ".json"), "c"),
    **dict.fromkeys((".tsx", ".jsx"), "jsx"),
    ".css": "css",
    ".gd": "gd",
    ".py": "py",
    ".sh": "sh",
    ".yml": "yaml",
    ".yaml": "yaml",
    ".xml": "xml",
}
KINDS_BY_NAME = {
    "SConstruct": "py",
    "SCsub": "py",
    ".gitignore": "hash-line",
    ".gitattributes": "hash-line",
    ".editorconfig": "ini-line",
    ".gitmodules": "ini-line",
    ".clang-format": "yaml",
}
KINDS_BY_NAME_SUFFIX = {".rc.in": "c"}

GD_DOC_COMMENT_DIRS = ("sample/addons/epic-online-services-godot/",)
GD_REGION = re.compile(r"#(end)?region(\s|$)")
C_DIRECTIVES = ("clang-format off", "clang-format on", "NOLINT", "eslint-disable", "@ts-expect-error", "@ts-ignore", "prettier-ignore")
PY_DIRECTIVES = ("noqa", "type:", "pragma:")
SH_DIRECTIVES = ("shellcheck ",)


@dataclass(frozen=True)
class Comment:
    line: int
    text: str


def normalize(text):
    return " ".join(text.split())


def kind_of(path):
    p = Path(path)
    if p.name in EXCLUDED_NAMES:
        return None
    if p.name in KINDS_BY_NAME:
        return KINDS_BY_NAME[p.name]
    for suffix, kind in KINDS_BY_NAME_SUFFIX.items():
        if p.name.endswith(suffix):
            return kind
    return KINDS_BY_SUFFIX.get(p.suffix)


def _is_word_char(ch):
    return ch.isalnum() or ch == "_"


def _line_of(source, index):
    return source.count("\n", 0, index) + 1


def _skip_quoted(source, i, quote, multiline):
    n = len(source)
    j = i + len(quote)
    while j < n and not source.startswith(quote, j):
        if source[j] == "\n" and not multiline:
            return j
        j += 2 if source[j] == "\\" else 1
    return min(j + len(quote), n)


def _raw_string_prefix(source, quote_index):
    for prefix in ("u8R", "LR", "uR", "UR", "R"):
        start = quote_index - len(prefix)
        if start >= 0 and source[start:quote_index] == prefix:
            if start == 0 or not _is_word_char(source[start - 1]):
                return True
    return False


def c_comments(source, line_comments=True, jsx_text_urls=False):
    comments = []
    n = len(source)
    i = 0
    in_number = False
    while i < n:
        ch = source[i]
        nxt = source[i + 1] if i + 1 < n else ""
        if line_comments and ch == "/" and nxt == "/" and not (jsx_text_urls and i > 0 and source[i - 1] == ":"):
            j = i + 2
            while j < n and not (source[j] == "\n" and source[j - 1] != "\\"):
                j += 1
            comments.append(Comment(_line_of(source, i), source[i + 2:j]))
            i = j
        elif ch == "/" and nxt == "*":
            end = source.find("*/", i + 2)
            end = n if end == -1 else end
            comments.append(Comment(_line_of(source, i), source[i + 2:end]))
            i = end + 2
        elif ch == '"' and _raw_string_prefix(source, i):
            open_paren = source.find("(", i + 1)
            delimiter = ")" + source[i + 1:open_paren] + '"'
            end = source.find(delimiter, open_paren)
            i = n if end == -1 else end + len(delimiter)
        elif ch == "`":
            i = _skip_quoted(source, i, "`", multiline=True)
        elif ch in "\"'" and not (ch == "'" and in_number):
            i = _skip_quoted(source, i, ch, multiline=False)
            in_number = False
        else:
            if ch.isdigit() and not (i > 0 and _is_word_char(source[i - 1])):
                in_number = True
            elif not (_is_word_char(ch) or ch in ".'"):
                in_number = False
            i += 1
    return comments


def jsx_comments(source):
    return c_comments(source, jsx_text_urls=True)


def css_comments(source):
    return c_comments(source, line_comments=False)


def gd_comments(source):
    comments = []
    n = len(source)
    i = 0
    while i < n:
        ch = source[i]
        if ch == "#":
            end = source.find("\n", i)
            end = n if end == -1 else end
            comments.append(Comment(_line_of(source, i), source[i:end]))
            i = end
        elif ch in "\"'":
            quote = source[i:i + 3] if source[i:i + 3] in ('"""', "'''") else ch
            i = _skip_quoted(source, i, quote, multiline=len(quote) == 3)
        else:
            i += 1
    return comments


def py_comments(source):
    tokens = tokenize.generate_tokens(io.StringIO(source).readline)
    return [Comment(t.start[0], t.string) for t in tokens if t.type == tokenize.COMMENT]


def _hash_comments(source, opens_quote, word_boundaries):
    comments = []
    n = len(source)
    i = 0
    while i < n:
        ch = source[i]
        prev = source[i - 1] if i > 0 else "\n"
        if ch == "#" and (prev.isspace() or prev in word_boundaries):
            end = source.find("\n", i)
            end = n if end == -1 else end
            comments.append(Comment(_line_of(source, i), source[i:end]))
            i = end
        elif ch in "\"'" and opens_quote(source, i):
            if ch == "'":
                end = source.find("'", i + 1)
                i = n if end == -1 else end + 1
            else:
                i = _skip_quoted(source, i, '"', multiline=True)
        elif ch == "\\":
            i += 2
        else:
            i += 1
    return comments


def _yaml_opens_quote(source, i):
    k = i - 1
    while k >= 0 and source[k] in " \t":
        k -= 1
    return k < 0 or source[k] in "\n:-[{,?"


def yaml_comments(source):
    return _hash_comments(source, _yaml_opens_quote, word_boundaries="")


def sh_comments(source):
    return _hash_comments(source, lambda _source, _i: True, word_boundaries=";&|()")


def line_comments(source, prefixes):
    return [Comment(number, line.strip()) for number, line in enumerate(source.splitlines(), start=1) if line.lstrip().startswith(prefixes)]


def xml_comments(source):
    return [Comment(_line_of(source, m.start()), m.group(1)) for m in re.finditer(r"<!--(.*?)-->", source, re.S)]


EXTRACTORS = {
    "c": c_comments,
    "jsx": jsx_comments,
    "css": css_comments,
    "gd": gd_comments,
    "py": py_comments,
    "sh": sh_comments,
    "yaml": yaml_comments,
    "xml": xml_comments,
    "hash-line": lambda source: line_comments(source, ("#",)),
    "ini-line": lambda source: line_comments(source, ("#", ";")),
}


def is_allowed(path, comment, kind):
    text = comment.text.strip()
    if kind in ("c", "jsx", "css"):
        return text.startswith(C_DIRECTIVES)
    if kind == "gd":
        return GD_REGION.match(text) is not None or (text.startswith("##") and path.startswith(GD_DOC_COMMENT_DIRS))
    if kind in ("py", "sh"):
        if comment.line == 1 and text.startswith("#!"):
            return True
        directives = PY_DIRECTIVES if kind == "py" else SH_DIRECTIVES
        return any(directive in text for directive in directives)
    return False


def source_files():
    output = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=REPO
    ).decode()
    for path in sorted(set(filter(None, output.split("\0")))):
        if path.startswith(EXCLUDED_PREFIXES) or kind_of(path) is None:
            continue
        if (REPO / path).is_file():
            yield path


def comments_in(path, source):
    kind = kind_of(path)
    return [c for c in EXTRACTORS[kind](source) if not is_allowed(path, c, kind)]


def collect():
    found = {}
    for path in source_files():
        comments = comments_in(path, (REPO / path).read_text(encoding="utf-8", errors="replace"))
        if comments:
            found[path] = comments
    return found


def load_baseline():
    if not BASELINE.exists():
        return {}
    return {path: Counter(texts) for path, texts in json.loads(BASELINE.read_text(encoding="utf-8")).items()}


def write_baseline(found):
    data = {path: sorted(normalize(c.text) for c in comments) for path, comments in sorted(found.items())}
    BASELINE.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def compare(found, baseline):
    new = []
    removed = []
    for path in sorted(set(found) | set(baseline)):
        remaining = Counter(baseline.get(path, Counter()))
        for comment in found.get(path, []):
            key = normalize(comment.text)
            if remaining[key] > 0:
                remaining[key] -= 1
            else:
                new.append((path, comment))
        removed.extend((path, text) for text, count in remaining.items() for _ in range(count))
    return new, removed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--update", action="store_true", help="ratchet the baseline down to the comments that exist now")
    parser.add_argument("--init", action="store_true", help="write a baseline from scratch, accepting every existing comment")
    args = parser.parse_args()

    found = collect()
    if args.init:
        write_baseline(found)
        print(f"Baseline written: {sum(len(c) for c in found.values())} comment(s) in {len(found)} file(s).")
        return 0

    new, removed = compare(found, load_baseline())
    if new:
        for path, comment in new:
            print(f"{path}:{comment.line}: comment not allowed: {normalize(comment.text)[:120]}")
        print(f"\n{len(new)} new comment(s). Comments are banned (adr/0001-no-code-comments.md).")
        print("Delete them. Record non-obvious decisions in adr/ instead.")
        return 1
    if args.update:
        write_baseline(found)
        print(f"Baseline ratcheted: {sum(len(c) for c in found.values())} comment(s) left in {len(found)} file(s).")
        return 0
    if removed:
        print(f"{len(removed)} baselined comment(s) were deleted. Ratchet the baseline down and commit it:")
        print("  python3 scripts/check_comments.py --update")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
