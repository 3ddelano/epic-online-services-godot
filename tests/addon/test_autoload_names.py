import re
import unittest
from pathlib import Path

ADDON = Path(__file__).resolve().parents[2] / "sample" / "addons" / "epic-online-services-godot"
TOKENS = re.compile(r'"""[\s\S]*?"""|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|#[^\n]*')


def autoload_names():
    plugin = (ADDON / "plugin.gd").read_text()
    block = re.search(r"var _autoloads: Dictionary = \{(.*?)\n\}", plugin, re.S).group(1)
    return re.findall(r'"(\w+)":', block)


def code(path):
    return TOKENS.sub(lambda m: re.sub(r"[^\n]", " ", m.group(0)), path.read_text())


class AutoloadNamesTest(unittest.TestCase):
    def test_plugin_registers_autoloads(self):
        self.assertIn("HAuth", autoload_names())

    def test_addon_scripts_look_autoloads_up_at_runtime(self):
        names = re.compile(r"\b(" + "|".join(autoload_names()) + r")\b")
        found = []
        for path in sorted(ADDON.rglob("*.gd")):
            for number, line in enumerate(code(path).splitlines(), 1):
                for match in names.finditer(line):
                    found.append(f"{path.relative_to(ADDON)}:{number}: {match.group(1)}")
        self.assertEqual(found, [], "use HUtil._autoload(^\"/root/<name>\") instead, see adr/0034-addon-autoload-lookups.md")


if __name__ == "__main__":
    unittest.main()
