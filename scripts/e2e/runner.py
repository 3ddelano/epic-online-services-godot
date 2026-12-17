import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

import report as reporting

REPO = Path(__file__).resolve().parents[2]
SAMPLE = REPO / "sample"
PLAYER_SCRIPT = REPO / "tests" / "e2e" / "player.gd"
UI_DRIVER = REPO / ".agents" / "skills" / "verify-eosg" / "harness" / "ui_driver.gd"
WALK_WINDOW = "1280x800"
XVFB_SCREEN = WALK_WINDOW + "x24"
SOFTWARE_RENDERING_FACTOR = 3
ADDON_BIN = SAMPLE / "addons" / "epic-online-services-godot" / "bin"
DEV_AUTH_HOST, DEV_AUTH_PORT = "localhost", 4545
STOP_GRACE_S = 60
CANCEL_GRACE_S = 30
POLL_S = 0.25
PLATFORM = {"linux": "linux", "darwin": "macos", "win32": "windows"}.get(sys.platform, sys.platform)


def find_godot(option=None):
    candidates = [option, os.environ.get("EOSG_GODOT"), "/Applications/godot47.app/Contents/MacOS/Godot", "/Applications/Godot.app/Contents/MacOS/Godot",
                  shutil.which("godot4.7"), str(Path.home() / ".local" / "bin" / "godot4.7"), shutil.which("godot4"), shutil.which("godot")]
    for candidate in candidates:
        if candidate and (Path(candidate).is_file() or shutil.which(candidate)):
            return candidate
    return None


def godot_version(godot):
    try:
        output = subprocess.run([godot, "--version"], capture_output=True, text=True, timeout=30).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""
    return output.splitlines()[-1] if output else ""


def dev_auth_up():
    try:
        with socket.create_connection((DEV_AUTH_HOST, DEV_AUTH_PORT), timeout=1.0):
            return True
    except OSError:
        return False


def plugin_built():
    directory = ADDON_BIN / PLATFORM
    return directory.is_dir() and any("template_debug" in path.name for path in directory.iterdir())


def import_sample(godot):
    for _ in range(2):
        try:
            subprocess.run([godot, "--headless", "--path", str(SAMPLE), "--import"], capture_output=True, timeout=600)
        except (OSError, subprocess.TimeoutExpired):
            return False
        if (SAMPLE / ".godot" / "global_script_class_cache.cfg").exists():
            return True
    return False


class Display:
    def __init__(self, wanted):
        self.wanted = wanted

    @staticmethod
    def problem(wanted):
        if wanted and PLATFORM == "linux" and not os.environ.get("EOSG_DISPLAY") and not shutil.which("Xvfb"):
            return "--display needs Xvfb on Linux, or EOSG_DISPLAY=:N for a display that is already there"
        return ""

    def open(self):
        if not self.wanted or PLATFORM != "linux":
            return {}, None
        existing = os.environ.get("EOSG_DISPLAY")
        if existing:
            return {"DISPLAY": existing, "WAYLAND_DISPLAY": ""}, None
        read_end, write_end = os.pipe()
        process = subprocess.Popen(["Xvfb", "-displayfd", str(write_end), "-screen", "0", XVFB_SCREEN, "-nolisten", "tcp"], pass_fds=(write_end,),
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL, start_new_session=True)
        os.close(write_end)
        with os.fdopen(read_end) as file:
            number = file.readline().strip()
        if not number.isdigit():
            stop_process(process)
            raise OSError("Xvfb did not report a display number")
        return {"DISPLAY": f":{number}", "WAYLAND_DISPLAY": ""}, process

    @staticmethod
    def close(process):
        if process is not None:
            stop_process(process)


def process_alive(pid):
    if pid <= 0:
        return False
    if sys.platform == "win32":
        return True
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except (PermissionError, OSError):
        return True
    return True


def take_lock(path):
    path.parent.mkdir(parents=True, exist_ok=True)
    for _ in range(2):
        try:
            handle = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
        except FileExistsError:
            try:
                owner = int(path.read_text(encoding="utf-8").strip() or "0")
            except (OSError, ValueError):
                owner = 0
            if process_alive(owner):
                return False
            try:
                path.unlink()
            except OSError:
                return False
            continue
        with os.fdopen(handle, "w", encoding="utf-8") as file:
            file.write(str(os.getpid()))
        return True
    return False


def drop_lock(path):
    try:
        path.unlink()
    except OSError:
        pass


class AccountPool:
    def __init__(self, names, lock_dir=None):
        self.names = list(dict.fromkeys(names))
        self._free = list(self.names)
        self._condition = threading.Condition()
        self._lock_dir = Path(lock_dir) if lock_dir else None
        self._held = set()

    def claim(self):
        busy = []
        if self._lock_dir is None:
            return busy
        for name in list(self.names):
            path = self._lock_dir / f"{name}.lock"
            if take_lock(path):
                self._held.add(path)
            else:
                busy.append(name)
                self.names.remove(name)
                self._free.remove(name)
        return busy

    def unclaim(self):
        for path in self._held:
            drop_lock(path)
        self._held.clear()

    def acquire(self, count):
        if count > len(self.names):
            return None
        with self._condition:
            while len(self._free) < count:
                self._condition.wait()
            leased, self._free = self._free[:count], self._free[count:]
            return leased

    def acquire_next(self, pending, needed):
        with self._condition:
            while pending:
                for item in pending:
                    count = needed(item)
                    if count <= len(self._free):
                        pending.remove(item)
                        leased, self._free = self._free[:count], self._free[count:]
                        return item, leased
                self._condition.wait()
        return None, []

    def release(self, leased):
        with self._condition:
            self._free += leased
            self._condition.notify_all()

    def wake(self):
        with self._condition:
            self._condition.notify_all()


class DevicePool:
    def __init__(self, root):
        self.root = Path(root)
        self.created = 0
        self._lock = threading.Lock()
        self._in_use = set()

    def acquire(self, count):
        homes, number = [], 0
        with self._lock:
            while len(homes) < count:
                number += 1
                name = f"{number:02d}"
                if name in self._in_use or not take_lock(self.root / f"{name}.lock"):
                    continue
                home = self.root / name
                if not home.exists():
                    home.mkdir(parents=True)
                    self.created += 1
                self._in_use.add(name)
                homes.append(home)
        return homes

    def release(self, homes):
        with self._lock:
            for home in homes:
                self._in_use.discard(home.name)
                drop_lock(self.root / f"{home.name}.lock")


def skip_reason(scenario, account_count, auth_up):
    if scenario.platforms and PLATFORM not in scenario.platforms:
        return "needs_platform", f"runs only on {'/'.join(scenario.platforms)}, this is {PLATFORM}"
    needed = scenario.epic_accounts
    if needed and not auth_up:
        return "dev_auth_down", f"nothing listens on {DEV_AUTH_HOST}:{DEV_AUTH_PORT}"
    if needed > account_count:
        return "needs_epic_accounts", f"needs {needed}, the run has {account_count}"
    return None


def player_environment(home):
    env = dict(os.environ)
    env.update({
        "HOME": str(home),
        "XDG_DATA_HOME": str(home / ".local" / "share"),
        "XDG_CONFIG_HOME": str(home / ".config"),
        "XDG_CACHE_HOME": str(home / ".cache"),
        "XDG_STATE_HOME": str(home / ".local" / "state"),
        "APPDATA": str(home / "AppData" / "Roaming"),
        "LOCALAPPDATA": str(home / "AppData" / "Local"),
        "USERPROFILE": str(home),
    })
    for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_STATE_HOME", "APPDATA", "LOCALAPPDATA"):
        Path(env[key]).mkdir(parents=True, exist_ok=True)
    return env


class Run:
    def __init__(self, godot, run_id, jobs, accounts, devices, settings, work_dir, progress, display=None):
        self.godot = godot
        self.run_id = run_id
        self.jobs = jobs
        self.pool = accounts
        self.devices = devices
        self.settings = settings
        self.work_dir = Path(work_dir)
        self.progress = progress
        self.auth_up = dev_auth_up()
        self.logs = {}
        self.shots = {}
        self.display = display or Display(False)
        self.cancelled = False

    def run_all(self, scenarios):
        results = {}
        ordered = sorted(scenarios, key=lambda scenario: -scenario.epic_accounts)
        pending = list(enumerate(ordered))
        threads = [threading.Thread(target=self._work, args=(pending, results), daemon=True) for _ in range(max(1, self.jobs))]
        for thread in threads:
            thread.start()
        try:
            self._join(threads)
        except KeyboardInterrupt:
            self.cancel()
            self.progress("interrupted: the players clean up and stop")
            self._join(threads)
            raise
        return [results[scenario.id] for scenario in scenarios]

    @staticmethod
    def _join(threads):
        while any(thread.is_alive() for thread in threads):
            for thread in threads:
                thread.join(timeout=POLL_S)

    def _accounts_needed(self, item):
        scenario = item[1]
        return 0 if self.cancelled or skip_reason(scenario, len(self.pool.names), self.auth_up) else scenario.epic_accounts

    def _work(self, pending, results):
        while True:
            item, leased = self.pool.acquire_next(pending, self._accounts_needed)
            if item is None:
                return
            index, scenario = item
            try:
                results[scenario.id] = self._run_one(index, scenario, leased)
            except Exception as error:
                results[scenario.id] = reporting.broken(scenario, f"the runner failed: {error}")
            finally:
                self.pool.release(leased)

    def cancel(self):
        self.cancelled = True
        self.pool.wake()

    def _run_one(self, index, scenario, leased):
        reason = skip_reason(scenario, len(self.pool.names), self.auth_up)
        if reason:
            self.progress(f"{scenario.id}: skipped")
            return reporting.skipped(scenario, *reason)
        if self.cancelled:
            return reporting.skipped(scenario, "cancelled", "the run was interrupted")
        homes = self.devices.acquire(scenario.device_players)
        try:
            self.progress(f"{scenario.id}: started")
            start = time.monotonic()
            try:
                players = self._run_players(index, scenario, leased, homes)
            except OSError as error:
                self.progress(f"{scenario.id}: failed")
                return reporting.broken(scenario, f"the runner could not start the players: {error}")
            result = reporting.evaluate(scenario, players, time.monotonic() - start)
            self.logs[scenario.id] = {player["role"]: player["log"] for player in players}
            for player in players:
                if player["shot"]:
                    self.shots[reporting.shot_name(scenario.id, player["role"])] = player["shot"]
            self.progress(f"{scenario.id}: {reporting.STATUS_LABELS[result['status']]} in {result['duration_s']} s")
            return result
        finally:
            self.devices.release(homes)

    def time_limit(self, scenario):
        slow = scenario.kind == "walk" and self.display.wanted and PLATFORM == "linux"
        return scenario.timeout * (SOFTWARE_RENDERING_FACTOR if slow else 1)

    def _run_players(self, index, scenario, leased, homes):
        directory = self.work_dir / scenario.id.replace("/", "__")
        shared = directory / "shared"
        shared.mkdir(parents=True)
        tag = f"{self.run_id}-{index:02d}"
        leased, homes = list(leased), list(homes)
        players = []
        walk = scenario.kind == "walk"
        try:
            for slot, (role, kind) in enumerate(scenario.players.items(), start=1):
                (directory / role).mkdir(parents=True)
                home = homes.pop(0) if kind == "device" else directory / role / "home"
                home.mkdir(parents=True, exist_ok=True)
                player = {
                    "role": role, "kind": kind, "result": None, "exit_code": None, "killed": False, "log": "",
                    "result_path": directory / role / "result.json", "abort_path": directory / role / "abort",
                    "log_path": directory / role / "godot.log", "aborted": False, "shot": b"",
                    "shot_path": directory / role / "screenshot.png", "screen": None,
                }
                players.append(player)
                spec = {
                    "script": str(scenario.path), "role": role, "kind": kind, "credential": leased.pop(0) if kind == "epic" else "",
                    "tag": tag, "run_id": self.run_id, "settings": self.settings, "shared_dir": str(shared),
                    "result": str(player["result_path"]), "abort": str(player["abort_path"]), "deadline_s": self.time_limit(scenario),
                }
                if walk:
                    spec.update({"ui_driver": str(UI_DRIVER), "screenshot": str(player["shot_path"]), "slot": slot})
                spec_path = directory / role / "spec.json"
                spec_path.write_text(json.dumps(spec), encoding="utf-8")
                env = player_environment(home)
                env["EOSG_E2E_SPEC"] = str(spec_path)
                command = [self.godot, "--headless", "--path", str(SAMPLE), "-s", str(PLAYER_SCRIPT), "--", "--no-link", "--anonymize"]
                if walk:
                    shown = self.display.wanted
                    screen_env, player["screen"] = self.display.open()
                    env.update(screen_env)
                    window = ["--audio-driver", "Dummy", "--resolution", WALK_WINDOW, "--position", "0,0"] if shown else ["--headless"]
                    command = [self.godot, *window, "--path", str(SAMPLE), "-s", str(PLAYER_SCRIPT), "--", "--anonymize", f"--player-slot={slot}", f"--link-dir={shared / 'link'}"]
                player["log_file"] = open(player["log_path"], "wb")
                own_group = {"creationflags": subprocess.CREATE_NEW_PROCESS_GROUP} if sys.platform == "win32" else {"start_new_session": True}
                player["process"] = subprocess.Popen(command, stdout=player["log_file"], stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, env=env, cwd=str(REPO), **own_group)
            self._wait(scenario, players, shared)
        finally:
            for player in players:
                self.display.close(player["screen"])
        for player in players:
            player["log_file"].close()
            player["log"] = player["log_path"].read_text(encoding="utf-8", errors="replace")
            player["exit_code"] = player["process"].returncode
            try:
                player["result"] = json.loads(player["result_path"].read_text(encoding="utf-8"))
            except (OSError, ValueError):
                player["result"] = None
            if (player["result"] or {}).get("screenshot"):
                try:
                    player["shot"] = player["shot_path"].read_bytes()
                except OSError:
                    pass
        return [{key: player[key] for key in ("role", "kind", "result", "exit_code", "killed", "log", "shot")} for player in players]

    def _wait(self, scenario, players, shared):
        hard_limit = time.monotonic() + self.time_limit(scenario) + STOP_GRACE_S
        stop_written = False
        cancel_seen = False
        while True:
            running = [player for player in players if player["process"].poll() is None]
            if not running:
                return
            if self.cancelled and not cancel_seen:
                cancel_seen = True
                hard_limit = min(hard_limit, time.monotonic() + CANCEL_GRACE_S)
                for player in running:
                    player["abort_path"].write_text("the run was interrupted", encoding="utf-8")
                    player["aborted"] = True
            if time.monotonic() > hard_limit:
                for player in running:
                    player["killed"] = True
                    stop_process(player["process"])
                return
            for player in players:
                if player["aborted"]:
                    continue
                try:
                    log = player["log_path"].read_text(encoding="utf-8", errors="replace")
                except OSError:
                    continue
                if reporting.has_script_error(log, scenario.expected_errors):
                    player["abort_path"].write_text("a script error stopped this player's steps", encoding="utf-8")
                    player["aborted"] = True
            broken = [player for player in players if player["aborted"] or (player["process"].poll() is not None and not player["result_path"].exists())]
            if broken and not stop_written:
                (shared / "__stop.json").write_text(json.dumps({"value": broken[0]["role"]}), encoding="utf-8")
                stop_written = True
            time.sleep(POLL_S)


def stop_process(process):
    if process.poll() is not None:
        return
    process.terminate()
    try:
        process.wait(timeout=5)
    except subprocess.TimeoutExpired:
        process.kill()
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            pass


def make_work_dir():
    return Path(tempfile.mkdtemp(prefix="eosg-e2e-"))


def lease_dir():
    return Path(tempfile.gettempdir()) / "eosg-e2e-leases"


def players_dir():
    override = os.environ.get("EOSG_E2E_PLAYERS")
    return Path(override).expanduser() if override else Path.home() / ".cache" / "eosg-e2e" / "players"
