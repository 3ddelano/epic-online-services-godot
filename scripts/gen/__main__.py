import argparse
import difflib
import importlib.util
import sys
from pathlib import Path

if importlib.util.find_spec("clang") is None:
    sys.exit("error: the generator needs libclang, run: python3 -m pip install -r scripts/gen/requirements.txt")

import gdscript
import model
import sdk as eos_sdk
import render_cpp
import render_cs
import render_cs_heos
import render_docs
import render_gd
import render_heos
import render_heos_tests
import render_reference
import render_sdk
import render_tests

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
SPECS = HERE / "specs"
SHARED_ENUMS = HERE / "enums.toml"
GEN_DIR = REPO / "src" / "gen"
HEOS_DOCS_DIR = REPO.joinpath(*render_heos.DOCS, render_heos.PAGES_DIR)
API_DOCS_DIR = REPO.joinpath(*render_docs.DOCS_DIR)
HEOS_CS_DIR = REPO.joinpath(*render_cs_heos.CS_DIR)
CS_DIR = REPO.joinpath(*render_cs.CS_DIR)
SDK_INCLUDE = REPO / "thirdparty" / "eos-sdk" / "SDK" / "Include"


def _read(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def _write(path, text):
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)


def _hand_written():
    sources = sorted([*(REPO / "src").glob("*.cpp"), *(REPO / "src").glob("*.h")])
    return "\n".join(_read(p) for p in sources)


EMITTERS = (render_cpp.emit, render_gd.emit, render_tests.emit, render_sdk.emit, render_cs.emit, render_reference.emit, render_heos_tests.emit, render_cs_heos.emit)


def outputs(sdk_include):
    sdk = eos_sdk.load(sdk_include)
    hand_written = _hand_written()
    specs = sorted(SPECS.glob("*.toml"))
    wired = [model.spec_name(spec) for spec in specs]
    ifaces = [model.load(spec, sdk, hand_written, wired) for spec in specs]
    model.check_handles(sdk, ifaces)
    model.check_bindings(ifaces, hand_written)
    shared = model.load_shared(SHARED_ENUMS, sdk)
    files = {}
    for emit in EMITTERS:
        files.update(emit(sdk, ifaces, REPO, shared))
    return files


def _orphans(files):
    generated = {p for p in GEN_DIR.iterdir() if p.suffix in (".cpp", ".h")} if GEN_DIR.exists() else set()
    generated |= set(HEOS_DOCS_DIR.glob("*.md")) | set(API_DOCS_DIR.glob("*.md")) | set(HEOS_CS_DIR.glob("*.g.cs")) | set(CS_DIR.glob("*.g.cs"))
    return sorted(generated - set(files))


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/gen", description="Generate EOS bindings from scripts/gen/specs.")
    parser.add_argument("--check", action="store_true", help="fail if any generated file is out of date instead of writing it")
    parser.add_argument("--sdk", type=Path, default=SDK_INCLUDE, help="EOS SDK Include directory (default: %(default)s)")
    args = parser.parse_args()
    try:
        files = outputs(args.sdk)
    except (model.SpecError, eos_sdk.SdkError, render_gd.SpliceError, gdscript.GdScriptError) as e:
        print(f"error: {e}", file=sys.stderr)
        return 2
    stale = []
    for path, text in files.items():
        current = _read(path) if path.exists() else ""
        if current == text:
            continue
        stale.append(path)
        relative = path.relative_to(REPO).as_posix()
        if args.check:
            sys.stdout.writelines(difflib.unified_diff(
                current.splitlines(keepends=True), text.splitlines(keepends=True), f"a/{relative}", f"b/{relative}"))
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            _write(path, text)
            print(f"wrote {relative}")
    orphans = _orphans(files)
    for path in orphans:
        print(f"error: {path.relative_to(REPO).as_posix()} is not produced by any spec or heos script, delete it", file=sys.stderr)
    if args.check and stale:
        print(f"error: {len(stale)} generated file(s) are out of date, run: python3 scripts/gen", file=sys.stderr)
    return 1 if orphans or (args.check and stale) else 0


if __name__ == "__main__":
    sys.exit(main())
