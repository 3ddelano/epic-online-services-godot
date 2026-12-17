import getpass
import re
import socket
from pathlib import Path

HEX_ID = re.compile(r"(?<![0-9A-Za-z])[0-9a-fA-F]{32}(?![0-9A-Za-z])")
LONG_HEX = re.compile(r"(?<![0-9A-Za-z])[0-9a-fA-F]{40,}(?![0-9A-Za-z])")
JWT = re.compile(r"eyJ[A-Za-z0-9_-]{8,}(?:\.[A-Za-z0-9_-]{4,}){1,2}")
BEARER = re.compile(r"(?i)\b(bearer|token|secret|password|exchange_code|code)(\s*[=:]\s*|\s+)([A-Za-z0-9_\-.~+/]{16,}=*)")
IPV4 = re.compile(r"(?<![\d.])(?!127\.0\.0\.1\b|0\.0\.0\.0\b)(?:\d{1,3}\.){3}\d{1,3}(?::\d{1,5})?(?![\d.-])")
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
ENV_LINE = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$")
MIN_SECRET_LENGTH = 4
PUBLIC_ENV_KEYS = ("PRODUCT_VERSION",)


def read_env(path):
    values = {}
    try:
        lines = Path(path).read_text(encoding="utf-8").splitlines()
    except OSError:
        return values
    for line in lines:
        if line.lstrip().startswith("#"):
            continue
        match = ENV_LINE.match(line)
        if match and match.group(2).strip('"'):
            values[match.group(1)] = match.group(2).strip('"')
    return values


class Masker:
    def __init__(self, env=None, names=(), home=None, user=None, host=None):
        self._replacements = {}
        for key, value in (env or {}).items():
            if key not in PUBLIC_ENV_KEYS:
                self.add(value, f"<{key.lower()}>")
        for name in names:
            self.add(name, "<display name>")
        home = str(Path.home()) if home is None else home
        if home and home != "/":
            self.add(home, "~")
        user = getpass.getuser() if user is None else user
        self.add(user, "<user>")
        host = socket.gethostname() if host is None else host
        self.add(host, "<host>")

    def add(self, text, label="<display name>"):
        text = str(text or "").strip()
        if len(text) >= MIN_SECRET_LENGTH and text not in self._replacements:
            self._replacements[text] = label

    def mask(self, text):
        text = str(text)
        for secret in sorted(self._replacements, key=len, reverse=True):
            text = re.sub(re.escape(secret), self._replacements[secret], text, flags=re.IGNORECASE)
        text = JWT.sub("<token>", text)
        text = BEARER.sub(lambda m: f"{m.group(1)}{m.group(2)}<token>", text)
        text = LONG_HEX.sub("<hex>", text)
        text = HEX_ID.sub("<id>", text)
        text = EMAIL.sub("<email>", text)
        return IPV4.sub("<ip>", text)

    def mask_value(self, value):
        if isinstance(value, str):
            return self.mask(value)
        if isinstance(value, list):
            return [self.mask_value(item) for item in value]
        if isinstance(value, dict):
            return {self.mask(str(key)): self.mask_value(item) for key, item in value.items()}
        return value

    def leaks(self, text):
        found = []
        lowered = str(text).lower()
        for secret, label in self._replacements.items():
            if label not in ("~", ".", "<user>", "<host>") and secret.lower() in lowered:
                found.append(label)
        if HEX_ID.search(str(text)):
            found.append("<id>")
        return sorted(set(found))
