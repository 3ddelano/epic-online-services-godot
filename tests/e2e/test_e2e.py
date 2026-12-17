import json
import pathlib
import subprocess
import sys
import tempfile
import threading
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "e2e"))

import catalog
import masking
import report
import runner

HEX_ID = "0123456789abcdef0123456789abcdef"
SCENARIO = """extends "../../scenario.gd"

const TITLE := "Two players meet"
const PLAYERS := {"owner": "device", "member": "epic"}
const COVERS := [
	"HLobbies.create_lobby_async",
	"EOS.KWS.KWSInterface.query_age_gate"
]
const TIMEOUT := 90
const LEAVES := ["a player report"]
const EXPECTED_ERRORS := ["expected to fail"]


func owner() -> void:
	pass


func member() -> void:
	pass
"""


def write_scenario(root, relative, source):
    path = pathlib.Path(root) / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(source, encoding="utf-8")
    return path


def parse(source, relative="lobbies/meet.gd"):
    with tempfile.TemporaryDirectory() as root:
        return catalog.parse_scenario(write_scenario(root, relative, source), pathlib.Path(root))


def step(status="passed", player="owner", keyword="then", text="it works", started_ms=1, **extra):
    return {"keyword": keyword, "text": text, "player": player, "status": status, "detail": "", "expected": "", "actual": "",
            "started_ms": started_ms, "duration_ms": 5, **extra}


def player(role="owner", kind="device", steps=None, log="", skip=None, result=True, signed_in=True, **extra):
    data = {"player": role, "kind": kind, "finished": True, "signed_in": signed_in, "note": "", "skip": skip or {}, "steps": steps if steps is not None else [step(player=role)],
            "cleanups": [{"text": "signs out", "player": role, "ok": True, "detail": "", "duration_ms": 3}], "operation_failures": [], "private": []}
    return {"role": role, "kind": kind, "result": data if result else None, "exit_code": 0, "killed": False, "log": log, **extra}


class CatalogTest(unittest.TestCase):
    def test_repo_catalog_is_valid(self):
        scenarios = catalog.load_scenarios()
        manual, manual_problems = catalog.load_manual()
        problems = catalog.catalog_problems(scenarios, manual, manual_problems, catalog.heos_methods(), catalog.eos_methods(), catalog.load_missions())
        self.assertEqual(problems, [])
        self.assertGreaterEqual(len(scenarios), 10)
        self.assertGreaterEqual(len(manual), 3)

    def test_repo_scenarios_run_without_epic_accounts_or_skip(self):
        scenarios = catalog.load_scenarios()
        self.assertTrue(any(scenario.epic_accounts == 0 for scenario in scenarios))
        for scenario in scenarios:
            expected = bool(scenario.epic_accounts)
            self.assertEqual(runner.skip_reason(scenario, 0, True) is not None, expected, scenario.id)

    def test_metadata_is_read_from_the_script(self):
        scenario = parse(SCENARIO)
        self.assertEqual(scenario.problems, [])
        self.assertEqual((scenario.id, scenario.feature, scenario.name), ("lobbies/meet", "lobbies", "meet"))
        self.assertEqual(scenario.players, {"owner": "device", "member": "epic"})
        self.assertEqual(scenario.covers, ["HLobbies.create_lobby_async", "EOS.KWS.KWSInterface.query_age_gate"])
        self.assertEqual((scenario.timeout, scenario.epic_accounts, scenario.sign_in), (90, 1, True))
        self.assertEqual(scenario.requirements, "1 Device ID player, 1 Epic account")
        self.assertEqual((scenario.device_players, parse(SCENARIO.replace('"device"', '"fresh"')).requirements), (1, "1 new Device ID player, 1 Epic account"))

    def test_problems_are_reported(self):
        cases = {
            'const PLAYERS := {"owner": "device", "member": "epic"}': ('const PLAYERS := {"owner": "robot", "member": "epic"}', "kinds: device, fresh, epic"),
            "func member() -> void:": ("func guest() -> void:", "no `func member()`"),
            'const TITLE := "Two players meet"': ('const TITLE := ""', "TITLE is empty"),
            "const TIMEOUT := 90": ("const TIMEOUT := 5", "TIMEOUT must be"),
            '"EOS.KWS.KWSInterface.query_age_gate"\n]': ('"EOS.KWS.KWSInterface.query_age_gate",\n]', "COVERS is not a JSON-compatible literal"),
            'const LEAVES := ["a player report"]': ("const LEAVES := 3", "LEAVES must be list"),
            'const EXPECTED_ERRORS := ["expected to fail"]': ('const EXPECTED_ERRORS := ["("]', "invalid pattern"),
        }
        for old, (new, message) in cases.items():
            self.assertIn(old, SCENARIO)
            problems = parse(SCENARIO.replace(old, new)).problems
            self.assertTrue(any(message in problem for problem in problems), (message, problems))
        self.assertTrue(any("const COVERS is missing" in p for p in parse(SCENARIO.replace("const COVERS", "const OTHER")).problems))
        self.assertTrue(any("<feature>/<name>.gd" in p for p in parse(SCENARIO, "meet.gd").problems))
        self.assertTrue(any("lower snake case" in p for p in parse(SCENARIO, "Lobbies/meet.gd").problems))

    def test_unknown_coverage_names_are_errors(self):
        scenario = parse(SCENARIO.replace("HLobbies.create_lobby_async", "HLobbies.no_such_method"))
        manual = [catalog.Manual("auth", "Portal login", "needs a person", ["HAuth.nope"])]
        problems = catalog.catalog_problems([scenario], manual, [], ["HLobbies.create_lobby_async"], ["EOS.KWS.KWSInterface.query_age_gate"])
        self.assertEqual(len(problems), 2)
        self.assertIn("HLobbies.no_such_method", problems[0])
        self.assertIn("HAuth.nope", problems[1])

    def test_known_names_come_from_the_generated_lists(self):
        heos, eos = catalog.heos_methods(), catalog.eos_methods()
        self.assertIn("HLobbies.create_lobby_async", heos)
        self.assertIn("EOS.KWS.KWSInterface.query_age_gate", eos)
        self.assertNotIn("EOS.KWS.QueryAgeGateOptions._to_string", eos)

    def test_coverage_lists_what_no_scenario_covers(self):
        heos = ["HAuth.login_account_portal_async", "HLobbies.create_lobby_async", "HLobbies.join_async"]
        manual = [catalog.Manual("auth", "Portal login", "needs a person", ["HAuth.login_account_portal_async"])]
        result = catalog.coverage([parse(SCENARIO)], manual, heos)
        self.assertEqual((result["heos_total"], result["heos_covered"]), (3, 1))
        self.assertEqual(result["uncovered"], ["HLobbies.join_async"])
        self.assertEqual(result["manual_only"], ["HAuth.login_account_portal_async"])
        self.assertEqual(list(result["low_level"]), ["EOS.KWS.KWSInterface.query_age_gate"])

    def test_filters_match_a_feature_or_part_of_a_name(self):
        scenarios = [parse(SCENARIO), parse(SCENARIO, "auth/login.gd"), parse(SCENARIO, "auth/logout.gd")]
        self.assertEqual([s.id for s in catalog.select(scenarios, [])], ["lobbies/meet", "auth/login", "auth/logout"])
        self.assertEqual([s.id for s in catalog.select(scenarios, ["auth"])], ["auth/login", "auth/logout"])
        self.assertEqual([s.id for s in catalog.select(scenarios, ["logout", "lobbies/meet"])], ["lobbies/meet", "auth/logout"])

    def test_manual_entries_need_a_reason(self):
        with tempfile.TemporaryDirectory() as root:
            path = pathlib.Path(root) / "manual.json"
            path.write_text(json.dumps({"manual": [{"feature": "voice", "title": "Hear each other", "reason": ""}]}), encoding="utf-8")
            entries, problems = catalog.load_manual(path)
        self.assertEqual(entries, [])
        self.assertIn("no reason", problems[0])


WALK = """extends "../../walk.gd"

const TITLE: String = "Host a lobby: the lobby is created"
const MISSION: String = "host_lobby"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = []


func player() -> void:
	pass
"""
MISSIONS = """const CHAPTERS := [
	{
		id = "connect", title = "Get connected", color = Color("#2f6fdf"),
		missions = [
			{id = "boot", title = "Boot the SDK", interfaces = ["Platform"], minutes = 2, login = false},
		],
	},
	{
		id = "play", title = "Play together", color = Color("#12a37f"),
		missions = [
			{id = "host_lobby", title = "Host a lobby", interfaces = ["Lobby"], minutes = 4},
			{id = "voice", title = "Talk over voice", interfaces = ["RTC"], minutes = 5, players = 2, needs = "portal"},
		],
	},
]
"""


def parse_walk(source=WALK, relative="play/host_lobby.gd"):
    with tempfile.TemporaryDirectory() as root:
        return catalog.parse_scenario(write_scenario(root, relative, source), pathlib.Path(root), "walk")


def canned_missions():
    with tempfile.TemporaryDirectory() as root:
        path = pathlib.Path(root) / "catalog.gd"
        path.write_text(MISSIONS, encoding="utf-8")
        return catalog.load_missions(path)


class WalkCatalogTest(unittest.TestCase):
    def test_every_mission_of_the_sample_has_a_walk_or_a_manual_entry(self):
        missions = catalog.load_missions()
        self.assertGreaterEqual(len(missions), 28)
        self.assertEqual(len({mission.id for mission in missions}), len(missions))
        for mission in missions:
            self.assertTrue((ROOT / "sample" / "missions" / mission.chapter / f"{mission.id}.gd").is_file(), mission.id)
        manual, _ = catalog.load_manual()
        self.assertEqual(catalog.walk_problems(catalog.load_scenarios(), manual, missions), [])

    def test_missions_are_read_from_the_sample_catalog(self):
        missions = canned_missions()
        self.assertEqual([(m.id, m.chapter, m.chapter_title, m.needs, m.players) for m in missions],
                         [("boot", "connect", "Get connected", "", 1), ("host_lobby", "play", "Play together", "", 1), ("voice", "play", "Play together", "portal", 2)])

    def test_a_walk_names_its_mission(self):
        walk = parse_walk()
        self.assertEqual((walk.id, walk.kind, walk.feature, walk.mission, walk.problems), ("walks/play/host_lobby", "walk", "play", "host_lobby", []))
        self.assertIn("const MISSION is missing", " ".join(parse_walk(WALK.replace("const MISSION: String = \"host_lobby\"\n", "")).problems))
        self.assertIn("MISSION is only for walks", " ".join(parse(WALK, "lobbies/host.gd").problems))

    def test_a_mission_without_a_walk_is_a_problem(self):
        missions = canned_missions()
        problems = catalog.walk_problems([parse_walk()], [], missions)
        self.assertEqual(len(problems), 2)
        self.assertIn("the mission `boot` has no walk: add tests/e2e/walks/connect/boot.gd", problems[0])
        self.assertIn("the mission `voice` has no walk", problems[1])
        manual = [catalog.Manual("connect", "Boot by hand", "a reason", [], "boot"), catalog.Manual("play", "Voice by hand", "a reason", [], "voice")]
        self.assertEqual(catalog.walk_problems([parse_walk()], manual, missions), [])
        self.assertEqual([entry.kind for entry in manual + [catalog.Manual("auth", "Portal login", "a person")]], ["walk", "walk", "api"])

    def test_walk_problems_are_reported(self):
        missions = canned_missions()
        both = [catalog.Manual("connect", "Boot", "r", [], "boot"), catalog.Manual("play", "Voice", "r", [], "voice")]
        unknown = catalog.walk_problems([parse_walk(), parse_walk(WALK.replace("host_lobby", "no_such"), "play/other.gd")], both, missions)
        self.assertIn("walks/play/other: MISSION names `no_such`, which is not in sample/missions/catalog.gd", unknown)
        misplaced = catalog.walk_problems([parse_walk(relative="connect/host_lobby.gd")], both, missions)
        self.assertIn("its walk lives in tests/e2e/walks/play/", " ".join(misplaced))
        three = WALK.replace("{\"player\": \"device\"}", "{\"player\": \"device\", \"b\": \"device\", \"c\": \"device\"}")
        self.assertIn("a walk has one or two players", " ".join(catalog.walk_problems([parse_walk(three)], both, missions)))
        stale = catalog.walk_problems([parse_walk()], both + [catalog.Manual("play", "Gone", "r", [], "gone")], missions)
        self.assertIn("manual.json: `Gone` names the mission `gone`", " ".join(stale))
        elsewhere = catalog.walk_problems([parse_walk()], [catalog.Manual("play", "Boot", "r", [], "boot"), both[1]], missions)
        self.assertEqual(elsewhere, ["manual.json: `Boot` names the mission `boot`, so its feature is the chapter `connect`"])

    def test_scenarios_can_be_chosen_by_kind(self):
        scenarios = [parse(SCENARIO), parse_walk()]
        self.assertEqual([s.id for s in catalog.select(scenarios, [], "walk")], ["walks/play/host_lobby"])
        self.assertEqual([s.id for s in catalog.select(scenarios, [], "api")], ["lobbies/meet"])
        self.assertEqual([s.id for s in catalog.select(scenarios, ["walks"])], ["walks/play/host_lobby"])
        self.assertEqual([s.id for s in catalog.select(scenarios, ["host_lobby"], "api")], [])

    def test_repo_walks_extend_the_walk_base(self):
        walks = [scenario for scenario in catalog.load_scenarios() if scenario.kind == "walk"]
        self.assertGreaterEqual(len(walks), 28)
        for walk in walks:
            self.assertTrue(walk.path.read_text(encoding="utf-8").startswith("extends \"../../walk.gd\"\n"), walk.id)
            self.assertTrue(runner.UI_DRIVER.is_file())


class MaskingTest(unittest.TestCase):
    def masker(self):
        env = {"PRODUCT_ID": "prod-Secret-1", "CLIENT_SECRET": "s3cr3t/Value+x", "PRODUCT_VERSION": "1.0", "SHORT": "ab"}
        return masking.Masker(env=env, names=["Cool Player"], home="/home/someone", user="someone", host="devbox")

    def test_ids_env_values_and_names_are_masked(self):
        masker = self.masker()
        text = masker.mask(f"user {HEX_ID} of PROD-secret-1 is cool player, secret s3cr3t/Value+x, lobby {HEX_ID.upper()}")
        for secret in (HEX_ID, HEX_ID.upper(), "secret-1", "cool player", "s3cr3t"):
            self.assertNotIn(secret, text)
        self.assertIn("<id>", text)
        self.assertIn("<product_id>", text)
        self.assertIn("<display name>", text)
        self.assertEqual(masker.leaks(text), [])

    def test_other_private_text_is_masked(self):
        masker = self.masker()
        token = "eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiJ4In0.c2lnbmF0dXJl"
        text = masker.mask(f"/home/someone/project on devbox as someone from 203.0.113.7:9000, 127.0.0.1, a@b.example, {token}, {'ab' * 40}")
        for secret in ("someone", "devbox", "203.0.113.7", "a@b.example", token, "abab"):
            self.assertNotIn(secret, text)
        self.assertIn("~/project", text)
        self.assertIn("127.0.0.1", text)

    def test_plain_text_and_short_values_stay(self):
        masker = self.masker()
        text = "Given owner, a new Device ID player is signed in (version 1.0, tag e2e-1a2b3c-04, EOS SDK 1.19.0.3-123)"
        self.assertEqual(masker.mask(text), text)

    def test_names_added_later_and_nested_values(self):
        masker = self.masker()
        masker.add("Late Name")
        value = masker.mask_value({"steps": [{"detail": f"late name joined {HEX_ID}"}], "count": 2, "ok": True})
        self.assertEqual(value, {"steps": [{"detail": "<display name> joined <id>"}], "count": 2, "ok": True})

    def test_leaks_are_found(self):
        self.assertEqual(self.masker().leaks(f"Cool Player {HEX_ID}"), ["<display name>", "<id>"])

    def test_env_file_is_read(self):
        with tempfile.TemporaryDirectory() as root:
            path = pathlib.Path(root) / ".env"
            path.write_text('# note\nPRODUCT_ID="abc123"\nEMPTY=\n\nCLIENT_ID=xyz789\n', encoding="utf-8")
            self.assertEqual(masking.read_env(path), {"PRODUCT_ID": "abc123", "CLIENT_ID": "xyz789"})
        self.assertEqual(masking.read_env("/nonexistent/.env"), {})


class RunnerTest(unittest.TestCase):
    def test_skips_name_what_is_missing(self):
        scenario = parse(SCENARIO.replace('"owner": "device"', '"owner": "epic"'))
        self.assertIsNone(runner.skip_reason(scenario, 2, True))
        self.assertEqual(runner.skip_reason(scenario, 1, True), ("needs_epic_accounts", "needs 2, the run has 1"))
        self.assertEqual(runner.skip_reason(scenario, 2, False)[0], "dev_auth_down")
        other = "windows" if runner.PLATFORM != "windows" else "linux"
        only_elsewhere = parse(SCENARIO + f'\nconst PLATFORMS := ["{other}"]\n')
        self.assertEqual(only_elsewhere.problems, [])
        self.assertEqual(runner.skip_reason(only_elsewhere, 2, True)[0], "needs_platform")

    def test_an_account_is_leased_to_one_scenario_at_a_time(self):
        pool = runner.AccountPool(["user1", "user2", "user1"])
        self.assertEqual(pool.names, ["user1", "user2"])
        self.assertIsNone(pool.acquire(3))
        self.assertEqual(pool.acquire(0), [])
        in_use, most, errors = set(), [0], []
        guard = threading.Lock()

        def work(count):
            for _ in range(40):
                leased = pool.acquire(count)
                with guard:
                    if in_use & set(leased):
                        errors.append(leased)
                    in_use.update(leased)
                    most[0] = max(most[0], len(in_use))
                with guard:
                    in_use.difference_update(leased)
                pool.release(leased)

        threads = [threading.Thread(target=work, args=(count,)) for count in (1, 1, 2, 2, 1)]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join(timeout=20)
        self.assertEqual(errors, [])
        self.assertLessEqual(most[0], 2)
        self.assertEqual(sorted(pool.acquire(2)), ["user1", "user2"])

    def test_a_scenario_that_waits_for_an_account_does_not_hold_a_worker(self):
        pool = runner.AccountPool(["user1", "user2"])
        pending = ["two", "one", "none", "other"]
        needs = {"two": 2, "one": 1, "none": 0, "other": 0}
        self.assertEqual(pool.acquire_next(pending, needs.get), ("two", ["user1", "user2"]))
        self.assertEqual(pool.acquire_next(pending, needs.get), ("none", []))
        self.assertEqual(pending, ["one", "other"])
        waited = []
        thread = threading.Thread(target=lambda: waited.append(pool.acquire_next(["one"], needs.get)))
        thread.start()
        thread.join(timeout=0.3)
        self.assertTrue(thread.is_alive())
        pool.release(["user1", "user2"])
        thread.join(timeout=5)
        self.assertEqual(waited, [("one", ["user1"])])
        self.assertEqual(pool.acquire_next([], needs.get), (None, []))

    def test_accounts_of_another_running_run_are_left_out(self):
        with tempfile.TemporaryDirectory() as root:
            first = runner.AccountPool(["user1"], root)
            self.assertEqual(first.claim(), [])
            second = runner.AccountPool(["user1", "user2"], root)
            self.assertEqual(second.claim(), ["user1"])
            self.assertEqual(second.names, ["user2"])
            first.unclaim()
            second.unclaim()
            (pathlib.Path(root) / "user1.lock").write_text("999999999", encoding="utf-8")
            third = runner.AccountPool(["user1"], root)
            self.assertEqual(third.claim(), [])
            third.unclaim()
            self.assertEqual(list(pathlib.Path(root).iterdir()), [])

    def test_device_players_are_reused_one_scenario_at_a_time(self):
        with tempfile.TemporaryDirectory() as root:
            pool = runner.DevicePool(pathlib.Path(root) / "players")
            first = pool.acquire(2)
            second = pool.acquire(1)
            self.assertEqual([home.name for home in first + second], ["01", "02", "03"])
            self.assertTrue(all(home.is_dir() for home in first + second))
            self.assertEqual(pool.acquire(0), [])
            other_run = runner.DevicePool(pathlib.Path(root) / "players")
            self.assertEqual([home.name for home in other_run.acquire(1)], ["04"])
            pool.release(first)
            self.assertEqual([home.name for home in pool.acquire(1)], ["01"])
            self.assertEqual((pool.created, other_run.created), (3, 1))
            later = runner.DevicePool(pathlib.Path(root) / "players")
            self.assertEqual([home.name for home in later.acquire(1)], ["02"])
            self.assertEqual(later.created, 0)

    def test_players_get_private_directories(self):
        with tempfile.TemporaryDirectory() as root:
            env = runner.player_environment(pathlib.Path(root))
            for key in ("HOME", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "APPDATA"):
                self.assertTrue(env[key].startswith(root), key)
                self.assertTrue(pathlib.Path(env[key]).is_dir(), key)


class WalkRunnerTest(unittest.TestCase):
    def test_a_display_needs_xvfb_only_on_linux(self):
        self.assertEqual(runner.Display.problem(False), "")
        self.assertEqual(runner.Display(False).open(), ({}, None))
        runner.Display.close(None)

    def test_walks_get_more_time_under_software_rendering(self):
        current = runner.Run("godot", "e2e-abc123", 1, runner.AccountPool([]), None, {}, ".", lambda message: None, runner.Display(False))
        self.assertEqual(current.time_limit(parse_walk()), 120)
        current.display = runner.Display(True)
        expected = 120 * (runner.SOFTWARE_RENDERING_FACTOR if runner.PLATFORM == "linux" else 1)
        self.assertEqual(current.time_limit(parse_walk()), expected)
        self.assertEqual(current.time_limit(parse(SCENARIO)), 90)


class WalkReportTest(unittest.TestCase):
    def setUp(self):
        self.masker = masking.Masker(env={"PRODUCT_ID": "prod-Secret-1"}, names=["Cool Player"], home="/home/someone", user="someone", host="devbox")
        self.api = parse(SCENARIO)
        self.walk = parse_walk()

    def build(self):
        shown = player("player", steps=[step("failed", player="player")], shot=b"\x89PNG-bytes")
        shown["result"]["screenshot"] = "screenshot.png"
        hidden = player("player", steps=[step("failed", player="player")])
        hidden["result"]["screenshot_withheld"] = "the page shows an id"
        results = [report.evaluate(self.walk, [shown], 3.0), report.evaluate(self.api, [player("owner"), player("member", "epic", steps=[step(player="member")])], 2.0),
                   report.evaluate(parse_walk(WALK.replace("Host a lobby: the lobby is created", "Boot"), "connect/boot.gd"), [hidden], 1.0),
                   report.manual_result(catalog.Manual("play", "Voice by ear", "needs someone listening", [], "voice"))]
        run = {"id": "e2e-abc123", "started": "2026-01-01 10:00:00", "duration_s": 6.0, "godot_version": "4.7", "platform": "linux", "jobs": 4,
               "epic_accounts": 1, "dev_auth": "up", "filters": [], "kind": "", "walks": "in windows"}
        coverage = catalog.coverage([self.api, self.walk], [], ["HLobbies.create_lobby_async"])
        return report.build(run, results, coverage, self.masker, 0, {"connect": "Get connected", "play": "Play together"})

    def test_walks_are_their_own_group_in_the_sample_order(self):
        built = self.build()
        self.assertEqual([(feature["kind"], feature["name"], feature["title"]) for feature in built["features"]],
                         [("api", "lobbies", "Lobbies"), ("walk", "connect", "Get connected"), ("walk", "play", "Play together")])
        self.assertEqual([(kind["kind"], kind["totals"]["passed"], kind["totals"]["failed"], kind["totals"]["manual"]) for kind in built["kinds"]], [("api", 1, 0, 0), ("walk", 0, 2, 1)])
        text = "\n".join(report.summary_lines(built, {"html": "r.html", "json": "r.json"}))
        self.assertIn("api: 1 passed, 0 failed", text)
        self.assertIn("walk: 0 passed, 2 failed, 0 timed out, 0 skipped, 1 manual", text)
        self.assertIn("\"walks/play: Voice by ear\",manual", text)
        self.assertIn("walks/play/host_lobby: player: walks__play__host_lobby.player.png", text)

    def test_a_failed_walk_attaches_its_screenshot_or_says_why_not(self):
        built = self.build()
        shots = {"walks__play__host_lobby.player.png": b"\x89PNG-bytes"}
        walk = built["features"][2]["scenarios"][0]
        self.assertEqual(walk["screenshots"], [{"player": "player", "file": "walks__play__host_lobby.player.png", "withheld": ""}])
        page = report.render_html(built, shots)
        self.assertIn("src=\"data:image/png;base64,iVBORy1ieXRlcw==\"", page)
        self.assertEqual(page.count("src="), 1)
        self.assertIn("No screenshot of player: the page shows an id.", page)
        self.assertIn("<h2 class=\"kind\" id=\"walk\">Sample mission walks", page)
        self.assertIn("<h2 class=\"kind\" id=\"api\">API behaviours", page)
        for external in ("http://", "https://", "<script", "<link", "url(", "@import"):
            self.assertNotIn(external, page)
        with tempfile.TemporaryDirectory() as root:
            report.write(built, pathlib.Path(root), shots)
            self.assertEqual((pathlib.Path(root) / "screenshots" / "walks__play__host_lobby.player.png").read_bytes(), b"\x89PNG-bytes")


class ReportTest(unittest.TestCase):
    def setUp(self):
        self.scenario = parse(SCENARIO)
        self.masker = masking.Masker(env={"PRODUCT_ID": "prod-Secret-1"}, names=["Cool Player"], home="/home/someone", user="someone", host="devbox")

    def evaluate(self, players):
        return report.evaluate(self.scenario, players, 4.26)

    def test_passed(self):
        result = self.evaluate([player("owner", steps=[step(started_ms=20), step(started_ms=5, keyword="given")]), player("member", "epic", steps=[step(player="member", started_ms=10)])])
        self.assertEqual((result["status"], result["reason"], result["duration_s"]), ("passed", "", 4.3))
        self.assertEqual([s["started_ms"] for s in result["steps"]], [5, 10, 20])
        self.assertEqual(result["logs"], [])
        self.assertEqual(result["leaves"], ["a player report"])
        fresh = self.evaluate([player("owner", "fresh")])
        self.assertEqual(fresh["leaves"], ["a player report", report.DEVICE_PLAYER_LEFTOVER])
        throttled = self.evaluate([player("owner", "fresh", steps=[step("timeout", keyword="given")], signed_in=False)])
        self.assertEqual((throttled["status"], throttled["leaves"]), ("timed_out", []))

    def test_a_wrong_result_fails(self):
        failed = step("failed", text="the lobby has three slots", expected="3", actual="2")
        result = self.evaluate([player(steps=[step(), failed], log="E2E then the lobby has three slots\nE2E failed: \n")])
        self.assertEqual(result["status"], "failed")
        self.assertEqual(result["reason"], "owner: then the lobby has three slots (expected 3, got 2)")
        self.assertEqual(result["logs"][0]["player"], "owner")

    def test_a_backend_wait_that_runs_out_is_timed_out_not_failed(self):
        waited = step("timeout", text="the search finds the lobby", detail="not true after 40 s")
        result = self.evaluate([player(steps=[waited]), player("member", "epic", steps=[step("stopped", player="member")])])
        self.assertEqual(result["status"], "timed_out")
        self.assertIn("not true after 40 s", result["reason"])
        self.assertEqual(report.exit_code({"failed": 0, "timed_out": 1}), 3)
        self.assertEqual(report.exit_code({"failed": 1, "timed_out": 1}), 1)
        self.assertEqual(report.exit_code({"failed": 0, "timed_out": 0}), 0)

    def test_a_failure_wins_over_a_timeout_and_a_skip(self):
        result = self.evaluate([player(steps=[step("timeout")], skip={"category": "needs_portal_setup", "reason": "no stat"}), player("member", "epic", steps=[step("failed", player="member")])])
        self.assertEqual(result["status"], "failed")

    def test_a_scenario_can_skip_itself(self):
        result = self.evaluate([player(kind="fresh", skip={"category": "needs_portal_setup", "reason": "KWS is off"})])
        self.assertEqual((result["status"], result["skip_category"]), ("skipped", "needs_portal_setup"))
        self.assertEqual(result["reason"], "needs portal setup: KWS is off")
        self.assertEqual(result["leaves"], [report.DEVICE_PLAYER_LEFTOVER])

    def test_an_engine_error_fails_unless_expected(self):
        log = "ERROR: Something broke\n   at: thing (file.cpp:3)\nSCRIPT ERROR: this was expected to fail\n   at: x (y.gd:1)\n"
        result = self.evaluate([player(log=log)])
        self.assertEqual(result["status"], "failed")
        self.assertEqual(result["errors"], ["owner: ERROR: Something broke at: thing (file.cpp:3)"])
        self.assertEqual(self.evaluate([player(log="SCRIPT ERROR: this was expected to fail\n")])["status"], "passed")
        self.assertTrue(report.has_script_error("SCRIPT ERROR: Invalid access\n"))
        self.assertFalse(report.has_script_error("ERROR: only an engine error\n"))
        self.assertFalse(report.has_script_error("12:00 UTC [ERROR] [HAuth] login failed\n"))

    def test_a_player_without_a_result_fails(self):
        result = self.evaluate([player(result=False, exit_code=-11, log="line\n" * 100)])
        self.assertEqual(result["status"], "failed")
        self.assertIn("ended without a result (exit code -11)", result["reason"])
        self.assertLessEqual(len(result["logs"][0]["lines"]), report.LOG_TAIL_LINES)
        killed = self.evaluate([player(result=False, killed=True)])
        self.assertIn("ended by the runner", killed["reason"])

    def test_only_stopped_steps_is_a_failure(self):
        self.assertEqual(self.evaluate([player(steps=[step("stopped")])])["status"], "failed")

    def test_a_known_issue_that_still_shows_is_listed(self):
        known = step(text="the call fails with InvalidState (known issue #707: this is what should happen, and does not yet)")
        known["issue"] = 707
        result = self.evaluate([player(steps=[step(), known])])
        self.assertEqual(result["status"], "passed")
        run = {"id": "e2e-1a2b3c", "started": "", "duration_s": 1.0, "godot_version": "4.7", "platform": "linux", "jobs": 1, "epic_accounts": 0, "dev_auth": "up", "filters": []}
        built = report.build(run, [result], catalog.coverage([self.scenario], [], []), self.masker)
        self.assertEqual(built["known_issues"], ["lobbies/meet: owner: " + known["text"]])
        self.assertIn("known_issues[1]:", "\n".join(report.summary_lines(built, {"html": "a", "json": "b"})))
        self.assertIn("Known issues that still show", report.render_html(built))
        fixed = dict(known, status="failed")
        self.assertEqual(report.build(run, [self.evaluate([player(steps=[fixed])])], catalog.coverage([self.scenario], [], []), self.masker)["known_issues"], [])

    def canned(self):
        failed = step("failed", text=f"the lobby {HEX_ID} has three slots", expected="3", actual="2", detail="Cool Player saw prod-secret-1")
        results = [
            self.evaluate([player(steps=[step(keyword="given", text="a <lobby> & more"), failed], log=f"ERROR: bad id {HEX_ID}\nlast line by Cool Player\n")]),
            self.evaluate([player(kind="fresh", skip={"category": "needs_portal_setup", "reason": "KWS is off"})]),
            report.skipped(parse(SCENARIO, "auth/login.gd"), "needs_epic_accounts", "needs 2, the run has 1"),
            report.manual_result(catalog.Manual("voice", "Two players hear each other", "needs a microphone")),
        ]
        results[0]["cleanups"].append({"text": "destroys the lobby", "player": "owner", "ok": False, "detail": "not finished after 20 s", "duration_ms": 20000})
        run = {"id": "e2e-1a2b3c", "started": "2026-01-02 03:04:05", "duration_s": 12.5, "godot_version": "4.7", "platform": "linux", "jobs": 4,
               "epic_accounts": 1, "dev_auth": "up", "filters": []}
        coverage = catalog.coverage([self.scenario], [], ["HLobbies.create_lobby_async", "HLobbies.join_async"])
        return report.build(run, results, coverage, self.masker, 2)

    def test_report_has_totals_features_leftovers_and_no_private_text(self):
        built = self.canned()
        self.assertEqual(built["totals"], {"passed": 0, "failed": 1, "timed_out": 0, "skipped": 2, "manual": 1})
        self.assertEqual([feature["name"] for feature in built["features"]], ["auth", "lobbies", "voice"])
        self.assertEqual(built["leaves_at_epic"], [{"text": "a player report", "count": 1}, {"text": report.POOLED_PLAYER_LEFTOVER, "count": 2}, {"text": report.DEVICE_PLAYER_LEFTOVER, "count": 1}])
        self.assertEqual(built["cleanup_failures"], ["lobbies/meet: owner: destroys the lobby not finished after 20 s"])
        self.assertEqual(built["coverage"]["uncovered"], ["HLobbies.join_async"])
        text = json.dumps(built)
        self.assertEqual(self.masker.leaks(text), [])
        self.assertNotIn("private", built["features"][1]["scenarios"][0])

    def test_html_is_self_contained_escaped_and_masked(self):
        page = report.render_html(self.canned())
        self.assertEqual(self.masker.leaks(page), [])
        for external in ("http://", "https://", "<script", "<link", "src=", "url(", "@import"):
            self.assertNotIn(external, page)
        self.assertIn("a &lt;lobby&gt; &amp; more", page)
        self.assertIn("expected 3, got 2", page)
        self.assertIn("&lt;display name&gt; saw &lt;product_id&gt;", page)
        self.assertIn("needs portal setup: KWS is off", page)
        self.assertIn("needs Epic accounts: needs 2, the run has 1", page)
        self.assertIn("needs a microphone", page)
        self.assertIn("1 public H* methods no scenario covers", page)
        self.assertIn("What this run leaves at Epic", page)
        self.assertIn("<details class=\"failed\" open>", page)

    def test_files_and_summary(self):
        built = self.canned()
        with tempfile.TemporaryDirectory() as root:
            paths = report.write(built, pathlib.Path(root) / "out")
            self.assertEqual(json.loads(paths["json"].read_text(encoding="utf-8")), built)
            self.assertTrue(paths["html"].read_text(encoding="utf-8").startswith("<!doctype html>"))
        lines = report.summary_lines(built, {"html": "out/report.html", "json": "out/report.json"})
        text = "\n".join(lines)
        self.assertIn("result: 0 passed, 1 failed, 0 timed out, 2 skipped, 1 manual in 12.5 s", text)
        self.assertIn("coverage: 1 of 2 public H* methods", text)
        self.assertIn("lobbies/meet,failed,4.3,", text)
        self.assertIn("cleanup_failed[1]:", text)
        self.assertIn("report: out/report.html", text)
        self.assertEqual(self.masker.leaks(text), [])


class CommandLineTest(unittest.TestCase):
    def run_tool(self, *args):
        return subprocess.run([sys.executable, str(ROOT / "scripts" / "e2e"), *args], capture_output=True, text=True, timeout=60, cwd=ROOT)

    def test_list_needs_no_godot_or_credentials(self):
        done = self.run_tool("list")
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        self.assertIn("lobbies/kick_member,2 Device ID players", done.stdout)
        self.assertIn("auth/device_id_login,1 new Device ID player", done.stdout)
        self.assertIn("auth/dev_auth_login,1 Epic account", done.stdout)
        self.assertIn("manual[", done.stdout)

    def test_help_and_usage_errors(self):
        self.assertEqual(self.run_tool("--help").returncode, 0)
        unknown = self.run_tool("run", "--nope")
        self.assertEqual(unknown.returncode, 2)
        self.assertIn("unknown flag --nope", unknown.stdout)
        self.assertEqual(self.run_tool("--jobs", "0").returncode, 2)
        self.assertEqual(self.run_tool("no_such_scenario_name").returncode, 2)
        self.assertEqual(self.run_tool("--kind", "nope").returncode, 2)

    def test_list_can_show_one_kind(self):
        walks = self.run_tool("list", "--kind", "walks")
        self.assertEqual(walks.returncode, 0, walks.stdout + walks.stderr)
        self.assertIn("walks/play/host_lobby,1 Device ID player", walks.stdout)
        self.assertIn("walks/play/invite_join,2 Device ID players", walks.stdout)
        self.assertNotIn("lobbies/kick_member", walks.stdout)
        self.assertIn("missions of the sample have a walk", walks.stdout)
        api = self.run_tool("list", "--kind", "api")
        self.assertIn("lobbies/kick_member", api.stdout)
        self.assertNotIn("walks/", api.stdout)


if __name__ == "__main__":
    unittest.main()
