import json
import re
from dataclasses import dataclass, field
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
E2E = REPO / "tests" / "e2e"
SCENARIOS = E2E / "scenarios"
WALKS = E2E / "walks"
MANUAL = E2E / "manual.json"
MISSIONS = REPO / "sample" / "missions" / "catalog.gd"
HEOS_CASES = REPO / "tests" / "heos_smoke" / "cases.json"
EOS_GD = REPO / "sample" / "addons" / "epic-online-services-godot" / "eos.gd"

WALK_PREFIX = "walks/"
PLAYER_KINDS = ("device", "fresh", "epic")
PLATFORMS = ("linux", "macos", "windows")
DEFAULT_TIMEOUT_S = 120
CHAPTER = re.compile(r"^\t\tid = \"(\w+)\", title = \"([^\"]+)\", color", re.MULTILINE)
MISSION = re.compile(r"^\t\t\t\{id = \"(\w+)\", title = \"([^\"]+)\"(.*)\},?$", re.MULTILINE)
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
    "MISSION": str,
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
    kind: str = "api"
    mission: str = ""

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
    mission: str = ""

    @property
    def kind(self):
        return "walk" if self.mission else "api"


@dataclass
class Mission:
    id: str
    title: str
    chapter: str
    chapter_title: str
    needs: str = ""
    players: int = 1


def load_missions(path=MISSIONS):
    source = path.read_text(encoding="utf-8")
    chapters = [(match.start(), match.group(1), match.group(2)) for match in CHAPTER.finditer(source)]
    missions = []
    for match in MISSION.finditer(source):
        owner = [chapter for chapter in chapters if chapter[0] < match.start()]
        if not owner:
            continue
        needs = re.search(r"needs = \"(\w+)\"", match.group(3))
        players = re.search(r"players = (\d+)", match.group(3))
        missions.append(Mission(match.group(1), match.group(2), owner[-1][1], owner[-1][2], needs.group(1) if needs else "", int(players.group(1)) if players else 1))
    return missions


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


def parse_scenario(path, root=SCENARIOS, kind="api"):
    relative = path.relative_to(root)
    feature = relative.parts[0] if len(relative.parts) == 2 else ""
    prefix = WALK_PREFIX if kind == "walk" else ""
    scenario = Scenario(id=prefix + relative.with_suffix("").as_posix(), feature=feature, name=path.stem, path=path, kind=kind)
    if len(relative.parts) != 2:
        scenario.problems.append("walks live at tests/e2e/walks/<chapter>/<name>.gd" if kind == "walk" else "scenarios live at tests/e2e/scenarios/<feature>/<name>.gd")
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
    scenario.mission = constants.get("MISSION", "")
    if kind == "walk" and not scenario.mission:
        scenario.problems.append("const MISSION is missing: a walk names the mission of sample/missions/catalog.gd it walks")
    if kind != "walk" and scenario.mission:
        scenario.problems.append("MISSION is only for walks (tests/e2e/walks/)")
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


def load_scenarios(root=SCENARIOS, walks=WALKS):
    scenarios = [parse_scenario(path, root) for path in sorted(root.rglob("*.gd"))]
    if walks is not None and Path(walks).is_dir():
        scenarios += [parse_scenario(path, walks, "walk") for path in sorted(Path(walks).rglob("*.gd"))]
    return scenarios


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
        entries.append(Manual(item["feature"], item["title"], item["reason"], list(item.get("covers", [])), str(item.get("mission", ""))))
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


def walk_problems(scenarios, manual, missions):
    problems = []
    by_id = {mission.id: mission for mission in missions}
    walked = set()
    for scenario in scenarios:
        if scenario.kind != "walk" or not scenario.mission:
            continue
        mission = by_id.get(scenario.mission)
        if mission is None:
            problems.append(f"{scenario.id}: MISSION names `{scenario.mission}`, which is not in sample/missions/catalog.gd")
            continue
        walked.add(mission.id)
        if scenario.feature != mission.chapter:
            problems.append(f"{scenario.id}: the mission `{mission.id}` is in the chapter `{mission.chapter}`, so its walk lives in tests/e2e/walks/{mission.chapter}/")
        if len(scenario.players) > 2:
            problems.append(f"{scenario.id}: a walk has one or two players (Player 1 and Player 2)")
    for entry in manual:
        if not entry.mission:
            continue
        if entry.mission not in by_id:
            problems.append(f"manual.json: `{entry.title}` names the mission `{entry.mission}`, which is not in sample/missions/catalog.gd")
        elif entry.feature != by_id[entry.mission].chapter:
            problems.append(f"manual.json: `{entry.title}` names the mission `{entry.mission}`, so its feature is the chapter `{by_id[entry.mission].chapter}`")
        walked.add(entry.mission)
    for mission in missions:
        if mission.id not in walked:
            problems.append(f"the mission `{mission.id}` has no walk: add tests/e2e/walks/{mission.chapter}/{mission.id}.gd, or an entry with \"mission\": \"{mission.id}\" and a reason in tests/e2e/manual.json")
    return problems


def catalog_problems(scenarios, manual, manual_problems, heos, eos, missions=None):
    problems = list(manual_problems)
    if missions is not None:
        problems += walk_problems(scenarios, manual, missions)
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


def select(scenarios, filters, kind=""):
    scenarios = [scenario for scenario in scenarios if not kind or scenario.kind == kind]
    if not filters:
        return list(scenarios)
    chosen = []
    for scenario in scenarios:
        for text in filters:
            if text == scenario.feature or text == scenario.id or text in scenario.id:
                chosen.append(scenario)
                break
    return chosen
