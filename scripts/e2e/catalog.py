import json
import re
from dataclasses import dataclass, field
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
E2E = REPO / "tests" / "e2e"
SCENARIOS = E2E / "scenarios"
MANUAL = E2E / "manual.json"
HEOS_CASES = REPO / "tests" / "heos_smoke" / "cases.json"
EOS_GD = REPO / "sample" / "addons" / "epic-online-services-godot" / "eos.gd"

PLAYER_KINDS = ("device", "fresh", "epic")
PLATFORMS = ("linux", "macos", "windows")
DEFAULT_TIMEOUT_S = 120
CONSTANT = re.compile(r"^const\s+([A-Z_]+)\s*(?::\s*[\w\[\], ]+)?\s*:?=\s*", re.MULTILINE)
FUNCTION = re.compile(r"^func\s+(\w+)\s*\(", re.MULTILINE)
NAME = re.compile(r"^[a-z][a-z0-9_]*$")
FIELDS = {
    "TITLE": str,
    "PLAYERS": dict,
    "COVERS": list,
    "TIMEOUT": int,
    "SIGN_IN": bool,
    "LEAVES": list,
    "EXPECTED_ERRORS": list,
    "PLATFORMS": list,
}
REQUIRED = ("TITLE", "PLAYERS", "COVERS")


@dataclass
class Scenario:
    id: str
    feature: str
    name: str
    path: Path
    title: str = ""
    players: dict = field(default_factory=dict)
    covers: list = field(default_factory=list)
    timeout: int = DEFAULT_TIMEOUT_S
    sign_in: bool = True
    leaves: list = field(default_factory=list)
    expected_errors: list = field(default_factory=list)
    platforms: list = field(default_factory=list)
    problems: list = field(default_factory=list)

    @property
    def epic_accounts(self):
        return sum(1 for kind in self.players.values() if kind == "epic")

    @property
    def device_players(self):
        return sum(1 for kind in self.players.values() if kind == "device")

    @property
    def requirements(self):
        counts = {kind: sum(1 for value in self.players.values() if value == kind) for kind in PLAYER_KINDS}
        labels = {"device": "Device ID player", "fresh": "new Device ID player", "epic": "Epic account"}
        parts = [f"{counts[kind]} {labels[kind]}" + ("" if counts[kind] == 1 else "s") for kind in PLAYER_KINDS if counts[kind]]
        if self.platforms:
            parts.append("only on " + "/".join(self.platforms))
        return ", ".join(parts)


@dataclass
class Manual:
    feature: str
    title: str
    reason: str
    covers: list = field(default_factory=list)


def literal_end(text, start):
    decoder = json.JSONDecoder()
    try:
        _, end = decoder.raw_decode(text, start)
    except ValueError:
        return None
    return end


def read_constants(source):
    constants, problems = {}, []
    for match in CONSTANT.finditer(source):
        name = match.group(1)
        if name not in FIELDS:
            continue
        end = literal_end(source, match.end())
        if end is None:
            problems.append(f"{name} is not a JSON-compatible literal (double-quoted strings, no trailing commas, no expressions)")
            continue
        value = json.loads(source[match.end():end])
        if not isinstance(value, FIELDS[name]) or (FIELDS[name] is int and isinstance(value, bool)):
            problems.append(f"{name} must be {FIELDS[name].__name__}")
            continue
        constants[name] = value
    return constants, problems


def parse_scenario(path, root=SCENARIOS):
    relative = path.relative_to(root)
    feature = relative.parts[0] if len(relative.parts) == 2 else ""
    scenario = Scenario(id=relative.with_suffix("").as_posix(), feature=feature, name=path.stem, path=path)
    if len(relative.parts) != 2:
        scenario.problems.append("scenarios live at tests/e2e/scenarios/<feature>/<name>.gd")
    for part in relative.with_suffix("").parts:
        if not NAME.match(part):
            scenario.problems.append(f"`{part}` must be lower snake case")
    source = path.read_text(encoding="utf-8")
    constants, problems = read_constants(source)
    scenario.problems += problems
    for name in REQUIRED:
        if name not in constants and not any(p.startswith(name + " ") for p in problems):
            scenario.problems.append(f"const {name} is missing")
    scenario.title = constants.get("TITLE", "")
    scenario.players = constants.get("PLAYERS", {})
    scenario.covers = constants.get("COVERS", [])
    scenario.timeout = constants.get("TIMEOUT", DEFAULT_TIMEOUT_S)
    scenario.sign_in = constants.get("SIGN_IN", True)
    scenario.leaves = constants.get("LEAVES", [])
    scenario.expected_errors = constants.get("EXPECTED_ERRORS", [])
    scenario.platforms = constants.get("PLATFORMS", [])
    if "TITLE" in constants and not scenario.title.strip():
        scenario.problems.append("TITLE is empty")
    if "PLAYERS" in constants and not scenario.players:
        scenario.problems.append("PLAYERS needs at least one player")
    functions = set(FUNCTION.findall(source))
    for role, kind in scenario.players.items():
        if kind not in PLAYER_KINDS:
            scenario.problems.append(f"player `{role}` is `{kind}`; kinds: {', '.join(PLAYER_KINDS)}")
        if not NAME.match(role):
            scenario.problems.append(f"player name `{role}` must be lower snake case")
        elif role not in functions:
            scenario.problems.append(f"no `func {role}()` for the player `{role}`")
    if not 10 <= scenario.timeout <= 900:
        scenario.problems.append("TIMEOUT must be 10 to 900 seconds")
    for name in ("COVERS", "LEAVES", "EXPECTED_ERRORS", "PLATFORMS"):
        if not all(isinstance(item, str) and item for item in constants.get(name, [])):
            scenario.problems.append(f"{name} must hold non-empty strings")
    for platform in scenario.platforms:
        if platform not in PLATFORMS:
            scenario.problems.append(f"unknown platform `{platform}`; platforms: {', '.join(PLATFORMS)}")
    for pattern in scenario.expected_errors:
        try:
            re.compile(pattern)
        except (re.error, TypeError):
            scenario.problems.append(f"EXPECTED_ERRORS has an invalid pattern `{pattern}`")
    return scenario


def load_scenarios(root=SCENARIOS):
    return [parse_scenario(path, root) for path in sorted(root.rglob("*.gd"))]


def load_manual(path=MANUAL):
    entries, problems = [], []
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        return [], [f"{path.name}: {error}"]
    for index, item in enumerate(data.get("manual", [])):
        missing = [key for key in ("feature", "title", "reason") if not str(item.get(key, "")).strip()]
        if missing:
            problems.append(f"{path.name}: entry {index + 1} has no {', '.join(missing)}")
            continue
        entries.append(Manual(item["feature"], item["title"], item["reason"], list(item.get("covers", []))))
    return entries, problems


def heos_methods(path=HEOS_CASES):
    data = json.loads(path.read_text(encoding="utf-8"))
    return sorted({case["case"] for case in data["cases"]})


def eos_methods(path=EOS_GD):
    names, outer, inner = set(), "", ""
    for line in path.read_text(encoding="utf-8").splitlines():
        top = re.match(r"^class (\w+)", line)
        nested = re.match(r"^\tclass (\w+)", line)
        method = re.match(r"^\t\tstatic func (\w+)\(", line)
        if top:
            outer, inner = top.group(1), ""
        elif nested:
            inner = nested.group(1)
        elif method and outer and inner.endswith("Interface") and not method.group(1).startswith("_"):
            names.add(f"EOS.{outer}.{inner}.{method.group(1)}")
    return sorted(names)


def catalog_problems(scenarios, manual, manual_problems, heos, eos):
    problems = list(manual_problems)
    known = set(heos) | set(eos)
    titles = {}
    for scenario in scenarios:
        problems += [f"{scenario.id}: {problem}" for problem in scenario.problems]
        for name in scenario.covers:
            if name not in known:
                problems.append(f"{scenario.id}: COVERS names `{name}`, which is not a public H* method or an EOS interface method")
        if scenario.title and scenario.title in titles:
            problems.append(f"{scenario.id}: same TITLE as {titles[scenario.title]}")
        titles.setdefault(scenario.title, scenario.id)
    for entry in manual:
        for name in entry.covers:
            if name not in known:
                problems.append(f"manual.json: `{entry.title}` covers `{name}`, which is not a public H* method or an EOS interface method")
    return problems


def coverage(scenarios, manual, heos):
    by_method = {}
    for scenario in scenarios:
        for name in scenario.covers:
            by_method.setdefault(name, []).append(scenario.id)
    manual_only = sorted({name for entry in manual for name in entry.covers if name not in by_method and name in set(heos)})
    covered = sorted(name for name in heos if name in by_method)
    uncovered = sorted(name for name in heos if name not in by_method and name not in manual_only)
    low_level = sorted(name for name in by_method if name.startswith("EOS."))
    return {
        "heos_total": len(heos),
        "heos_covered": len(covered),
        "covered": {name: by_method[name] for name in covered},
        "manual_only": manual_only,
        "uncovered": uncovered,
        "low_level": {name: by_method[name] for name in low_level},
    }


def select(scenarios, filters):
    if not filters:
        return list(scenarios)
    chosen = []
    for scenario in scenarios:
        for text in filters:
            if text == scenario.feature or text == scenario.id or text in scenario.id:
                chosen.append(scenario)
                break
    return chosen
