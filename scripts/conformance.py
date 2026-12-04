import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
CASES = REPO / "tests" / "conformance"
NULL_HANDLE = re.compile(r'^ERROR: Parameter "(s_\w+Interface|m_internal)" is null\.$')
CONTINUATION = re.compile(r"^\s+(at: |GDScript backtrace|\[\d+\] )")
EXIT_LEAK = re.compile(r"^ERROR: (\d+ resources still in use|\d+ RID allocations of type '\w+' were leaked) at exit\b")


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/conformance.py",
                                     description="Call every binding before the platform exists and check its failure value and the engine log.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT", "godot4.7"), help="Godot binary matching sample/project.godot")
    args = parser.parse_args()
    run = subprocess.run([args.godot, "--headless", "--path", str(REPO / "sample"), "--script", str(CASES / "run.gd"), "--",
                          f"--eosg-conformance-dir={CASES}"], capture_output=True, text=True)
    lines = (run.stdout + run.stderr).splitlines()
    failures, unexpected, counts = [], [], {"ok": 0, "skip": 0}
    allowed = False
    finished = False
    for line in lines:
        if line == "CONFORMANCE DONE":
            finished = True
        if line.startswith("CASE "):
            status, _, rest = line[5:].partition(" ")
            if status == "fail":
                failures.append(rest)
            else:
                counts[status] += 1
        elif NULL_HANDLE.match(line):
            allowed = True
        elif finished and EXIT_LEAK.match(line):
            allowed = True
        elif CONTINUATION.match(line) and allowed:
            continue
        elif line.startswith(("ERROR:", "SCRIPT ERROR:")):
            unexpected.append(line)
            allowed = False
        else:
            allowed = False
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
