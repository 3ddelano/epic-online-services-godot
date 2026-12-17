import base64
import html
import json
import re

STATUSES = ("passed", "failed", "timed_out", "skipped", "manual")
STATUS_LABELS = {"passed": "passed", "failed": "failed", "timed_out": "timed out", "skipped": "skipped", "manual": "manual"}
SKIP_LABELS = {
    "needs_epic_accounts": "needs Epic accounts",
    "dev_auth_down": "Dev Auth down",
    "needs_portal_setup": "needs portal setup",
    "needs_platform": "needs another platform",
    "needs_friends": "needs two Epic accounts that are friends",
}
KIND_LABELS = {"api": "API behaviours", "walk": "Sample mission walks"}
PLAYER_LABELS = {"device": "Device ID", "fresh": "new Device ID", "epic": "Epic account"}
ERROR_LINE = re.compile(r"^(ERROR|SCRIPT ERROR|USER ERROR|USER SCRIPT ERROR): ")
SCRIPT_ERROR_LINE = re.compile(r"^(SCRIPT ERROR|USER SCRIPT ERROR): ")
CONTINUATION = re.compile(r"^\s+at: ")
LOG_TAIL_LINES = 30
DEVICE_PLAYER_LEFTOVER = "a throwaway product user per new Device ID player (its device id is deleted)"
POOLED_PLAYER_LEFTOVER = "a reusable Device ID test player, created on first use and kept for later runs"


def engine_errors(log, expected=()):
    patterns = [re.compile(pattern) for pattern in expected]
    errors, lines = [], log.splitlines()
    for index, line in enumerate(lines):
        if not ERROR_LINE.match(line):
            continue
        text = line
        if index + 1 < len(lines) and CONTINUATION.match(lines[index + 1]):
            text += " " + lines[index + 1].strip()
        if not any(pattern.search(text) for pattern in patterns):
            errors.append(text)
    return errors


def has_script_error(log, expected=()):
    return any(SCRIPT_ERROR_LINE.match(error) for error in engine_errors(log, expected))


def relevant_log(log):
    lines = log.splitlines()
    keep = set(range(max(0, len(lines) - LOG_TAIL_LINES), len(lines)))
    for index, line in enumerate(lines):
        if ERROR_LINE.match(line) or " [ERROR] " in line or line.startswith("E2E failed") or line.startswith("E2E timeout"):
            keep.update(range(max(0, index - 2), min(len(lines), index + 3)))
    picked, previous = [], None
    for index in sorted(keep):
        if previous is not None and index != previous + 1:
            picked.append("...")
        picked.append(lines[index])
        previous = index
    return picked


def shot_name(scenario_id, role):
    return f"{scenario_id.replace('/', '__')}.{role}.png"


def evaluate(scenario, players, duration_s):
    steps, cleanups, errors, logs, operation_failures, private = [], [], [], [], [], []
    screenshots = []
    problems, skip = [], None
    for player in players:
        result = player.get("result")
        player_errors = engine_errors(player.get("log", ""), scenario.expected_errors)
        errors += [f"{player['role']}: {error}" for error in player_errors]
        if result is None:
            if player.get("killed"):
                problems.append(f"{player['role']} did not stop after the time limit and was ended by the runner")
            else:
                problems.append(f"{player['role']} ended without a result (exit code {player.get('exit_code')})")
            continue
        steps += result.get("steps", [])
        cleanups += result.get("cleanups", [])
        operation_failures += [f"{player['role']}: {text}" for text in result.get("operation_failures", [])]
        private += result.get("private", [])
        if result.get("screenshot") and player.get("shot"):
            screenshots.append({"player": player["role"], "file": shot_name(scenario.id, player["role"]), "withheld": ""})
        elif result.get("screenshot_withheld"):
            screenshots.append({"player": player["role"], "file": "", "withheld": result["screenshot_withheld"]})
        if result.get("skip") and skip is None:
            skip = result["skip"]
    steps.sort(key=lambda step: step.get("started_ms", 0))
    failed_steps = [step for step in steps if step.get("status") == "failed"]
    timeout_steps = [step for step in steps if step.get("status") == "timeout"]
    stopped_steps = [step for step in steps if step.get("status") == "stopped"]
    status, reason, category = "passed", "", ""
    if problems or failed_steps or errors:
        status = "failed"
        if failed_steps:
            reason = step_reason(failed_steps[0])
        elif errors:
            reason = "engine error: " + errors[0]
        else:
            reason = problems[0]
    elif timeout_steps:
        status = "timed_out"
        reason = step_reason(timeout_steps[0])
    elif skip:
        status, category = "skipped", skip.get("category", "")
        reason = f"{SKIP_LABELS.get(category, category)}: {skip.get('reason', '')}"
    elif stopped_steps:
        status = "failed"
        reason = step_reason(stopped_steps[0])
    if status in ("failed", "timed_out"):
        logs = [{"player": player["role"], "lines": relevant_log(player.get("log", ""))} for player in players]
    signed_in = [player for player in players if (player.get("result") or {}).get("signed_in")]
    leaves = list(scenario.leaves) if status != "skipped" and len(signed_in) == len(players) else []
    leaves += [DEVICE_PLAYER_LEFTOVER] * sum(1 for player in signed_in if player["kind"] == "fresh")
    return {
        "id": scenario.id,
        "kind": scenario.kind,
        "feature": scenario.feature,
        "title": scenario.title,
        "screenshots": screenshots,
        "status": status,
        "reason": reason,
        "skip_category": category,
        "duration_s": round(duration_s, 1),
        "players": [{"role": player["role"], "kind": player["kind"]} for player in players],
        "steps": steps,
        "cleanups": cleanups,
        "errors": errors + problems,
        "operation_failures": operation_failures,
        "logs": logs,
        "covers": list(scenario.covers),
        "leaves": leaves,
        "private": private,
    }


def step_reason(step):
    text = f"{step.get('player', '')}: {step.get('keyword', '')} {step.get('text', '')}".strip()
    if step.get("expected") or step.get("actual"):
        text += f" (expected {step.get('expected')}, got {step.get('actual')})"
    if step.get("detail"):
        text += f": {step['detail']}"
    return text


def skipped(scenario, category, reason):
    return {
        "id": scenario.id, "kind": scenario.kind, "feature": scenario.feature, "title": scenario.title, "screenshots": [], "status": "skipped",
        "reason": f"{SKIP_LABELS.get(category, category)}: {reason}", "skip_category": category, "duration_s": 0.0,
        "players": [{"role": role, "kind": kind} for role, kind in scenario.players.items()],
        "steps": [], "cleanups": [], "errors": [], "operation_failures": [], "logs": [],
        "covers": list(scenario.covers), "leaves": [], "private": [],
    }


def broken(scenario, reason):
    result = skipped(scenario, "", "")
    result.update({"status": "failed", "reason": reason, "errors": [reason]})
    return result


def manual_result(entry):
    return {
        "id": "", "kind": entry.kind, "feature": entry.feature, "title": entry.title, "screenshots": [], "status": "manual", "reason": entry.reason,
        "skip_category": "", "duration_s": 0.0, "players": [], "steps": [], "cleanups": [], "errors": [],
        "operation_failures": [], "logs": [], "covers": list(entry.covers), "leaves": [], "private": [],
    }


def count_statuses(results):
    return {status: sum(1 for result in results if result["status"] == status) for status in STATUSES}


def totals_text(totals):
    return ", ".join(f"{totals[status]} {STATUS_LABELS[status]}" for status in STATUSES)


def build(run, results, coverage, masker, new_pooled_players=0, chapters=None):
    totals = count_statuses(results)
    chapters = chapters or {}
    leftovers = {POOLED_PLAYER_LEFTOVER: new_pooled_players} if new_pooled_players else {}
    cleanup_failures = []
    for result in results:
        for text in result["leaves"]:
            leftovers[text] = leftovers.get(text, 0) + 1
        for cleanup in result["cleanups"]:
            if not cleanup.get("ok"):
                cleanup_failures.append(f"{result['id']}: {cleanup.get('player', '')}: {cleanup.get('text', '')} {cleanup.get('detail', '')}".strip())
    known_issues = [f"{result['id']}: {step.get('player', '')}: {step.get('text', '')}"
                    for result in results for step in result["steps"] if step.get("issue") and step.get("status") == "passed"]
    features = {}
    for result in results:
        features.setdefault((result.get("kind", "api"), result["feature"]), []).append({key: value for key, value in result.items() if key not in ("private", "leaves")})
    order = list(chapters)
    walk_order = lambda name: order.index(name) if name in order else len(order)
    keys = sorted(features, key=lambda key: (0, 0, key[1]) if key[0] == "api" else (1, walk_order(key[1]), key[1]))
    report = {
        "run": run,
        "totals": totals,
        "kinds": [{"kind": kind, "title": KIND_LABELS[kind], "totals": count_statuses([result for result in results if result.get("kind", "api") == kind])}
                  for kind in KIND_LABELS if any(key[0] == kind for key in keys)],
        "features": [{"name": name, "kind": kind, "title": chapters.get(name, name) if kind == "walk" else name.replace("_", " ").capitalize(), "scenarios": features[(kind, name)]}
                     for kind, name in keys],
        "coverage": coverage,
        "leaves_at_epic": [{"text": text, "count": count} for text, count in sorted(leftovers.items())],
        "cleanup_failures": cleanup_failures,
        "known_issues": known_issues,
    }
    return masker.mask_value(report)


def exit_code(totals):
    if totals["failed"]:
        return 1
    if totals["timed_out"]:
        return 3
    return 0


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
    return [f"{name}[{len(items)}]:"] + ["  " + str(item) for item in items]


def summary_lines(report, paths):
    run = report["run"]
    lines = [f"run: {run['id']}, Godot {run['godot_version']}, {run['jobs']} parallel, {run['epic_accounts']} Epic account(s), Dev Auth {run['dev_auth']}, walks {run.get('walks', 'headless')}"]
    rows = []
    for feature in report["features"]:
        for scenario in feature["scenarios"]:
            passed_steps = sum(1 for step in scenario["steps"] if step["status"] == "passed")
            summary = scenario["reason"] if scenario["status"] != "passed" else f"{passed_steps} steps"
            label = f"walks/{feature['name']}" if feature.get("kind") == "walk" else feature["name"]
            rows.append({"scenario": scenario["id"] or f"{label}: {scenario['title']}", "status": STATUS_LABELS[scenario["status"]],
                         "seconds": scenario["duration_s"], "summary": summary})
    lines += toon_table("scenarios", ["scenario", "status", "seconds", "summary"], rows)
    totals = report["totals"]
    lines.append("result: " + totals_text(totals) + f" in {run['duration_s']} s")
    for kind in report.get("kinds", []):
        lines.append(f"{kind['kind']}: {totals_text(kind['totals'])}")
    coverage = report["coverage"]
    lines.append(f"coverage: {coverage['heos_covered']} of {coverage['heos_total']} public H* methods, {len(coverage['low_level'])} EOS interface methods, {len(coverage['manual_only'])} only on the manual list")
    if report["cleanup_failures"]:
        lines += toon_list("cleanup_failed", report["cleanup_failures"])
    if report.get("known_issues"):
        lines += toon_list("known_issues", report["known_issues"])
    lines += toon_list("leaves_at_epic", [f"{item['count']} x {item['text']}" for item in report["leaves_at_epic"]])
    shots = [f"{scenario['id']}: {shot['player']}: {shot['file']}" for feature in report["features"] for scenario in feature["scenarios"]
             for shot in scenario.get("screenshots", []) if shot.get("file")]
    if shots:
        lines += toon_list("screenshots", shots)
    lines.append(f"report: {paths['html']}")
    lines.append(f"json: {paths['json']}")
    if paths.get("logs"):
        lines.append(f"logs: {paths['logs']}")
    return lines


CSS = """
:root{color-scheme:light dark;--bg:#fff;--fg:#1c1c1c;--muted:#666;--line:#ddd;--card:#f7f7f7;--passed:#1a7f37;--failed:#c62828;--timed_out:#b26a00;--skipped:#57606a;--manual:#6639ba}
@media (prefers-color-scheme:dark){:root{--bg:#161616;--fg:#e8e8e8;--muted:#9a9a9a;--line:#333;--card:#1f1f1f;--passed:#57c96f;--failed:#ff7b72;--timed_out:#e3a23a;--skipped:#9aa4ae;--manual:#b392f0}}
body{margin:0;padding:24px;background:var(--bg);color:var(--fg);font:15px/1.5 system-ui,sans-serif}
main{max-width:980px;margin:0 auto}
h1{font-size:22px;margin:0 0 4px}h2{font-size:17px;margin:28px 0 8px}h3{font-size:15px;margin:20px 0 6px}
h2.kind{font-size:20px;margin:40px 0 0;padding-top:16px;border-top:2px solid var(--line)}
img.shot{max-width:100%;border:1px solid var(--line);border-radius:6px}
.muted{color:var(--muted)}
.totals{display:flex;flex-wrap:wrap;gap:8px;margin:16px 0}
.total{border:1px solid var(--line);border-radius:8px;padding:8px 14px;background:var(--card)}
.total b{display:block;font-size:20px}
.badge{display:inline-block;min-width:74px;text-align:center;border-radius:10px;padding:1px 8px;font-size:12px;font-weight:600;color:#fff;background:var(--skipped)}
.passed .badge,.badge.passed{background:var(--passed)}.failed .badge,.badge.failed{background:var(--failed)}
.timed_out .badge,.badge.timed_out{background:var(--timed_out)}.manual .badge,.badge.manual{background:var(--manual)}
@media (prefers-color-scheme:dark){.badge{color:#111}}
details{border:1px solid var(--line);border-radius:8px;margin:6px 0;background:var(--card)}
summary{cursor:pointer;padding:8px 12px;display:flex;gap:10px;align-items:baseline}
summary .title{flex:1}summary .time{color:var(--muted);font-size:13px;white-space:nowrap}
.body{padding:4px 14px 12px;border-top:1px solid var(--line)}
table{border-collapse:collapse;width:100%}td{padding:3px 8px 3px 0;vertical-align:top}
td.kw{font-weight:600;white-space:nowrap}td.who,td.ms{color:var(--muted);white-space:nowrap;font-size:13px}
tr.failed td.text,tr.failed td.kw{color:var(--failed)}tr.timeout td.text,tr.timeout td.kw{color:var(--timed_out)}tr.stopped td.text{color:var(--muted)}
.detail{display:block;font-size:13px;color:var(--muted)}
pre{overflow:auto;background:var(--bg);border:1px solid var(--line);border-radius:6px;padding:8px;font-size:12px;line-height:1.4}
ul{margin:4px 0;padding-left:20px}code{font-size:13px}
.reason{margin:6px 0}
"""


def e(value):
    return html.escape(str(value))


def render_step(step):
    mark = {"passed": "ok", "failed": "FAILED", "timeout": "TIMED OUT", "stopped": "stopped"}.get(step["status"], step["status"])
    detail = ""
    if step.get("expected") or step.get("actual"):
        detail += f"<span class=\"detail\">expected {e(step['expected'])}, got {e(step['actual'])}</span>"
    if step.get("detail"):
        detail += f"<span class=\"detail\">{e(step['detail'])}</span>"
    return (f"<tr class=\"{e(step['status'])}\"><td class=\"kw\">{e(step['keyword'].capitalize())}</td><td class=\"who\">{e(step['player'])}</td>"
            f"<td class=\"text\">{e(step['text'])}{detail}</td><td class=\"ms\">{e(mark)}</td><td class=\"ms\">{e(step['duration_ms'])} ms</td></tr>")


def render_scenario(scenario, shots=None):
    status = scenario["status"]
    players = ", ".join(f"{player['role']} ({PLAYER_LABELS.get(player['kind'], player['kind'])})" for player in scenario["players"])
    parts = []
    if scenario["reason"]:
        parts.append(f"<p class=\"reason\"><b>{e(STATUS_LABELS[status].capitalize())}:</b> {e(scenario['reason'])}</p>")
    if players:
        parts.append(f"<p class=\"muted\">Players: {e(players)}</p>")
    if scenario["steps"]:
        parts.append("<table>" + "".join(render_step(step) for step in scenario["steps"]) + "</table>")
    if scenario["cleanups"]:
        items = "".join(f"<li>{e(cleanup['player'])}: {e(cleanup['text'])}: {'done' if cleanup['ok'] else 'FAILED ' + e(cleanup.get('detail', ''))}</li>" for cleanup in scenario["cleanups"])
        parts.append(f"<h3>Cleanup</h3><ul>{items}</ul>")
    if scenario["errors"]:
        parts.append("<h3>Errors</h3><pre>" + e("\n".join(scenario["errors"])) + "</pre>")
    if scenario["operation_failures"]:
        parts.append("<h3>Calls that reported a failure</h3><pre>" + e("\n".join(scenario["operation_failures"])) + "</pre>")
    for shot in scenario.get("screenshots", []):
        data = (shots or {}).get(shot.get("file", ""))
        if data:
            encoded = base64.b64encode(data).decode("ascii")
            parts.append(f"<h3>What {e(shot['player'])} saw when the walk ended</h3><img class=\"shot\" alt=\"The sample's window of {e(shot['player'])}\" src=\"data:image/png;base64,{encoded}\">")
        elif shot.get("withheld"):
            parts.append(f"<p class=\"muted\">No screenshot of {e(shot['player'])}: {e(shot['withheld'])}.</p>")
    for log in scenario["logs"]:
        parts.append(f"<h3>Log of {e(log['player'])}</h3><pre>" + e("\n".join(log["lines"])) + "</pre>")
    if scenario["covers"]:
        parts.append("<p class=\"muted\">Covers: " + ", ".join(f"<code>{e(name)}</code>" for name in scenario["covers"]) + "</p>")
    opened = " open" if status in ("failed", "timed_out") else ""
    time = f"{scenario['duration_s']} s" if status not in ("manual", "skipped") or scenario["duration_s"] else ""
    return (f"<details class=\"{e(status)}\"{opened}><summary><span class=\"badge\">{e(STATUS_LABELS[status])}</span>"
            f"<span class=\"title\">{e(scenario['title'])}</span><span class=\"time\">{e(time)}</span></summary>"
            f"<div class=\"body\">{''.join(parts)}</div></details>")


def render_html(report, shots=None):
    run, totals, coverage = report["run"], report["totals"], report["coverage"]
    out = ["<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">",
           f"<title>EOSG end-to-end run {e(run['id'])}</title><style>{CSS}</style></head><body><main>",
           "<h1>EOSG end-to-end behaviour run</h1>",
           f"<p class=\"muted\">{e(run['started'])} · run id {e(run['id'])} · Godot {e(run['godot_version'])} on {e(run['platform'])} · {e(run['duration_s'])} s · "
           f"{e(run['jobs'])} parallel · {e(run['epic_accounts'])} Epic account(s) · Dev Auth {e(run['dev_auth'])}"
           + (f" · walks {e(run['walks'])}" if run.get("walks") else "")
           + (f" · only {e(KIND_LABELS[run['kind']].lower())}" if run.get("kind") else "")
           + (f" · filter: {e(' '.join(run['filters']))}" if run.get("filters") else "") + "</p>",
           "<div class=\"totals\">"]
    for status in STATUSES:
        out.append(f"<div class=\"total\"><b>{totals[status]}</b><span class=\"badge {status}\">{e(STATUS_LABELS[status])}</span></div>")
    out.append("</div>")
    kinds = {kind["kind"]: kind for kind in report.get("kinds", [])}
    shown_kind = None
    for feature in report["features"]:
        kind = feature.get("kind", "api")
        if kind != shown_kind and kind in kinds:
            shown_kind = kind
            kind_text = ", ".join(f"{count} {STATUS_LABELS[status]}" for status, count in kinds[kind]["totals"].items() if count)
            out.append(f"<h2 class=\"kind\" id=\"{e(kind)}\">{e(kinds[kind]['title'])} <span class=\"muted\">({e(kind_text)})</span></h2>")
        counts = {status: sum(1 for scenario in feature["scenarios"] if scenario["status"] == status) for status in STATUSES}
        text = ", ".join(f"{count} {STATUS_LABELS[status]}" for status, count in counts.items() if count)
        out.append(f"<h2>{e(feature.get('title') or feature['name'])} <span class=\"muted\">({e(text)})</span></h2>")
        out += [render_scenario(scenario, shots) for scenario in feature["scenarios"]]
    if report.get("known_issues"):
        out.append("<h2>Known issues that still show</h2><ul>" + "".join(f"<li>{e(text)}</li>" for text in report["known_issues"]) + "</ul>")
    out.append("<h2>What this run leaves at Epic</h2>")
    if report["leaves_at_epic"]:
        out.append("<ul>" + "".join(f"<li>{item['count']} × {e(item['text'])}</li>" for item in report["leaves_at_epic"]) + "</ul>")
    else:
        out.append("<p class=\"muted\">Nothing.</p>")
    if report["cleanup_failures"]:
        out.append("<h3>Cleanup that failed</h3><ul>" + "".join(f"<li>{e(text)}</li>" for text in report["cleanup_failures"]) + "</ul>")
    out.append(f"<h2>Coverage</h2><p>{coverage['heos_covered']} of {coverage['heos_total']} public <code>H*</code> methods are exercised by a scenario, "
               f"plus {len(coverage['low_level'])} low-level <code>EOS.*</code> interface methods. {len(coverage['manual_only'])} more are only on the manual list.</p>")
    out.append(f"<details><summary><span class=\"title\">{len(coverage['uncovered'])} public H* methods no scenario covers</span></summary><div class=\"body\">")
    by_class = {}
    for name in coverage["uncovered"]:
        by_class.setdefault(name.split(".")[0], []).append(name.split(".", 1)[1])
    out.append("<table>" + "".join(f"<tr><td class=\"kw\">{e(owner)}</td><td>{e(', '.join(methods))}</td></tr>" for owner, methods in sorted(by_class.items())) + "</table></div></details>")
    out.append("</main></body></html>")
    return "\n".join(out)


def write(report, directory, shots=None):
    directory.mkdir(parents=True, exist_ok=True)
    json_path, html_path = directory / "report.json", directory / "report.html"
    json_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    html_path.write_text(render_html(report, shots), encoding="utf-8")
    for name, data in (shots or {}).items():
        (directory / "screenshots").mkdir(exist_ok=True)
        (directory / "screenshots" / name).write_bytes(data)
    return {"json": json_path, "html": html_path}
