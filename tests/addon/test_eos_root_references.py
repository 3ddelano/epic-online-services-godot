import re
import unittest
from pathlib import Path

from tests.addon.test_autoload_names import ADDON, code

ROOT_MEMBER = re.compile(r"^(?:static )?(?:func|var) (\w+)", re.M)
HELPERS = ("object_string.gd", "local_user.gd")


def root_references(text):
    members = ROOT_MEMBER.findall(text)
    names = re.compile(r"(?<![.\w])(EOS|" + "|".join(members) + r")\b(?!\s*:)")
    found = []
    inside = False
    for number, line in enumerate(text.splitlines(), 1):
        if line.strip() and not line.startswith("\t"):
            inside = line.startswith("class ")
        if not inside or not line.startswith("\t"):
            continue
        declared = re.match(r"\s*(?:static )?func (\w+)", line)
        for match in names.finditer(line):
            if not declared or match.start(1) != declared.start(1):
                found.append(f"{number}: {match.group(1)}")
    return found


class EosRootReferencesTest(unittest.TestCase):
    def test_finds_a_reference_to_the_root_script(self):
        text = "static func wait() -> void:\n\tpass\n\nclass A:\n\tclass B:\n\t\tvar id: String = EOS.get_id()\n\t\tfunc run() -> void:\n\t\t\twait()\n\t\tfunc wait() -> void:\n\t\t\tprint(self.wait)\n"
        self.assertEqual(root_references(text), ["6: EOS", "8: wait"])

    def test_inner_classes_of_eos_gd_do_not_name_the_root_script(self):
        found = root_references(code(ADDON / "eos.gd"))
        self.assertEqual(found, [], "an inner class of eos.gd that names EOS or one of its functions makes Godot 4.2 take a minute to exit, see adr/0037-eos-gd-inner-classes-do-not-name-eos.md")

    def test_helpers_of_eos_gd_do_not_name_it(self):
        for name in HELPERS:
            self.assertIsNone(re.search(r"\bEOS\b", code(ADDON / name)), name)


if __name__ == "__main__":
    unittest.main()
