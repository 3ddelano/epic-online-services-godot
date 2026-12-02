import os
import pathlib
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "scripts" / "gen"))

import model
import naming
import render_cpp
import render_cs
import render_gd
import render_tests
import sdk as eos_sdk

FIXTURE = HERE / "fixture" / "Include"
SPEC = HERE / "specs" / "widgets.toml"
EXPECTED = HERE / "expected"


def _outputs(sdk, spec=SPEC):
    iface = model.load(spec, sdk, wired=["Widgets"])
    files = {path.name: text for path, text in render_cpp.render(iface, pathlib.Path("gen")).items()}
    files["eos_region.gd"] = render_gd.render(iface)
    files["handles.h"] = render_cpp.render_handles([iface], pathlib.Path("gen"))[pathlib.Path("gen") / "handles.h"]
    files["cases.json"] = render_tests.render([iface])
    files["Widgets.g.cs"] = render_cs.render(sdk, iface, {})
    files.update({path.name: text for path, text in render_cpp.render_wiring([iface], pathlib.Path("gen")).items()})
    return files


class GoldenTest(unittest.TestCase):
    def test_fixture_outputs_match_golden_files(self):
        files = _outputs(eos_sdk.load(FIXTURE))
        if os.environ.get("EOSG_UPDATE_GOLDEN"):
            EXPECTED.mkdir(exist_ok=True)
            for name, text in files.items():
                (EXPECTED / name).write_text(text, encoding="utf-8")
        self.assertEqual(sorted(files), sorted(p.name for p in EXPECTED.iterdir()))
        for name, text in files.items():
            with self.subTest(file=name):
                self.assertEqual(text, (EXPECTED / name).read_text(encoding="utf-8"))


class SpecErrorTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sdk = eos_sdk.load(FIXTURE)

    def _load(self, old, new):
        text = SPEC.read_text(encoding="utf-8")
        self.assertIn(old, text)
        with tempfile.TemporaryDirectory() as tmp:
            spec = pathlib.Path(tmp) / SPEC.name
            spec.write_text(text.replace(old, new, 1), encoding="utf-8")
            return model.load(spec, self.sdk)

    def assertSpecError(self, old, new, message):
        with self.assertRaises(model.SpecError) as raised:
            self._load(old, new)
        self.assertIn(message, str(raised.exception))

    def test_unbound_function_fails_coverage(self):
        self.assertSpecError("GetWidgetCount = {}\n", "", "are neither generated, nor in manual, nor in skip")

    def test_unbound_handle_method_fails_coverage(self):
        self.assertSpecError("SetLabel = {}\n", "", "are neither generated, nor in manual, nor in skip")

    def test_deprecated_function_needs_no_skip(self):
        self.assertSpecError("name = \"Widgets\"\n", "name = \"Widgets\"\nskip = { OldThing = \"old\" }\n", "deprecated by the SDK")

    def test_skip_needs_a_reason(self):
        self.assertSpecError("name = \"Widgets\"\n", "name = \"Widgets\"\nskip = { OldThing = \"\" }\n", "skip must map each function name")

    def test_unknown_key(self):
        self.assertSpecError("GetWidgetCount = {}", "GetWidgetCount = { colour = 1 }", "unknown keys ['colour']")

    def test_optional_must_be_a_string_or_id(self):
        self.assertSpecError('CreateWidget = { optional = ["Name"] }', 'CreateWidget = { optional = ["Shape"] }', "optional 'Shape' is not")

    def test_string_buffer_without_a_derivable_length_needs_one(self):
        self.assertSpecError('GetSecret = { buffer_length = "EOS_WIDGETS_SECRET_BYTES" }', "GetSecret = {}", "add buffer_length")

    def test_buffer_length_and_key_are_derived(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "GetWidgetName")
        self.assertEqual((function.out.c_type, function.out.key), ("EOS_WIDGETS_WIDGETNAME_MAX_LENGTH", "widget_name"))

    def test_api_version_comes_from_the_apiversion_comment(self):
        function = next(f for f in self._load("GetWidgetCount = {}", "GetWidgetCount = {}").functions if f.name == "GetWidgetCount")
        self.assertEqual(function.api_version, "EOS_WIDGETS_COUNTWIDGETS_API_LATEST")

    def test_handle_methods_reject_options_only_keys(self):
        self.assertSpecError("SetLabel = {}", 'SetLabel = { options_class = "X" }', "only apply to functions that take an Options object")

    def test_spec_enum_required_for_sdk_enum_fields(self):
        self.assertSpecError('WidgetShape = "EOS_EWidgetShape"\n', "", "add EOS_EWidgetShape to the enums table")


class SdkParserTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sdk = eos_sdk.load(FIXTURE)

    def test_enum_values_follow_c_rules(self):
        values = [(m.name, m.value) for m in self.sdk.enum("EOS_EWidgetShape")]
        self.assertEqual(values, [("EOS_WS_Square", "0"), ("EOS_WS_Round", "1"), ("EOS_WS_Star", "16")])

    def test_typedefs_resolve(self):
        self.assertEqual(self.sdk.resolve("EOS_WidgetId"), "const char*")
        self.assertEqual(self.sdk.resolve("EOS_EWidgetAttributeType"), "EOS_EAttributeType")

    def test_function_docs_are_read(self):
        self.assertTrue(model.DEPRECATED.search(" ".join(self.sdk.function("EOS_Widgets_OldThing").doc)))

    def test_missing_headers_fail(self):
        with tempfile.TemporaryDirectory() as tmp, self.assertRaises(eos_sdk.SdkError):
            eos_sdk.load(tmp)


class NamingTest(unittest.TestCase):
    def test_snake(self):
        cases = {"bIsVoiceEnabled": "is_voice_enabled", "RTCRoomName": "rtc_room_name", "PUIDs": "puids", "AccountIDs": "account_ids"}
        for name, expected in cases.items():
            self.assertEqual(naming.snake(name), expected)

    def test_singular(self):
        cases = {"Entries": "Entry", "Addresses": "Address", "Matches": "Match", "Status": "Status", "Data": "Data", "Tags": "Tag"}
        for name, expected in cases.items():
            self.assertEqual(naming.singular(name), expected)

    def test_epic_slug(self):
        cases = {"EOS_P2P_SendPacket": "eos-p-2-p-send-packet", "EOS_RTCAdmin_Kick": "eos-rtc-admin-kick",
                 "EOS_Lobby_CreateLobbyOptions": "eos-lobby-create-lobby-options", "EOS_EResult": "eos-e-result"}
        for name, expected in cases.items():
            self.assertEqual(naming.epic_slug(name), expected)


if __name__ == "__main__":
    unittest.main()
