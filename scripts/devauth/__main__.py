"""Headless stand-in for the EOS Dev Auth Tool. See adr/0015-headless-dev-auth-service.md."""

from __future__ import annotations

import argparse
import base64
import contextlib
import fcntl
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ACCOUNT_HOST = "https://egp-idsoc-proxy-prod.ol.epicgames.com"
TOKEN_URL = ACCOUNT_HOST + "/account/api/oauth/token"
EXCHANGE_URL = ACCOUNT_HOST + "/account/api/oauth/exchange"
KILL_URL = ACCOUNT_HOST + "/account/api/oauth/sessions/kill/"
CLIENT_ID = "8f50327ba00d4ebeb81991ee04a42fc1"
CLIENT_SECRET = "0b0d21c7-c195-4c75-abb0-00ebc36b60f5"
LOGIN_URL = f"https://www.epicgames.com/id/login?client_id={CLIENT_ID}&response_type=code"
REDIRECT_PREFIX = "https://www.epicgames.com/eossdkauth"
INVALID_REFRESH_ERRORS = (
    "errors.com.epicgames.account.auth_token.invalid_refresh_token",
    "errors.com.epicgames.oauth.corrective_action_required",
    "errors.com.epicgames.account.account_not_active",
)

DEFAULT_PORT = 4545
REFRESH_INTERVAL_S = 60
REFRESH_ACCESS_WITHIN_S = 30 * 60
REQUEST_ACCESS_WITHIN_S = 5 * 60
HTTP_TIMEOUT_S = 20
SERVICE_NAME = "eosg-devauth"


class DevAuthError(Exception):
    pass


class NeedsLogin(DevAuthError):
    pass


class InvalidRefreshToken(NeedsLogin):
    pass


def state_dir() -> Path:
    override = os.environ.get("EOSG_DEVAUTH_STATE")
    if override:
        return Path(override).expanduser()
    base = os.environ.get("XDG_STATE_HOME") or str(Path.home() / ".local" / "state")
    return Path(base) / SERVICE_NAME


def log(message: str) -> None:
    print(time.strftime("%Y-%m-%dT%H:%M:%S ") + message, file=sys.stderr, flush=True)


class Store:
    def __init__(self, directory: Path):
        self.directory = directory
        self.path = directory / "credentials.json"
        self.lock_path = directory / "credentials.lock"

    @contextlib.contextmanager
    def locked(self):
        self.directory.mkdir(parents=True, exist_ok=True)
        os.chmod(self.directory, 0o700)
        fd = os.open(self.lock_path, os.O_RDWR | os.O_CREAT, 0o600)
        try:
            fcntl.flock(fd, fcntl.LOCK_EX)
            yield self
        finally:
            fcntl.flock(fd, fcntl.LOCK_UN)
            os.close(fd)

    def load(self) -> dict:
        try:
            with open(self.path, encoding="utf-8") as f:
                data = json.load(f)
        except FileNotFoundError:
            return {}
        return data.get("credentials", {})

    def save(self, credentials: dict) -> None:
        fd, tmp = tempfile.mkstemp(dir=self.directory, prefix=".credentials.", suffix=".tmp")
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as f:
                json.dump({"version": 1, "credentials": credentials}, f, indent=2, sort_keys=True)
                f.flush()
                os.fsync(f.fileno())
            os.replace(tmp, self.path)
        except BaseException:
            with contextlib.suppress(FileNotFoundError):
                os.unlink(tmp)
            raise
        dir_fd = os.open(self.directory, os.O_RDONLY)
        try:
            os.fsync(dir_fd)
        finally:
            os.close(dir_fd)


def http(method: str, url: str, headers: dict, body: bytes | None = None) -> dict:
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=HTTP_TIMEOUT_S) as resp:
            raw = resp.read()
    except urllib.error.HTTPError as e:
        raw = e.read()
        try:
            detail = json.loads(raw)
            code = detail.get("errorCode", "")
            message = detail.get("errorMessage", "")
        except ValueError:
            code, message = "", raw.decode("utf-8", "replace")[:200]
        if code in INVALID_REFRESH_ERRORS:
            raise InvalidRefreshToken(f"{code}: {message}") from None
        raise DevAuthError(f"HTTP {e.code} from {urllib.parse.urlsplit(url).path}: {code or message}") from None
    except (urllib.error.URLError, socket.timeout, ConnectionError) as e:
        raise DevAuthError(f"{urllib.parse.urlsplit(url).netloc} unreachable: {e}") from None
    return json.loads(raw) if raw else {}


def token_request(form: dict) -> dict:
    basic = base64.b64encode(f"{CLIENT_ID}:{CLIENT_SECRET}".encode()).decode()
    headers = {"Authorization": f"Basic {basic}", "Content-Type": "application/x-www-form-urlencoded"}
    return http("POST", TOKEN_URL, headers, urllib.parse.urlencode(form).encode())


def credential_from_token(token: dict, received_at: float) -> dict:
    return {
        "account_id": token["account_id"],
        "display_name": token.get("displayName", ""),
        "access_token": token["access_token"],
        "access_expires_at": received_at + int(token["expires_in"]),
        "refresh_token": token["refresh_token"],
        "refresh_expires_at": received_at + int(token["refresh_expires"]),
        "status": "ok",
        "error": "",
        "refreshed_at": received_at,
    }


def refresh(credential: dict) -> dict:
    received_at = time.time()
    token = token_request({"grant_type": "refresh_token", "refresh_token": credential["refresh_token"]})
    return credential_from_token(token, received_at)


def exchange_code_for(access_token: str) -> str:
    return http("GET", EXCHANGE_URL, {"Authorization": f"Bearer {access_token}"})["code"]


def refresh_locked(store: Store, name: str, within_s: float) -> dict:
    credentials = store.load()
    credential = credentials.get(name)
    if credential is None:
        raise KeyError(name)
    if credential["status"] != "ok":
        raise NeedsLogin(f"credential {name} needs a new login: {credential['error']}")
    if credential["access_expires_at"] - time.time() > within_s:
        return credential
    try:
        updated = refresh(credential)
    except InvalidRefreshToken as e:
        credential["status"] = "invalid"
        credential["error"] = str(e)
        credentials[name] = credential
        store.save(credentials)
        log(f"{name}: refresh token rejected, run `add {name}` or `import {name}` again ({e})")
        raise
    credentials[name] = updated
    store.save(credentials)
    log(f"{name}: refreshed, access until {fmt_time(updated['access_expires_at'])}")
    return updated


def refresh_all(store: Store) -> None:
    with store.locked():
        names = list(store.load())
    for name in names:
        with store.locked():
            try:
                refresh_locked(store, name, REFRESH_ACCESS_WITHIN_S)
            except (KeyError, NeedsLogin):
                pass
            except DevAuthError as e:
                log(f"{name}: refresh failed, will retry: {e}")


def make_handler(store: Store):
    class Handler(BaseHTTPRequestHandler):
        server_version = "eosg-devauth"

        def log_message(self, fmt, *args):
            pass

        def send_json(self, status: int, payload: dict) -> None:
            body = json.dumps(payload).encode()
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            parts = self.path.split("?", 1)[0].strip("/").split("/")
            if len(parts) != 2 or parts[1] != "exchange_code":
                self.send_json(404, {"error": "not_found"})
                return
            name = urllib.parse.unquote(parts[0])
            try:
                with store.locked():
                    credential = refresh_locked(store, name, REQUEST_ACCESS_WITHIN_S)
                code = exchange_code_for(credential["access_token"])
            except KeyError:
                log(f"{name}: requested but not configured")
                self.send_json(404, {"error": f"no credential named {name}"})
                return
            except DevAuthError as e:
                log(f"{name}: exchange code failed: {e}")
                self.send_json(500, {"error": str(e)})
                return
            log(f"{name}: handed out an exchange code")
            self.send_json(200, {"exchange_code": code})

        def do_POST(self):
            self.send_json(405, {"error": "method_not_allowed"})

        do_PUT = do_DELETE = do_PATCH = do_POST

    return Handler


class Server(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def bind_servers(hosts: list[str], port: int, handler) -> list[ThreadingHTTPServer]:
    servers = []
    for host in hosts:
        cls = Server
        if ":" in host:
            cls = type("Server6", (Server,), {"address_family": socket.AF_INET6})
        try:
            servers.append(cls((host, port), handler))
        except OSError as e:
            if host == "::1" and len(hosts) > 1:
                log(f"skipping {host}: {e}")
                continue
            raise DevAuthError(f"cannot listen on {host}:{port}: {e}") from None
    return servers


def cmd_serve(args) -> int:
    store = Store(state_dir())
    with store.locked():
        names = sorted(store.load())
    servers = bind_servers(args.host or ["127.0.0.1", "::1"], args.port, make_handler(store))
    for server in servers:
        threading.Thread(target=server.serve_forever, daemon=True).start()
    log(f"listening on port {args.port} ({', '.join(s.server_address[0] for s in servers)}), credentials: {', '.join(names) or 'none'}")
    try:
        while True:
            refresh_all(store)
            time.sleep(REFRESH_INTERVAL_S)
    except KeyboardInterrupt:
        return 0


def store_new(store: Store, name: str, token: dict, received_at: float, replace: bool) -> None:
    with store.locked():
        credentials = store.load()
        for other, existing in credentials.items():
            if other != name and existing["account_id"] == token["account_id"]:
                raise DevAuthError(f"account {token.get('displayName', '')} is already stored as {other}")
        if name in credentials and not replace:
            raise DevAuthError(f"credential {name} exists; pass --replace to overwrite it")
        credentials[name] = credential_from_token(token, received_at)
        store.save(credentials)
    print(f"{name}: stored {token.get('displayName', '')}, refresh valid until {fmt_time(received_at + int(token['refresh_expires']))}")


def parse_auth_code(text: str) -> str:
    text = text.strip()
    if text.startswith("http"):
        query = urllib.parse.parse_qs(urllib.parse.urlsplit(text).query)
        if "error" in query:
            raise DevAuthError(f"login failed: {query['error'][0]}")
        if "code" not in query:
            raise DevAuthError("that URL has no code= parameter")
        return query["code"][0]
    return text


def cmd_add(args) -> int:
    validate_name(args.name)
    raw = args.code
    if raw is None:
        print("Open this URL in a browser and log in with the Epic account for", args.name)
        print()
        print("  " + LOGIN_URL)
        print()
        print(f"The browser then lands on {REDIRECT_PREFIX}?code=... (the page itself may not load).")
        raw = input("Paste that full URL here: ")
    received_at = time.time()
    token = token_request({"grant_type": "authorization_code", "code": parse_auth_code(raw), "token_type": "eg1"})
    store_new(Store(state_dir()), args.name, token, received_at, args.replace)
    return 0


def cmd_import(args) -> int:
    base = args.source.rstrip("/")
    store = Store(state_dir())
    failed = 0
    for name in args.names:
        validate_name(name)
        try:
            code = http("GET", f"{base}/{urllib.parse.quote(name)}/exchange_code", {})["exchange_code"]
            received_at = time.time()
            token = token_request({"grant_type": "exchange_code", "exchange_code": code, "token_type": "eg1"})
            store_new(store, name, token, received_at, args.replace)
        except DevAuthError as e:
            print(f"{name}: {e}", file=sys.stderr)
            failed += 1
    return 1 if failed else 0


def cmd_list(args) -> int:
    store = Store(state_dir())
    with store.locked():
        credentials = store.load()
    if args.json:
        print(json.dumps({
            name: {k: c[k] for k in ("display_name", "status", "error", "access_expires_at", "refresh_expires_at")}
            for name, c in sorted(credentials.items())
        }, indent=2))
        return 0
    if not credentials:
        print(f"no credentials in {store.path}")
        return 0
    rows = [("NAME", "ACCOUNT", "STATUS", "ACCESS UNTIL", "REFRESH UNTIL")]
    for name, c in sorted(credentials.items()):
        rows.append((name, c["display_name"], c["status"], fmt_time(c["access_expires_at"]), fmt_time(c["refresh_expires_at"])))
    widths = [max(len(r[i]) for r in rows) for i in range(len(rows[0]))]
    for row in rows:
        print("  ".join(cell.ljust(w) for cell, w in zip(row, widths)).rstrip())
    return 0


def cmd_remove(args) -> int:
    store = Store(state_dir())
    with store.locked():
        credentials = store.load()
        credential = credentials.pop(args.name, None)
        if credential is None:
            raise DevAuthError(f"no credential named {args.name}")
        store.save(credentials)
    if credential["status"] == "ok" and credential["access_expires_at"] > time.time():
        with contextlib.suppress(DevAuthError):
            http("DELETE", KILL_URL + credential["access_token"], {"Authorization": f"Bearer {credential['access_token']}"})
    print(f"{args.name}: removed")
    return 0


def cmd_install(args) -> int:
    if not sys.platform.startswith("linux") or shutil.which("systemctl") is None:
        raise DevAuthError("install needs Linux with systemd; elsewhere run `serve` directly")
    target_dir = Path.home() / ".local" / "share" / SERVICE_NAME
    target_dir.mkdir(parents=True, exist_ok=True)
    target = target_dir / "devauth.py"
    shutil.copyfile(Path(__file__).resolve(), target)
    unit_dir = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "systemd" / "user"
    unit_dir.mkdir(parents=True, exist_ok=True)
    unit = unit_dir / f"{SERVICE_NAME}.service"
    unit.write_text(
        "[Unit]\n"
        "Description=EOSG headless Dev Auth service (localhost:{port})\n"
        "After=network-online.target\n"
        "Wants=network-online.target\n"
        "\n"
        "[Service]\n"
        "ExecStart={python} {script} serve --port {port}\n"
        "Environment=EOSG_DEVAUTH_STATE={state}\n"
        "Restart=always\n"
        "RestartSec=5\n"
        "\n"
        "[Install]\n"
        "WantedBy=default.target\n".format(python=sys.executable, script=target, port=args.port, state=state_dir())
    )
    for cmd in (["daemon-reload"], ["enable", f"{SERVICE_NAME}.service"], ["restart", f"{SERVICE_NAME}.service"]):
        subprocess.run(["systemctl", "--user", *cmd], check=True)
    print(f"installed {unit} running {target}")
    linger = subprocess.run(["loginctl", "show-user", os.environ.get("USER", ""), "-p", "Linger", "--value"], capture_output=True, text=True)
    if linger.stdout.strip() != "yes":
        print(f"user services stop at logout; run `loginctl enable-linger {os.environ.get('USER', '')}` to keep it running")
    return 0


def validate_name(name: str) -> None:
    if not name or "/" in name or name != name.strip():
        raise DevAuthError(f"invalid credential name {name!r}")


def fmt_time(epoch: float) -> str:
    return time.strftime("%Y-%m-%d %H:%M", time.localtime(epoch))


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(prog="python3 scripts/devauth", description="Headless EOS Dev Auth Tool: serves localhost:4545/<name>/exchange_code and keeps its Epic sessions refreshed.")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("serve", help="answer Developer logins and refresh credentials in the background")
    p.add_argument("--port", type=int, default=DEFAULT_PORT)
    p.add_argument("--host", action="append", help="address to listen on, repeatable (default: 127.0.0.1 and ::1)")
    p.set_defaults(func=cmd_serve)

    p = sub.add_parser("add", help="log an Epic account in through a browser and store it as NAME")
    p.add_argument("name")
    p.add_argument("--code", help="the eossdkauth redirect URL, or its code, instead of prompting")
    p.add_argument("--replace", action="store_true")
    p.set_defaults(func=cmd_add)

    p = sub.add_parser("import", help="copy credentials from a running Dev Auth Tool as new, independent sessions")
    p.add_argument("names", nargs="+", metavar="NAME")
    p.add_argument("--from", dest="source", default=f"http://localhost:{DEFAULT_PORT}", help="Dev Auth Tool URL (default: %(default)s)")
    p.add_argument("--replace", action="store_true")
    p.set_defaults(func=cmd_import)

    p = sub.add_parser("list", help="show stored credentials and when they expire")
    p.add_argument("--json", action="store_true")
    p.set_defaults(func=cmd_list)

    p = sub.add_parser("remove", help="forget a credential and end its Epic session")
    p.add_argument("name")
    p.set_defaults(func=cmd_remove)

    p = sub.add_parser("install", help="install and start the systemd user service (Linux)")
    p.add_argument("--port", type=int, default=DEFAULT_PORT)
    p.set_defaults(func=cmd_install)

    args = parser.parse_args(argv)
    try:
        return args.func(args)
    except DevAuthError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
