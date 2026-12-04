import argparse
import difflib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
MANIFEST = REPO / "tests" / "api" / "eosg_api.txt"
DUMP = REPO / "tests" / "api" / "dump_api.gd"
SAMPLE = REPO / "sample"
CALLABLE = re.compile(r"^(static func|func|signal) ([\w./@]+)\((.*)\)(?: -> (.+))?$")
BREAKING_TITLE = re.compile(r"^\w+(\([^)]*\))?!:")


def dump(godot):
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "api.txt"
        run = subprocess.run([godot, "--headless", "--path", str(SAMPLE), "--script", str(DUMP), "--", f"--eosg-api-out={out}"],
                             capture_output=True, text=True)
        text = out.read_text(encoding="utf-8") if out.exists() else ""
        if run.returncode != 0 or "class IEOS extends" not in text:
            sys.stderr.write(run.stdout + run.stderr)
            raise SystemExit("error: the API dump failed or the extension did not load, build it with scons first")
        return text


def _args(text):
    args, depth, start = [], 0, 0
    for i, char in enumerate(text):
        depth += {"(": 1, "[": 1, "{": 1, ")": -1, "]": -1, "}": -1}.get(char, 0)
        if char == "," and depth == 0:
            args.append(text[start:i].strip())
            start = i + 1
    if text.strip():
        args.append(text[start:].strip())
    parsed = []
    for arg in args:
        signature, _, default = arg.partition(" = ")
        _, _, arg_type = signature.partition(": ")
        parsed.append((arg_type, default or None))
    return parsed


def _entries(text):
    entries = {}
    for line in text.splitlines():
        match = CALLABLE.match(line)
        if match:
            kind, name, args, result = match.groups()
            entries[f"{kind} {name}"] = (kind, _args(args), result)
        elif line.startswith(("var ", "enum ", "const ", "class ")):
            kind, _, rest = line.partition(" ")
            name = re.split(r": | = | extends ", rest, maxsplit=1)[0]
            entries[f"{kind} {name}"] = (kind, rest, None)
    return entries


def _parents(text):
    return dict(re.findall(r"^class (\S+) extends (\S+)$", text, re.MULTILINE))


def _narrows(old_type, new_type, parents):
    if old_type == "Variant":
        return True
    while new_type in parents:
        new_type = parents[new_type]
        if new_type == old_type:
            return True
    return False


def _widens(old_type, new_type):
    return new_type == "Variant" or (new_type == "PackedStringArray" and old_type in ("Array", "Array[String]"))


def breaking_changes(old_text, new_text):
    old, new = _entries(old_text), _entries(new_text)
    parents = _parents(new_text)
    changes = []
    for key, (kind, old_value, old_result) in sorted(old.items()):
        if key not in new:
            changes.append(f"removed: {key}")
            continue
        _, new_value, new_result = new[key]
        if kind in ("var", "enum", "const", "class"):
            if old_value != new_value:
                changes.append(f"changed: {key}: {old_value} -> {new_value}")
            continue
        if old_result != new_result and not _narrows(old_result, new_result, parents):
            changes.append(f"changed return: {key}: {old_result} -> {new_result}")
        if kind == "signal":
            if [t for t, _ in old_value] != [t for t, _ in new_value]:
                changes.append(f"changed arguments: {key}")
            continue
        kept, added = new_value[:len(old_value)], new_value[len(old_value):]
        if len(new_value) < len(old_value) or any(old_type != new_type and not _widens(old_type, new_type) for (old_type, _), (new_type, _) in zip(old_value, kept)):
            changes.append(f"changed arguments: {key}")
        elif any(old_default is not None and new_default is None for (_, old_default), (_, new_default) in zip(old_value, kept)):
            changes.append(f"argument default removed: {key}")
        elif any(default is None for _, default in added):
            changes.append(f"required argument added: {key}")
    return changes


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/api_check.py",
                                     description="Check the public API manifest in tests/api/eosg_api.txt against the built plugin.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT", "godot4.7"), help="Godot binary matching sample/project.godot")
    parser.add_argument("--update", action="store_true", help="rewrite the manifest instead of checking it")
    parser.add_argument("--base-ref", help="git ref whose manifest, at its merge base with HEAD, is the previous API to report breaking changes against")
    parser.add_argument("--title", default=os.environ.get("PR_TITLE", ""), help="PR title; breaking changes need a conventional commit '!'")
    args = parser.parse_args()
    current = dump(args.godot)
    if args.update:
        MANIFEST.write_text(current, encoding="utf-8")
        print(f"wrote {MANIFEST.relative_to(REPO).as_posix()}")
        return 0
    committed = MANIFEST.read_text(encoding="utf-8") if MANIFEST.exists() else ""
    status = 0
    if committed != current:
        sys.stdout.writelines(difflib.unified_diff(committed.splitlines(keepends=True), current.splitlines(keepends=True),
                                                   "a/tests/api/eosg_api.txt", "b/tests/api/eosg_api.txt"))
        print("error: the public API differs from tests/api/eosg_api.txt, run: python3 scripts/api_check.py --update", file=sys.stderr)
        status = 1
    if args.base_ref:
        merge_base = subprocess.run(["git", "merge-base", "HEAD", args.base_ref], cwd=REPO, capture_output=True, text=True)
        base_commit = merge_base.stdout.strip() if merge_base.returncode == 0 else args.base_ref
        base = subprocess.run(["git", "show", f"{base_commit}:tests/api/eosg_api.txt"], cwd=REPO, capture_output=True, text=True)
        if base.returncode != 0:
            print(f"no manifest at {args.base_ref}, skipping the breaking change check")
        else:
            changes = breaking_changes(base.stdout, current)
            for change in changes:
                print(f"breaking: {change}")
            if changes and not BREAKING_TITLE.match(args.title):
                print(f"error: {len(changes)} breaking API change(s) need a '!' in the PR title (feat!: ...)", file=sys.stderr)
                status = 1
    return status


if __name__ == "__main__":
    sys.exit(main())
