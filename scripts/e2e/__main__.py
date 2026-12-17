import json
import os
import secrets
import shutil
import subprocess
import sys
import time
from pathlib import Path

import catalog
import masking
import report as reporting
import runner

VERSION = "1.0.0"
REPO = Path(__file__).resolve().parents[2]
TOOL = "python3 scripts/e2e"
DESCRIPTION = "Runs EOSG's live end-to-end behaviour scenarios against Epic's backend and writes a report"
OUT_ROOT = REPO / ".verification" / "e2e"
ACCOUNTS_ENV = "EOSG_E2E_ACCOUNTS"
EXIT_USAGE, EXIT_ENVIRONMENT = 2, 4
COMMANDS = {
    "run": "run every scenario, or the ones matching the filters (default)",
    "list": "list the scenarios with what each needs, and the manual list",
}
FLAGS = {
    "run": {"--godot", "--jobs", "--accounts", "--keep-logs", "--set", "--out"},
    "list": set(),
}
VALUE_FLAGS = {"--godot", "--jobs", "--accounts", "--set", "--out"}


def progress(message):
    print(message, file=sys.stderr, flush=True)


def home(path):
    text = str(path)
    user = str(Path.home())
    return "~" + text[len(user):] if text.startswith(user) else text


def usage_error(message, command=None):
    lines = [f"error: {message}"]
    if command in FLAGS:
        lines.append(f"help: valid flags for `{command}`: {', '.join(sorted(FLAGS[command])) or 'none'} (--help always allowed)")
    else:
        lines.append(f"help: commands: {', '.join(COMMANDS)}; run `{TOOL} --help` for details")
    print("\n".join(lines))
    return EXIT_USAGE


def environment_error(message, fix):
    print("\n".join([f"error: {message}", f"help: {fix}"]))
    return EXIT_ENVIRONMENT


def command_help():
    lines = [f"usage: {TOOL} [run] [<feature or name filter> ...] [flags]", f"       {TOOL} list [<filter> ...]", f"description: {DESCRIPTION}"]
    lines += reporting.toon_list("commands", [f"{name}: {text}" for name, text in COMMANDS.items()])
    lines += reporting.toon_list("flags", [
        "--godot <path>: Godot binary (default $EOSG_GODOT, then godot4.7)",
        "--jobs <n>: scenarios to run at the same time (default 4)",
        f"--accounts <a,b>: Dev Auth credential names of the Epic accounts the run may use (default ${ACCOUNTS_ENV}, else none); each is used by one player at a time",
        "--keep-logs: keep every player's masked Godot log next to the report",
        "--set <key=value>: a setting scenarios read, e.g. --set stat_name=kills (default stat_sum)",
        "--out <dir>: report directory (default .verification/e2e/<timestamp>)",
        "$EOSG_E2E_PLAYERS: where the reusable Device ID players live (default ~/.cache/eosg-e2e/players)",
    ])
    lines += reporting.toon_list("exit_codes", ["0: nothing failed", "1: a scenario failed", "2: usage", "3: nothing failed, but a scenario timed out waiting for the backend", "4: environment (Godot, build, sample/.env)"])
    lines += reporting.toon_list("examples", [TOOL, f"{TOOL} lobbies", f"{TOOL} run auth/dev_auth_login --accounts user1", f"{TOOL} list"])
    print("\n".join(lines))
    return 0


def parse(argv):
    if argv in (["-v"], ["-V"], ["--version"]):
        print(VERSION)
        return None, 0
    command = argv[0] if argv and argv[0] in COMMANDS else "run"
    rest = argv[1:] if argv and argv[0] in COMMANDS else argv
    if "--help" in rest or "-h" in rest:
        return None, command_help()
    opts = {"godot": None, "jobs": "4", "accounts": os.environ.get(ACCOUNTS_ENV, ""), "keep-logs": False, "set": [], "out": None, "filters": []}
    index = 0
    while index < len(rest):
        arg = rest[index]
        if arg.startswith("--"):
            name, _, value = arg.partition("=")
            if name not in FLAGS[command]:
                return None, usage_error(f"unknown flag {name} for `{command}`", command)
            if name in VALUE_FLAGS:
                if not value:
                    index += 1
                    if index >= len(rest):
                        return None, usage_error(f"{name} needs a value", command)
                    value = rest[index]
                if name == "--set":
                    opts["set"].append(value)
                else:
                    opts[name[2:]] = value
            else:
                opts[name[2:]] = True
        else:
            opts["filters"].append(arg)
        index += 1
    if not opts["jobs"].isdigit() or int(opts["jobs"]) < 1:
        return None, usage_error("--jobs needs a number from 1 up", command)
    settings = {}
    for item in opts["set"]:
        key, separator, value = item.partition("=")
        if not separator or not key:
            return None, usage_error("--set needs key=value", command)
        settings[key] = value
    opts["settings"] = settings
    opts["accounts"] = [name.strip() for name in opts["accounts"].split(",") if name.strip()]
    return (command, opts), None


def load_catalog():
    scenarios = catalog.load_scenarios()
    manual, manual_problems = catalog.load_manual()
    heos = catalog.heos_methods()
    problems = catalog.catalog_problems(scenarios, manual, manual_problems, heos, catalog.eos_methods())
    return scenarios, manual, heos, problems


def list_scenarios(opts):
    scenarios, manual, heos, problems = load_catalog()
    chosen = catalog.select(scenarios, opts["filters"])
    rows = [{"scenario": s.id, "needs": s.requirements, "limit_s": s.timeout, "title": s.title} for s in chosen]
    lines = reporting.toon_table("scenarios", ["scenario", "needs", "limit_s", "title"], rows)
    lines += reporting.toon_table("manual", ["feature", "title", "reason"], [{"feature": m.feature, "title": m.title, "reason": m.reason} for m in manual])
    coverage = catalog.coverage(scenarios, manual, heos)
    lines.append(f"coverage: {coverage['heos_covered']} of {coverage['heos_total']} public H* methods, {len(coverage['low_level'])} EOS interface methods")
    if problems:
        lines += reporting.toon_list("problems", problems)
    lines += reporting.toon_list("help", [f"Run `{TOOL}` to run them all", f"Run `{TOOL} <feature or name>` to run some",
                                         f"Run `{TOOL} --accounts <a,b>` to give the run Epic accounts (Dev Auth credential names)"])
    print("\n".join(lines))
    return EXIT_USAGE if problems else 0


def known_display_names():
    try:
        output = subprocess.run([sys.executable, str(REPO / "scripts" / "devauth"), "list", "--json"], capture_output=True, text=True, timeout=20).stdout
        return [entry.get("display_name", "") for entry in json.loads(output).values()]
    except (OSError, ValueError, subprocess.TimeoutExpired, AttributeError):
        return []


def run(opts):
    scenarios, manual, heos, problems = load_catalog()
    if problems:
        print("\n".join(["error: the scenario catalog is invalid"] + reporting.toon_list("problems", problems)))
        return EXIT_USAGE
    chosen = catalog.select(scenarios, opts["filters"])
    if not chosen:
        return usage_error(f"no scenario matches `{' '.join(opts['filters'])}`; run `{TOOL} list`")
    godot = runner.find_godot(opts["godot"])
    if godot is None:
        return environment_error("Godot not found", f"{TOOL} --godot <path to godot 4.7>, or set EOSG_GODOT")
    version = runner.godot_version(godot)
    if not version:
        return environment_error(f"{godot} did not report a version", f"{TOOL} --godot <path to godot 4.7>")
    if not (runner.SAMPLE / ".env").is_file():
        return environment_error("sample/.env is missing", "copy sample/.env.example to sample/.env and fill in the product's credentials")
    if not runner.plugin_built():
        return environment_error("the plugin's debug library is not built for this platform", "scons dev_build=yes")
    if not (runner.SAMPLE / ".godot" / "global_script_class_cache.cfg").exists():
        progress("importing the sample project")
        if not runner.import_sample(godot):
            return environment_error("the sample project did not import", f"{godot} --headless --path sample --import")
    masker = masking.Masker(env=masking.read_env(runner.SAMPLE / ".env"), names=known_display_names())
    masker.add(str(REPO), ".")
    pool = runner.AccountPool(opts["accounts"], runner.lease_dir())
    busy = pool.claim()
    run_id = "e2e-" + secrets.token_hex(3)
    work_dir = runner.make_work_dir()
    started = time.time()
    devices = runner.DevicePool(runner.players_dir())
    current = runner.Run(godot, run_id, int(opts["jobs"]), pool, devices, opts["settings"], work_dir, progress)
    if busy:
        progress(f"{len(busy)} Epic account(s) are in use by another run and are left out")
    try:
        results = current.run_all(chosen)
        return finish(opts, current, results, masker, started, version, (scenarios, manual, heos))
    except KeyboardInterrupt:
        print("error: interrupted; the players this run started cleaned up and stopped, no report was written")
        return 130
    finally:
        pool.unclaim()
        shutil.rmtree(work_dir, ignore_errors=True)


def finish(opts, current, results, masker, started, version, loaded):
    scenarios, manual, heos = loaded
    for result in results:
        for text in result["private"]:
            masker.add(text)
    if not opts["filters"]:
        results += [reporting.manual_result(entry) for entry in manual]
    run_info = {
        "id": current.run_id,
        "started": time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(started)),
        "duration_s": round(time.time() - started, 1),
        "godot_version": version,
        "platform": runner.PLATFORM,
        "jobs": current.jobs,
        "epic_accounts": len(current.pool.names),
        "dev_auth": "up" if current.auth_up else "down",
        "filters": opts["filters"],
    }
    built = reporting.build(run_info, results, catalog.coverage(scenarios, manual, heos), masker, current.devices.created)
    out = Path(opts["out"]) if opts["out"] else OUT_ROOT / time.strftime("%Y%m%d-%H%M%S", time.localtime(started))
    paths = reporting.write(built, out)
    shown = {"html": home(paths["html"]), "json": home(paths["json"])}
    if opts["keep-logs"]:
        logs = out / "logs"
        logs.mkdir(parents=True, exist_ok=True)
        for scenario_id, by_player in current.logs.items():
            for role, text in by_player.items():
                (logs / f"{scenario_id.replace('/', '__')}.{role}.log").write_text(masker.mask(text), encoding="utf-8")
        shown["logs"] = home(logs)
    print("\n".join(masker.mask(line) for line in reporting.summary_lines(built, shown)))
    return reporting.exit_code(built["totals"])


def main(argv):
    parsed, code = parse(argv)
    if parsed is None:
        return code
    command, opts = parsed
    if command == "list":
        return list_scenarios(opts)
    return run(opts)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
