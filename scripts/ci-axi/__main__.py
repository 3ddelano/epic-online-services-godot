import os
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

VERSION = "1.0.0"
REPO = Path(__file__).resolve().parents[2]
TOOL = "python3 scripts/ci-axi"
DESCRIPTION = "Runs EOSG's CI checks locally, with the same commands as the GitHub workflows"
VENV = Path(os.environ.get("EOSG_CI_VENV", Path.home() / ".cache" / "eosg-ci-axi" / "venv"))
SDK_INCLUDE = Path(os.environ.get("EOSG_SDK_INCLUDE", REPO / "thirdparty" / "eos-sdk" / "SDK" / "Include"))
CLANG_FORMAT_VERSION = "16.0.2"
CLANG_FORMAT_FILES = re.compile(r"\.(c|h|cc|cpp|cxx|c\+\+|hh|hpp|hxx|h\+\+|inl|ipp|tcc|tpp|cu|cuh)$")
DETAIL_LIMIT = 1200
LINT = ["comments", "gdscript-types", "clang-format", "unit-tests", "gen", "csharp"]
NATIVE = ["build", "api", "conformance", "heos-smoke", "doc-snippets", "csharp-runtime"]
CI_JOBS = {
    "comments": "Lint / No comments (ratchet)",
    "gdscript-types": "Lint / Typed heos GDScript",
    "clang-format": "Lint / clang-format",
    "unit-tests": "Lint / Generator unit tests",
    "gen": "Builds / Generated bindings up to date",
    "csharp": "Lint / C# wrappers compile",
    "build": "Builds / Linux x86_64 Debug",
    "api": "Builds / Public API and conformance",
    "conformance": "Builds / Public API and conformance",
    "heos-smoke": "Builds / Public API and conformance",
    "doc-snippets": "Builds / Public API and conformance",
    "csharp-runtime": "Builds / Public API and conformance",
}
COMMANDS = {
    "lint": "run the Lint workflow's checks and the generated-bindings check (default)",
    "all": "lint, then build the plugin and run the public API, conformance, heos smoke, doc snippet and C# runtime checks",
    "run": "run the named checks: run <check> [<check> ...]",
    "fix": "apply the automatic fixes: clang-format and regenerated bindings",
    "list": "list the checks, the CI job each mirrors, and whether it can run here",
    "setup": "create the tool's Python environment with libclang and clang-format 16",
}
FLAGS = {
    "lint": {"--full", "--base"},
    "all": {"--full", "--base", "--godot", "--title"},
    "run": {"--full", "--base", "--godot", "--title"},
    "fix": set(),
    "list": set(),
    "setup": set(),
}
VALUE_FLAGS = {"--base", "--godot", "--title"}


def toon_value(value):
    text = str(value)
    if text == "" or text != text.strip() or re.search(r'[,:"\n\[\]{}]', text) or text.lower() in ("true", "false", "null"):
        return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'
    return text


def toon_table(name, fields, rows):
    lines = [f"{name}[{len(rows)}]{{{','.join(fields)}}}:"]
    for row in rows:
        lines.append("  " + ",".join(toon_value(row[f]) for f in fields))
    return lines


def toon_list(name, items):
    return [f"{name}[{len(items)}]:"] + ["  " + item for item in items]


def home(path):
    text = str(path)
    user = str(Path.home())
    return "~" + text[len(user):] if text.startswith(user) else text


def progress(message):
    print(message, file=sys.stderr, flush=True)


def run(cmd, timeout=1800, env=None):
    start = time.monotonic()
    try:
        proc = subprocess.run(cmd, cwd=REPO, capture_output=True, text=True, timeout=timeout,
                              env={**os.environ, **(env or {})})
        output = (proc.stdout + proc.stderr).strip()
        return proc.returncode, output, time.monotonic() - start
    except subprocess.TimeoutExpired:
        return 124, f"timed out after {timeout}s", time.monotonic() - start
    except FileNotFoundError as error:
        return 127, str(error), time.monotonic() - start


def tail(text, lines=40):
    return "\n".join(text.splitlines()[-lines:])


def version_of(binary):
    code, output, _ = run([binary, "--version"], timeout=30)
    return output if code == 0 else ""


def find_python_with_libclang():
    candidates = [os.environ.get("EOSG_CI_PYTHON"), str(VENV / "bin" / "python"), sys.executable]
    for candidate in candidates:
        if candidate and Path(candidate).exists():
            code, _, _ = run([candidate, "-c", "import clang.cindex"], timeout=60)
            if code == 0:
                return candidate
    return None


def find_clang_format():
    candidates = [os.environ.get("EOSG_CLANG_FORMAT"), str(VENV / "bin" / "clang-format"), shutil.which("clang-format")]
    candidates += sorted(str(p) for p in Path.home().glob(".cache/pre-commit/repo*/py_env-*/bin/clang-format"))
    for candidate in candidates:
        if candidate and Path(candidate).exists() and f"version {CLANG_FORMAT_VERSION}" in version_of(candidate):
            return candidate
    return None


def find_dotnet():
    for candidate in (os.environ.get("EOSG_DOTNET"), shutil.which("dotnet"), str(Path.home() / ".dotnet" / "dotnet")):
        if candidate and Path(candidate).exists():
            return candidate
    return None


def find_godot(option):
    for candidate in (option, os.environ.get("EOSG_GODOT"), shutil.which("godot4.7"), str(Path.home() / ".local" / "bin" / "godot4.7"), shutil.which("godot")):
        if candidate and (Path(candidate).exists() or shutil.which(candidate)):
            return candidate
    return None


def find_godot_mono():
    candidates = [os.environ.get("EOSG_GODOT_MONO"), shutil.which("godot4.7-mono"), shutil.which("godot-mono")]
    candidates += [str(p) for p in sorted((Path.home() / ".local" / "opt").glob("Godot_v4.7*_mono_linux_x86_64/Godot_v4.7*_mono_linux.x86_64"), reverse=True)]
    for candidate in candidates:
        if candidate and Path(candidate).exists():
            return candidate
    return None


def merge_base(ref):
    code, output, _ = run(["git", "merge-base", "HEAD", ref], timeout=60)
    return output.strip() if code == 0 else None


def plural(count, word):
    return f"{count} {word}" + ("" if count == 1 else "s")


def unformatted(binary, files):
    code, output, seconds = run([binary, "--dry-run", "--Werror", "-style=file", *files])
    bad = sorted({line.split(":", 1)[0] for line in output.splitlines() if re.match(r"^[^:\s]+:\d+:\d+: (error|warning):", line)})
    return code, bad, seconds


def result(name, status, summary, detail="", seconds=0.0, fix=None):
    return {"name": name, "status": status, "summary": summary, "detail": detail, "seconds": round(seconds, 1), "fix": fix}


def check_comments(opts):
    code, output, seconds = run([sys.executable, "scripts/check_comments.py"])
    if code != 0:
        return result("comments", "fail", "new code comments found", tail(output), seconds,
                      "remove the comments (ADRs hold decisions, see adr/0001-no-code-comments.md)")
    base = merge_base(opts["base"])
    if base is None:
        return result("comments", "pass", f"no new comments; baseline growth not checked ({opts['base']} not found)", "", seconds)
    code, output, extra = run([sys.executable, "scripts/check_comments.py", "--base", base])
    if code != 0:
        return result("comments", "fail", f"the comment baseline grew compared with {opts['base']}", tail(output), seconds + extra,
                      "never add entries to scripts/comment-baseline.json; remove the comments instead")
    return result("comments", "pass", "no new comments, baseline did not grow", "", seconds + extra)


def check_gdscript_types(opts):
    code, output, seconds = run([sys.executable, "scripts/check_gdscript_types.py"])
    if code == 0:
        return result("gdscript-types", "pass", "all heos declarations are typed", "", seconds)
    return result("gdscript-types", "fail", "untyped declarations in heos", tail(output), seconds,
                  "add a static type to each listed declaration (`: Type`, `:=` or `-> Type`)")


def clang_format_files():
    code, output, _ = run(["git", "ls-files"], timeout=60)
    return [f for f in output.splitlines() if CLANG_FORMAT_FILES.search(f) and not f.endswith(".cs") and (REPO / f).is_file()]


def check_clang_format(opts):
    binary = find_clang_format()
    if binary is None:
        return result("clang-format", "skip", f"clang-format {CLANG_FORMAT_VERSION} not found", "", 0,
                      f"{TOOL} setup")
    files = clang_format_files()
    code, bad, seconds = unformatted(binary, files)
    if code == 0:
        return result("clang-format", "pass", f"{plural(len(files), 'file')} formatted", "", seconds)
    return result("clang-format", "fail", f"{plural(len(bad), 'file')} not formatted", "\n".join(bad), seconds, f"{TOOL} fix")


def check_unit_tests(opts):
    python = find_python_with_libclang()
    if python is None:
        return result("unit-tests", "skip", "no Python with libclang", "", 0, f"{TOOL} setup")
    code, output, seconds = run([python, "-m", "unittest", "discover", "-s", "tests", "-t", "."])
    ran = re.search(r"Ran (\d+) tests?", output)
    count = ran.group(1) if ran else "?"
    if code == 0:
        return result("unit-tests", "pass", f"{count} tests passed", "", seconds)
    return result("unit-tests", "fail", f"{count} tests ran, some failed", tail(output, 60), seconds,
                  "refresh goldens for an intended generator change with EOSG_UPDATE_GOLDEN=1")


def check_gen(opts):
    python = find_python_with_libclang()
    if python is None:
        return result("gen", "skip", "no Python with libclang", "", 0, f"{TOOL} setup")
    if not SDK_INCLUDE.is_dir():
        return result("gen", "skip", "EOS SDK not extracted in thirdparty/eos-sdk/SDK", "", 0,
                      "extract the EOS C SDK into thirdparty/eos-sdk/SDK (see AGENTS.md)")
    code, output, seconds = run([python, "scripts/gen", "--check", "--sdk", str(SDK_INCLUDE)])
    if code == 0:
        return result("gen", "pass", "generated files are up to date", "", seconds)
    return result("gen", "fail", "generated files are stale or the specs are invalid", tail(output), seconds, f"{TOOL} fix")


def check_csharp(opts):
    dotnet = find_dotnet()
    if dotnet is None:
        return result("csharp", "skip", "dotnet not found", "", 0, "install the .NET 8 SDK, or set EOSG_DOTNET")
    code, output, seconds = run([dotnet, "build", "tests/csharp", "-nologo"], env={"DOTNET_CLI_TELEMETRY_OPTOUT": "1"})
    errors = sorted({line.strip() for line in output.splitlines() if ": error " in line})
    if code == 0:
        return result("csharp", "pass", "C# wrappers compile", "", seconds)
    return result("csharp", "fail", f"{plural(len(errors), 'C# error')}", "\n".join(errors) or tail(output), seconds,
                  "fix the generator (scripts/gen/render_cs.py) or the hand-written csharp/EOSG.cs and Manual.cs")


def check_build(opts):
    scons = shutil.which("scons")
    if scons is None:
        return result("build", "skip", "scons not found", "", 0, "python3 -m pip install scons")
    code, output, seconds = run([scons, "dev_build=yes", f"-j{os.cpu_count() or 4}"], timeout=3600)
    if code == 0:
        return result("build", "pass", "the plugin built", "", seconds)
    errors = [line for line in output.splitlines() if "error" in line.lower()]
    return result("build", "fail", "scons failed", "\n".join(errors[:30]) or tail(output), seconds)


def check_api(opts):
    godot = find_godot(opts["godot"])
    if godot is None:
        return result("api", "skip", "Godot not found", "", 0, f"{TOOL} run api --godot <path to godot 4.7>")
    title = opts["title"] or run(["git", "log", "-1", "--format=%s"], timeout=30)[1].strip()
    code, output, seconds = run([sys.executable, "scripts/api_check.py", "--godot", godot, "--base-ref", opts["base"]],
                                env={"PR_TITLE": title})
    if code == 0:
        return result("api", "pass", "public API matches tests/api/eosg_api.txt", tail(output, 10) if "breaking" in output.lower() else "", seconds)
    return result("api", "fail", "public API differs from the manifest or has an unmarked breaking change", tail(output, 60), seconds,
                  "for an intended change run `python3 scripts/api_check.py --update` and commit the manifest; mark breaking changes with ! in the title")


def check_conformance(opts):
    godot = find_godot(opts["godot"])
    if godot is None:
        return result("conformance", "skip", "Godot not found", "", 0, f"{TOOL} run conformance --godot <path to godot 4.7>")
    code, output, seconds = run([sys.executable, "scripts/conformance.py", "--godot", godot], timeout=900)
    last = output.splitlines()[-1] if output else ""
    if code == 0:
        return result("conformance", "pass", last, "", seconds)
    return result("conformance", "fail", last or "conformance failed", tail(output, 40), seconds,
                  "add or fix cases in tests/conformance/manual_cases.json for hand-written bindings")


def check_heos_smoke(opts):
    godot = find_godot(opts["godot"])
    if godot is None:
        return result("heos-smoke", "skip", "Godot not found", "", 0, f"{TOOL} run heos-smoke --godot <path to godot 4.7>")
    code, output, seconds = run([sys.executable, "scripts/heos_smoke.py", "--godot", godot], timeout=1800)
    last = output.splitlines()[-1] if output else ""
    if code == 0:
        return result("heos-smoke", "pass", last, "", seconds)
    return result("heos-smoke", "fail", last or "heos smoke test failed", tail(output, 40), seconds,
                  "fix the heos method, or list it in tests/heos_smoke/manual.json: skip with a reason, or an expected failure with its issue")


def check_doc_snippets(opts):
    godot = find_godot(opts["godot"])
    if godot is None:
        return result("doc-snippets", "skip", "Godot not found", "", 0, f"{TOOL} run doc-snippets --godot <path to godot 4.7>")
    dotnet = find_dotnet()
    command = [sys.executable, "scripts/check_doc_snippets.py", "--godot", godot]
    command += ["--dotnet", dotnet] if dotnet else ["--no-csharp"]
    code, output, seconds = run(command, timeout=900)
    last = output.splitlines()[-1] if output else ""
    if code != 0:
        return result("doc-snippets", "fail", last or "doc snippet check failed", tail(output, 40), seconds,
                      "fix the snippet in docs/docs, or mark one that is not meant to compile with ```gdscript no-check")
    if not dotnet:
        return result("doc-snippets", "skip", "C# snippets not compiled: dotnet not found", "", seconds, "install the .NET 8 SDK")
    return result("doc-snippets", "pass", last, "", seconds)


def check_csharp_runtime(opts):
    godot = find_godot_mono()
    dotnet = find_dotnet()
    if godot is None or dotnet is None:
        missing = "the .NET build of Godot 4.7" if godot is None else "dotnet"
        return result("csharp-runtime", "skip", f"{missing} not found", "", 0, "set EOSG_GODOT_MONO to the Godot 4.7 .NET binary and install the .NET 8 SDK")
    code, output, seconds = run([sys.executable, "scripts/csharp_runtime.py", "--godot", godot, "--dotnet", dotnet], timeout=1800)
    last = output.splitlines()[-1] if output else ""
    if code == 0:
        return result("csharp-runtime", "pass", last, "", seconds)
    return result("csharp-runtime", "fail", last or "C# runtime test failed", tail(output, 40), seconds,
                  "fix csharp/EOSG.cs or the C# generators, or the test in tests/csharp_runtime")


CHECKS = {
    "comments": check_comments,
    "gdscript-types": check_gdscript_types,
    "clang-format": check_clang_format,
    "unit-tests": check_unit_tests,
    "gen": check_gen,
    "csharp": check_csharp,
    "build": check_build,
    "api": check_api,
    "conformance": check_conformance,
    "heos-smoke": check_heos_smoke,
    "doc-snippets": check_doc_snippets,
    "csharp-runtime": check_csharp_runtime,
}


def run_checks(names, opts):
    parallel = [n for n in names if n in LINT]
    sequential = [n for n in names if n in NATIVE]
    results = {}
    if parallel:
        progress(f"running {', '.join(parallel)}")
        with ThreadPoolExecutor(max_workers=len(parallel)) as pool:
            for name, res in zip(parallel, pool.map(lambda n: CHECKS[n](opts), parallel)):
                results[name] = res
    for name in sequential:
        if name in ("api", "conformance", "heos-smoke", "doc-snippets", "csharp-runtime") and results.get("build", {}).get("status") == "fail":
            results[name] = result(name, "skip", "the build failed", "", 0, "fix the build first")
            continue
        progress(f"running {name}")
        results[name] = CHECKS[name](opts)
    return [results[n] for n in names]


def truncate(text, full):
    if full or len(text) <= DETAIL_LIMIT:
        return text, False
    return text[:DETAIL_LIMIT] + f"\n... (truncated, {len(text)} chars total)", True


def report(results, opts, command):
    lines = [f"bin: {home(REPO / 'scripts' / 'ci-axi')}", f"description: {DESCRIPTION}"]
    lines += toon_table("checks", ["name", "status", "seconds", "summary"], results)
    counts = {s: sum(1 for r in results if r["status"] == s) for s in ("pass", "fail", "skip")}
    lines.append(f"result: {counts['pass']} passed, {counts['fail']} failed, {counts['skip']} skipped")
    truncated = False
    failed = [r for r in results if r["status"] == "fail"]
    for r in failed:
        if r["detail"]:
            text, cut = truncate(r["detail"], opts["full"])
            truncated = truncated or cut
            lines.append(f"{r['name']}:")
            lines += ["  " + line for line in text.splitlines()]
    skipped = [r for r in results if r["status"] == "skip"]
    if skipped:
        lines += toon_list("not_verified", [f"{r['name']}: {r['summary']}; CI still runs {CI_JOBS[r['name']]}" for r in skipped])
    hints = []
    for r in failed + skipped:
        if r["fix"]:
            hints.append(f"{r['name']}: Run `{r['fix']}`" if r["fix"].startswith(TOOL) else f"{r['name']}: {r['fix']}")
    if truncated:
        names = " ".join(r["name"] for r in failed)
        hints.append(f"Run `{TOOL} run {names} --full` for the untruncated output")
    if failed:
        hints.append(f"Run `{TOOL} run {failed[0]['name']}` to recheck one check after fixing")
    elif command == "lint":
        hints.append(f"Run `{TOOL} all` to also build and run the API, conformance, heos smoke and doc snippet checks")
    if hints:
        lines += toon_list("help", hints)
    print("\n".join(lines))
    return 1 if failed else 0


def usage_error(message, command=None):
    lines = [f"error: {message}"]
    if command and command in FLAGS:
        valid = ", ".join(sorted(FLAGS[command])) or "none"
        lines.append(f"help: valid flags for `{command}`: {valid} (--help always allowed)")
    else:
        lines.append(f"help: commands: {', '.join(COMMANDS)}; run `{TOOL} --help` for details")
    print("\n".join(lines))
    return 2


def command_help(command):
    if command is None:
        lines = [f"usage: {TOOL} [command] [flags]", f"description: {DESCRIPTION}"]
        lines += toon_list("commands", [f"{name}: {text}" for name, text in COMMANDS.items()])
        lines += toon_list("checks", [f"{name}: {CI_JOBS[name]}" for name in CHECKS])
        lines += toon_list("flags", [
            "--full: show untruncated failure output",
            "--base <ref>: branch to compare against for the comment baseline and breaking API changes (default origin/main)",
            "--godot <path>: Godot 4.7 binary for api, conformance, heos-smoke and doc-snippets (default $EOSG_GODOT, then godot4.7 on PATH)",
            "$EOSG_GODOT_MONO: Godot 4.7 .NET binary for csharp-runtime (default godot4.7-mono on PATH, then ~/.local/opt/Godot_v4.7*_mono_linux_x86_64)",
            "--title <text>: PR title for the breaking-change check (default the last commit's subject)",
        ])
        lines += toon_list("examples", [f"{TOOL}", f"{TOOL} run clang-format gen", f"{TOOL} all --godot ~/bin/godot4.7"])
    else:
        lines = [f"usage: {TOOL} {command}" + (" <check> [<check> ...]" if command == "run" else "") + " [flags]",
                 f"description: {COMMANDS[command]}",
                 f"flags: {', '.join(sorted(FLAGS[command])) or 'none'}"]
    print("\n".join(lines))
    return 0


def list_checks():
    rows = []
    availability = {
        "clang-format": find_clang_format() is not None,
        "unit-tests": find_python_with_libclang() is not None,
        "gen": find_python_with_libclang() is not None and SDK_INCLUDE.is_dir(),
        "csharp": find_dotnet() is not None,
        "build": shutil.which("scons") is not None,
        "api": find_godot(None) is not None,
        "conformance": find_godot(None) is not None,
        "heos-smoke": find_godot(None) is not None,
        "doc-snippets": find_godot(None) is not None,
        "csharp-runtime": find_godot_mono() is not None and find_dotnet() is not None,
    }
    for name in CHECKS:
        rows.append({"name": name, "ci_job": CI_JOBS[name], "runs_here": "yes" if availability.get(name, True) else "no",
                     "profile": "lint" if name in LINT else "all"})
    lines = toon_table("checks", ["name", "profile", "runs_here", "ci_job"], rows)
    missing = [r["name"] for r in rows if r["runs_here"] == "no"]
    hints = [f"Run `{TOOL}` to run the lint checks", f"Run `{TOOL} run <check>` to run one check"]
    if missing:
        hints.insert(0, f"Run `{TOOL} setup` to install what {', '.join(missing)} needs (dotnet, scons and Godot are installed separately)")
    lines += toon_list("help", hints)
    print("\n".join(lines))
    return 0


def setup():
    steps = []
    if not (VENV / "bin" / "python").exists():
        progress(f"creating {VENV}")
        code, output, _ = run([sys.executable, "-m", "venv", str(VENV)], timeout=300)
        if code != 0:
            print("\n".join([f"error: could not create {home(VENV)}", f"detail: {tail(output, 5)}",
                             "help: install the python3-venv package, then run the command again"]))
            return 1
        steps.append(f"created {home(VENV)}")
    pip = [str(VENV / "bin" / "python"), "-m", "pip", "install", "-q"]
    progress("installing libclang and clang-format")
    code, output, _ = run(pip + ["-r", str(REPO / "scripts" / "gen" / "requirements.txt"), f"clang-format=={CLANG_FORMAT_VERSION}"], timeout=900)
    if code != 0:
        print("\n".join(["error: pip install failed", f"detail: {tail(output, 5)}"]))
        return 1
    steps.append(f"installed libclang and clang-format {CLANG_FORMAT_VERSION} in {home(VENV)}")
    lines = toon_list("setup", steps)
    lines += toon_list("help", [f"Run `{TOOL} list` to see which checks can run here", f"Run `{TOOL}` to run the lint checks"])
    print("\n".join(lines))
    return 0


def fix(opts):
    done = []
    binary = find_clang_format()
    if binary:
        _, bad, _ = unformatted(binary, clang_format_files())
        if bad:
            run([binary, "-i", "-style=file", *bad])
        done.append(f"clang-format: reformatted {plural(len(bad), 'file')}" + (f" ({', '.join(bad)})" if bad else ""))
    else:
        done.append(f"clang-format: skipped, clang-format {CLANG_FORMAT_VERSION} not found (run `{TOOL} setup`)")
    python = find_python_with_libclang()
    if python and SDK_INCLUDE.is_dir():
        code, output, _ = run([python, "scripts/gen", "--sdk", str(SDK_INCLUDE)])
        done.append("gen: regenerated the bindings" if code == 0 else f"gen: failed: {tail(output, 3)}")
    else:
        done.append("gen: skipped, needs libclang and the extracted EOS SDK")
    code, output, _ = run(["git", "status", "--short"], timeout=60)
    changed = [line for line in output.splitlines() if line.strip()]
    lines = toon_list("fixed", done)
    lines.append(f"changed_files: {len(changed)}")
    lines += toon_list("help", ["Run `git diff` to review the changes", f"Run `{TOOL}` to check again"])
    print("\n".join(lines))
    return 0


def parse(argv):
    if any(a in ("-v", "-V", "--version") for a in argv) and len(argv) == 1:
        print(VERSION)
        sys.exit(0)
    command = argv[0] if argv and not argv[0].startswith("-") else "lint"
    rest = argv[1:] if argv and not argv[0].startswith("-") else argv
    if command not in COMMANDS:
        return None, usage_error(f"unknown command `{command}`")
    if "--help" in rest or "-h" in rest:
        return None, command_help(command if argv and not argv[0].startswith("-") else None)
    opts = {"full": False, "base": "origin/main", "godot": None, "title": None, "checks": []}
    i = 0
    while i < len(rest):
        arg = rest[i]
        if arg.startswith("--"):
            name, _, value = arg.partition("=")
            if name not in FLAGS[command]:
                return None, usage_error(f"unknown flag {name} for `{command}`", command)
            if name in VALUE_FLAGS:
                if not value:
                    i += 1
                    if i >= len(rest):
                        return None, usage_error(f"{name} needs a value", command)
                    value = rest[i]
                opts[name[2:]] = value
            else:
                opts[name[2:]] = True
        elif command == "run":
            if arg not in CHECKS:
                return None, usage_error(f"unknown check `{arg}`; checks: {', '.join(CHECKS)}", command)
            opts["checks"].append(arg)
        else:
            return None, usage_error(f"unexpected argument `{arg}` for `{command}`", command)
        i += 1
    if command == "run" and not opts["checks"]:
        return None, usage_error(f"`run` needs at least one check; checks: {', '.join(CHECKS)}", command)
    return (command, opts), None


def main(argv):
    parsed, code = parse(argv)
    if parsed is None:
        return code
    command, opts = parsed
    if command == "list":
        return list_checks()
    if command == "setup":
        return setup()
    if command == "fix":
        return fix(opts)
    names = LINT if command == "lint" else LINT + NATIVE if command == "all" else opts["checks"]
    return report(run_checks(names, opts), opts, command)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
