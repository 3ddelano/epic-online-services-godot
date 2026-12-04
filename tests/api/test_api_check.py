import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / "scripts"))

from api_check import breaking_changes

BASE = """class EOSGThing extends RefCounted
enum EOS.Shape.Round = 1
enum EOSGThing.Mode.MODE_NONE = 0
const EOSGThing.LIMIT: int = 4
func EOSGThing.count() -> int
func EOSGThing.rename(name: String) -> int
signal IEOS.done(data: Dictionary)
var EOS.Options.size: int
"""


class BreakingChangesTest(unittest.TestCase):
    def _changes(self, old, new):
        self.assertIn(old, BASE)
        return breaking_changes(BASE, BASE.replace(old, new))

    def test_unchanged(self):
        self.assertEqual(breaking_changes(BASE, BASE), [])

    def test_additions_are_compatible(self):
        self.assertEqual(breaking_changes(BASE, BASE + "func EOSGThing.extra() -> void\n"), [])

    def test_new_optional_argument_is_compatible(self):
        self.assertEqual(self._changes("count() -> int", "count(limit: int = 10) -> int"), [])

    def test_renamed_argument_is_compatible(self):
        self.assertEqual(self._changes("rename(name: String)", "rename(label: String)"), [])

    def test_argument_widened_to_variant_is_compatible(self):
        self.assertEqual(self._changes("rename(name: String)", "rename(name: Variant)"), [])

    def test_array_argument_widened_to_packed_string_array_is_compatible(self):
        self.assertEqual(self._changes("rename(name: String)", "rename(name: PackedStringArray)"), ["changed arguments: func EOSGThing.rename"])
        array = BASE.replace("rename(name: String)", "rename(names: Array)")
        self.assertEqual(breaking_changes(array, array.replace("names: Array", "names: PackedStringArray")), [])
        self.assertEqual(breaking_changes(array.replace("names: Array", "names: PackedStringArray"), array), ["changed arguments: func EOSGThing.rename"])

    def test_argument_narrowed_from_variant_is_breaking(self):
        self.assertEqual(breaking_changes(BASE.replace("rename(name: String)", "rename(name: Variant)"), BASE), ["changed arguments: func EOSGThing.rename"])

    def test_removed_member_is_breaking(self):
        self.assertEqual(self._changes("func EOSGThing.count() -> int\n", ""), ["removed: func EOSGThing.count"])

    def test_new_required_argument_is_breaking(self):
        self.assertEqual(self._changes("count() -> int", "count(limit: int) -> int"), ["required argument added: func EOSGThing.count"])

    def test_changed_return_is_breaking(self):
        self.assertEqual(self._changes("count() -> int", "count() -> String"), ["changed return: func EOSGThing.count: int -> String"])

    def test_return_narrowed_to_subclass_is_compatible(self):
        base = BASE + "class EOSGChild extends EOSGThing\nfunc EOSGThing.parent() -> RefCounted\n"
        self.assertEqual(breaking_changes(base, base.replace("parent() -> RefCounted", "parent() -> EOSGChild")), [])

    def test_return_narrowed_from_variant_is_compatible(self):
        self.assertEqual(breaking_changes(BASE.replace("count() -> int", "count() -> Variant"), BASE), [])

    def test_return_widened_to_parent_is_breaking(self):
        base = BASE + "class EOSGChild extends EOSGThing\nfunc EOSGThing.parent() -> EOSGChild\n"
        self.assertEqual(breaking_changes(base, base.replace("parent() -> EOSGChild", "parent() -> EOSGThing")), ["changed return: func EOSGThing.parent: EOSGChild -> EOSGThing"])

    def test_removed_native_constants_are_breaking(self):
        self.assertEqual(self._changes("enum EOSGThing.Mode.MODE_NONE = 0\n", ""), ["removed: enum EOSGThing.Mode.MODE_NONE"])
        self.assertEqual(self._changes("const EOSGThing.LIMIT: int = 4\n", ""), ["removed: const EOSGThing.LIMIT"])

    def test_changed_enum_value_is_breaking(self):
        self.assertTrue(self._changes("Round = 1", "Round = 2")[0].startswith("changed: enum EOS.Shape.Round"))

    def test_changed_signal_arguments_are_breaking(self):
        self.assertEqual(self._changes("done(data: Dictionary)", "done(data: Dictionary, extra: int)"), ["changed arguments: signal IEOS.done"])

    def test_changed_property_type_is_breaking(self):
        self.assertTrue(self._changes("size: int", "size: float")[0].startswith("changed: var EOS.Options.size"))


if __name__ == "__main__":
    unittest.main()
