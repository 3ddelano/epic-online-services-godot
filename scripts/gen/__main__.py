import argparse
import difflib
import sys
from pathlib import Path

import model
import sdk as eos_sdk
import render_cpp
import render_gd
import render_tests

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
SPECS = HERE / "specs"
GEN_DIR = REPO / "src" / "gen"
EOS_GD = REPO / "sample" / "addons" / "epic-online-services-godot" / "eos.gd"
CONFORMANCE_CASES = REPO / "tests" / "conformance" / "cases.json"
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


def outputs(sdk_include):
    sdk = eos_sdk.load(sdk_include)
    files = {}
    eos_gd = _read(EOS_GD)
    hand_written = _hand_written()
    specs = sorted(SPECS.glob("*.toml"))
    wired = [model.spec_name(spec) for spec in specs]
    ifaces = []
    for spec in specs:
        iface = model.load(spec, sdk, hand_written, wired)
        ifaces.append(iface)
        files.update(render_cpp.render(iface, GEN_DIR))
        eos_gd = render_gd.splice(eos_gd, iface, render_gd.render(iface))
    model.check_handles(sdk, ifaces)
    model.check_bindings(ifaces, hand_written)
    stale = render_gd.stale_regions(eos_gd, ifaces)
    if stale:
        raise render_gd.SpliceError(f"eos.gd has generated regions {stale} that no spec produces, delete them")
    files.update(render_cpp.render_handles(ifaces, GEN_DIR))
    files.update(render_cpp.render_wiring(ifaces, GEN_DIR))
    files[CONFORMANCE_CASES] = render_tests.render(ifaces)
    files[EOS_GD] = eos_gd
    return files


def _orphans(files):
    generated = {p for p in GEN_DIR.iterdir() if p.suffix in (".cpp", ".h")} if GEN_DIR.exists() else set()
    return sorted(generated - set(files))


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/gen", description="Generate EOS bindings from scripts/gen/specs.")
    parser.add_argument("--check", action="store_true", help="fail if any generated file is out of date instead of writing it")
    parser.add_argument("--sdk", type=Path, default=SDK_INCLUDE, help="EOS SDK Include directory (default: %(default)s)")
    args = parser.parse_args()
    try:
        files = outputs(args.sdk)
    except (model.SpecError, eos_sdk.SdkError, render_gd.SpliceError) as e:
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
        print(f"error: {path.relative_to(REPO).as_posix()} is not produced by any spec", file=sys.stderr)
    if args.check and stale:
        print(f"error: {len(stale)} generated file(s) are out of date, run: python3 scripts/gen", file=sys.stderr)
    return 1 if orphans or (args.check and stale) else 0


if __name__ == "__main__":
    sys.exit(main())
