import posixpath
import re

OWNED = re.compile(r"^(EOS|IEOS|EOSG\w*)(\.|$)")
SLUG_DROP = re.compile(r"[^\w\- ]")


def href(from_path, to_path, anchor=None):
    fragment = f"#{anchor}" if anchor else ""
    if to_path == from_path and anchor:
        return fragment
    relative = posixpath.relpath(to_path, posixpath.dirname(from_path) or ".")
    return (relative if relative.startswith(".") else f"./{relative}") + fragment


def slug(text):
    return SLUG_DROP.sub("", text.strip().lower()).replace(" ", "-")


class Links:
    def __init__(self):
        self.targets = {}
        self.constants = {}
        self.qualified = {}

    def add(self, symbol, path, anchor=None):
        self.targets.setdefault(symbol, (path, anchor))

    def add_constant(self, owner, name, path, anchor=None, enum=None):
        symbol = f"{owner}.{name}"
        self.add(symbol, path, anchor)
        self.constants.setdefault(symbol, []).append(enum)
        if enum:
            self.qualified[f"{owner}.{enum}.{name}"] = symbol

    def constant_owners(self, symbol):
        return self.constants.get(symbol, [])

    def get(self, symbol):
        return self.targets.get(symbol)

    def href(self, symbol, from_path):
        target = self.targets.get(symbol)
        return href(from_path, *target) if target else None

    def owns(self, symbol):
        return bool(OWNED.match(symbol))
