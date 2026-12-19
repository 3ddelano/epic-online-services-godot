import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
ADDON = REPO / "sample" / "addons" / "epic-online-services-godot"
CASES = REPO / "tests" / "heos_smoke"
PLUGIN_AUTOLOAD = re.compile(r'"(\w+)"\s*[,:]\s*"(res://addons/epic-online-services-godot/[\w/.]+\.gd)"')
MARK = "HEOS_SMOKE "
CONTINUATION = re.compile(r"^\s+(at: |GDScript backtrace|\[\d+\] )")
EMPTY_HANDLE = re.compile(r'^ERROR: EOSG\w+ has no EOS handle, or the platform it came from was released\.$')
HEOS_ERROR = re.compile(r" UTC \[ERROR\] \[\w+\] (.*)$")
PHASES = ("before", "after", "released")


def make_project(directory):
    project = Path(directory) / "project"
    shutil.copytree(ADDON, project / "addons" / ADDON.name, ignore=shutil.ignore_patterns("bin", "csharp", "android"))
    (project / "addons" / ADDON.name / "bin").symlink_to(ADDON / "bin", target_is_directory=True)
    autoloads = PLUGIN_AUTOLOAD.findall((ADDON / "plugin.gd").read_text(encoding="utf-8"))
    if not autoloads:
        raise SystemExit("error: found no autoloads in plugin.gd")
    lines = ["config_version=5", "", "[application]", "", 'config/name="EOSG heos smoke test"', "", "[autoload]", ""]
    lines += [f'{name}="*{path}"' for name, path in autoloads]
    (project / "project.godot").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return project


def load_manual():
    manual = json.loads((CASES / "manual.json").read_text(encoding="utf-8"))
    expected = {}
    for group in manual.get("expected_failures", []):
        for phase in group.get("phases", PHASES):
            for name in group["cases"]:
                expected.setdefault((phase, name), []).append(group["issue"])
    return manual, expected


def stale_entries(manual, names):
    keys = [*manual.get("skip", {}), *manual.get("args", {}), *manual.get("values", {}), *manual.get("aliases", {}), *manual.get("not_found", [])]
    keys += [name for group in manual.get("expected_failures", []) for name in group["cases"]]
    return sorted({key for key in keys if key.split("@")[0] not in names})


def parse(lines):
    results = {}
    current = None
    errors = []
    stray = []
    finished = False
    allowed = False
    logged = []
    reported = ""
    for line in lines:
        if line.startswith(MARK):
            kind, _, rest = line[len(MARK):].partition(" ")
            phase, _, rest = rest.partition(" ")
            name, _, detail = rest.partition(" ")
            if kind == "begin":
                current = (phase, name)
                errors = []
                logged = []
                reported = ""
            elif kind == "reported":
                reported = detail
            elif kind == "end":
                problems = ([detail] if detail else []) + [f"engine error: {error}" for error in errors]
                if reported:
                    summaries = [message for message in logged if message.startswith(f"{reported} failed")]
                    if len(summaries) != 1:
                        problems.append(f"logged {len(summaries)} errors starting with '{reported} failed', expected one")
                results[(phase, name)] = problems
                current = None
            elif kind == "skip":
                results[(phase, name)] = None
            elif kind == "setup-failed":
                stray.append(f"setup with dummy credentials failed: last_result {detail}")
            elif kind == "print":
                results[("print", name)] = [detail] if detail else []
            elif kind == "done":
                finished = True
            allowed = False
            continue
        heos_error = HEOS_ERROR.search(line)
        if heos_error:
            logged.append(heos_error.group(1))
            continue
        if CONTINUATION.match(line) and allowed:
            continue
        elif line.startswith(("ERROR:", "SCRIPT ERROR:")):
            allowed = True
            if current:
                errors.append(line)
            else:
                stray.append(line)
        elif not CONTINUATION.match(line):
            allowed = False
    return results, stray, finished


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/heos_smoke.py",
                                     description="Call every public heos method before and after a platform setup with dummy credentials and after its release, "
                                                 "and check its return type, operation_failed and the engine log, "
                                                 "and that var_bytes.gd, which HStorage.load_async() uses, accepts saved values and rejects broken ones without an engine error.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT", "godot4.7"), help="Godot binary matching sample/project.godot")
    parser.add_argument("-v", "--verbose", action="store_true", help="print every case")
    parser.add_argument("--log", type=Path, help="write the full Godot output to this file")
    args = parser.parse_args()
    cases = json.loads((CASES / "cases.json").read_text(encoding="utf-8"))["cases"]
    names = {case["case"] for case in cases}
    handle_args = {case["case"] for case in cases if any(arg.startswith("EOSG") for arg in case["args"])}
    manual, expected = load_manual()
    with tempfile.TemporaryDirectory(prefix="eosg-heos-smoke-") as directory:
        project = make_project(directory)
        home = Path(directory) / "home"
        env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / "config"),
               "XDG_DATA_HOME": str(home / "data"), "XDG_CACHE_HOME": str(home / "cache")}
        subprocess.run([args.godot, "--headless", "--path", str(project), "--import"], env=env,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300)
        command = [args.godot, "--headless", "--path", str(project), "--script", str(CASES / "run.gd"), "--",
                   f"--eosg-heos-smoke-dir={CASES}"]
        try:
            run = subprocess.run(command, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=900)
            output, returncode = run.stdout, run.returncode
        except subprocess.TimeoutExpired as expired:
            output, returncode = expired.stdout or b"", -1
    output = output.decode("utf-8", "replace")
    if args.log:
        args.log.write_text(output, encoding="utf-8")
    lines = output.splitlines()
    results, stray, finished = parse(lines)
    counts = {"passed": 0, "expected failures": 0, "skipped": 0}
    failures = []
    for name in sorted(names):
        for phase in PHASES:
            problems = results.get((phase, name), [])
            if name in handle_args and problems:
                problems = [p for p in problems if not EMPTY_HANDLE.match(p.removeprefix("engine error: "))]
            issues = expected.get((phase, name))
            if (phase, name) not in results:
                if finished:
                    failures.append(f"{phase} {name}: did not run")
                continue
            if problems is None:
                counts["skipped"] += 1
            elif issues and problems:
                counts["expected failures"] += 1
                if args.verbose:
                    print(f"expected failure ({', '.join(f'#{i}' for i in issues)}): {phase} {name}: {problems[0]}")
            elif issues:
                failures.append(f"{phase} {name}: passed, remove it from the expected failures for "
                                f"{', '.join(f'#{i}' for i in issues)} in tests/heos_smoke/manual.json")
            elif problems:
                failures.append(f"{phase} {name}: " + "\n    ".join(problems))
            else:
                counts["passed"] += 1
                if args.verbose:
                    print(f"ok: {phase} {name}")
    printed = sorted(name for phase, name in results if phase == "print")
    if finished and not printed:
        failures.append("print: no heos class was checked")
    for name in printed:
        if results[("print", name)]:
            failures.append(f"print {name}: {results[('print', name)][0]}")
        else:
            counts["passed"] += 1
    checked = sorted(name for phase, name in results if phase == "var_bytes")
    if finished and not checked:
        failures.append("var_bytes: the check of var_bytes.gd did not run")
    for name in checked:
        if results[("var_bytes", name)]:
            failures.append(f"var_bytes {name}: " + "\n    ".join(results[("var_bytes", name)]))
        else:
            counts["passed"] += 1
    for key in stale_entries(manual, names):
        failures.append(f"tests/heos_smoke/manual.json names {key}, which is not a public heos method")
    for failure in failures:
        print(f"fail: {failure}")
    for line in stray:
        print(f"unexpected engine error outside a case: {line}")
    print(", ".join(f"{count} {label}" for label, count in counts.items()) + f", {len(failures)} failed, {len(stray)} unexpected engine errors")
    if not finished or returncode != 0:
        print("error: the heos smoke test did not finish, output follows", file=sys.stderr)
        sys.stderr.write("\n".join(lines[-40:]) + "\n")
        return 1
    return 1 if failures or stray else 0


if __name__ == "__main__":
    sys.exit(main())
