import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
CASES = REPO / "tests" / "conformance"
NULL_HANDLE = re.compile(r'^ERROR: (The (\w+) interface is not available: create the platform first, or check HPlatform\.is_interface_available\("\2"\)'
                         r'|EOSG\w+ has no EOS handle, or the platform it came from was released)\.$')
NULL_OPTIONS = re.compile(r'^ERROR: (options is null|Parameter "p_ptr" is null)\.$')
CONTINUATION = re.compile(r"^\s+(at: |GDScript backtrace|\[\d+\] )")


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/conformance.py",
                                     description="Call every binding before the platform exists and check its failure value and the engine log.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT", "godot4.7"), help="Godot binary matching sample/project.godot")
    args = parser.parse_args()
    run = subprocess.run([args.godot, "--headless", "--path", str(REPO / "sample"), "--script", str(CASES / "run.gd"), "--",
                          f"--eosg-conformance-dir={CASES}"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    lines = run.stdout.splitlines()
    failures, unexpected, counts = [], [], {"ok": 0, "skip": 0}
    errors = []
    allowed = False
    for line in lines:
        if line.startswith("CASE "):
            status, _, rest = line[5:].partition(" ")
            null_options = rest.split(": ", 1)[0].endswith("(null)")
            unexpected += [error for error in errors if not NULL_OPTIONS.match(error) or not null_options]
            errors = []
            if status == "fail":
                failures.append(rest)
            else:
                counts[status] += 1
        elif NULL_HANDLE.match(line):
            allowed = True
        elif CONTINUATION.match(line) and allowed:
            continue
        elif line.startswith(("ERROR:", "SCRIPT ERROR:")):
            errors.append(line)
            allowed = True
        else:
            allowed = False
    unexpected += errors
    for failure in failures:
        print(f"fail: {failure}")
    for line in unexpected:
        print(f"unexpected engine error: {line}")
    done = "CONFORMANCE DONE" in lines
    print(f"{counts['ok']} passed, {len(failures)} failed, {counts['skip']} skipped, {len(unexpected)} unexpected engine errors")
    if not done or run.returncode != 0:
        print("error: the conformance run did not finish, output follows", file=sys.stderr)
        sys.stderr.write("\n".join(lines[-40:]) + "\n")
        return 1
    return 1 if failures or unexpected else 0


if __name__ == "__main__":
    sys.exit(main())
