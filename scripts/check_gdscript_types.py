#!/usr/bin/env python3
"""Fail when a heos script or an end-to-end scenario declares a variable, loop variable, parameter, signal argument or function return without a static type."""

import argparse
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
ADDON = REPO / "sample" / "addons" / "epic-online-services-godot"
DEFAULT_FILES = sorted((ADDON / "heos").glob("*.gd")) + [ADDON / "runtime.gd", ADDON / "plugin.gd", ADDON / "object_string.gd", ADDON / "local_user.gd", ADDON / "var_bytes.gd"]
DEFAULT_FILES += sorted((REPO / "tests" / "e2e").rglob("*.gd"))

STRING = re.compile(r'"""[\s\S]*?"""|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'')
COMMENT = re.compile(r"#[^\n]*")
FUNC = re.compile(r"\b(?:static\s+)?func\s*(\w*)\s*\(")
SIGNAL = re.compile(r"^\s*signal\s+(\w+)\s*\(", re.MULTILINE)
VAR = re.compile(r"\b(?:static\s+)?var\s+(\w+)\s*(:?)")
FOR = re.compile(r"\bfor\s+(\w+)\s*(:?)[^\n]*?\bin\b")


def strip(source):
    source = STRING.sub(lambda m: re.sub(r"[^\n]", "_", m.group(0)), source)
    return COMMENT.sub("", source)


def closing(text, start):
    depth = 0
    for i in range(start, len(text)):
        depth += {"(": 1, "[": 1, "{": 1, ")": -1, "]": -1, "}": -1}.get(text[i], 0)
        if depth == 0:
            return i
    return len(text) - 1


def split_args(text):
    args, depth, start = [], 0, 0
    for i, char in enumerate(text):
        depth += {"(": 1, "[": 1, "{": 1, ")": -1, "]": -1, "}": -1}.get(char, 0)
        if char == "," and depth == 0:
            args.append(text[start:i])
            start = i + 1
    args.append(text[start:])
    return [arg.strip() for arg in args if arg.strip()]


def untyped_args(text):
    return [re.split(r"\s*=", arg)[0].strip() for arg in split_args(text) if not re.match(r"^\w+\s*:", arg)]


def problems(path):
    text = strip(path.read_text(encoding="utf-8"))
    line_of = lambda index: text.count("\n", 0, index) + 1
    found = []
    for match in FUNC.finditer(text):
        name = match.group(1) or "lambda"
        end = closing(text, match.end() - 1)
        for arg in untyped_args(text[match.end():end]):
            found.append((line_of(match.start()), f"parameter `{arg}` of `{name}` has no type"))
        if not re.match(r"\s*->", text[end + 1:]):
            found.append((line_of(match.start()), f"function `{name}` has no return type"))
    for match in SIGNAL.finditer(text):
        end = closing(text, match.end() - 1)
        for arg in untyped_args(text[match.end():end]):
            found.append((line_of(match.start()), f"argument `{arg}` of signal `{match.group(1)}` has no type"))
    for match in VAR.finditer(text):
        if not match.group(2):
            found.append((line_of(match.start()), f"variable `{match.group(1)}` has no type"))
    for match in FOR.finditer(text):
        if not match.group(2):
            found.append((line_of(match.start()), f"loop variable `{match.group(1)}` has no type"))
    return sorted(found)


def display(path):
    path = path.resolve()
    return path.relative_to(REPO).as_posix() if path.is_relative_to(REPO) else str(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="*", type=Path, help="GDScript files to check (default: the heos scripts, runtime.gd, plugin.gd and tests/e2e)")
    args = parser.parse_args()
    count = 0
    for path in args.files or DEFAULT_FILES:
        for line, message in problems(path):
            print(f"{display(path)}:{line}: {message}")
            count += 1
    if count:
        print(f"error: {count} untyped declaration(s); add a static type (`: Type`, `:=` or `-> Type`)", file=sys.stderr)
        return 1
    print("all declarations are typed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
