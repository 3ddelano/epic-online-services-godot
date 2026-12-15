import dataclasses
import json
import os
import pathlib
import sys
import tempfile
import types
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "scripts" / "gen"))

import cpp
import cs_doc
import function_kinds
import gdscript
import kinds
import model
import naming
import render_cpp
import render_cs
import render_cs_heos
import render_docs
import render_editor_help
import render_gd
import render_heos
import render_heos_tests
import render_reference
import render_tests
import sdk as eos_sdk
from links import Links

FIXTURE = HERE / "fixture" / "Include"
SPEC = HERE / "specs" / "widgets.toml"
FREE_SPEC = HERE / "specs" / "gadgets.toml"
GUARDS_SPEC = HERE / "specs" / "guards.toml"
WIRED = ["Widgets", "Gadgets", "Guards"]
SHARED = HERE / "enums.toml"
SHARED_TEMPLATE = "class Widgets:\n\tconst Size = 1\n"
EXPECTED = HERE / "expected"
HEOS = HERE / "fixture" / "heos"
REFERENCE = HERE / "fixture" / "reference"


def _heos_sources():
    return {p.name: p.read_text(encoding="utf-8") for p in sorted(HEOS.glob("h*.gd"))}


def _heos_outputs():
    autoloads = render_heos.read_autoloads((HEOS / "plugin.gd").read_text(encoding="utf-8"))
    return {path.replace("/", "_"): text for path, text in render_heos.render(_heos_sources(), autoloads).items()}


def _heos_cs_outputs(ifaces, top_enums):
    autoloads = render_heos.read_autoloads((HEOS / "plugin.gd").read_text(encoding="utf-8"))
    return render_cs_heos.render(_heos_sources(), autoloads, render_cs_heos.eos_types(ifaces, top_enums))


def _reference(ifaces, shared, **changes):
    autoloads = render_heos.read_autoloads((HEOS / "plugin.gd").read_text(encoding="utf-8"))
    texts = {name: (REFERENCE / name).read_text(encoding="utf-8") for name in ("eos.gd", "runtime.gd", "classes.toml", "reference.toml")}
    for name, (old, new) in changes.items():
        if old not in texts[name]:
            raise AssertionError(f"{old!r} is not in {name}")
        texts[name] = texts[name].replace(old, new, 1)
    manifest = (REFERENCE / "eosg_api.txt").read_text(encoding="utf-8").splitlines()
    return render_reference.render(_heos_sources(), autoloads, texts["eos.gd"], texts["runtime.gd"], texts["classes.toml"], texts["reference.toml"],
                                   manifest, REFERENCE, ifaces, shared, strict=False)


def _outputs(sdk, spec=SPEC):
    iface = model.load(spec, sdk, wired=WIRED)
    free = model.load(FREE_SPEC, sdk, wired=WIRED)
    guards = model.load(GUARDS_SPEC, sdk, wired=WIRED)
    ifaces = [iface, free, guards]
    files = {path.name: text for i in ifaces for path, text in render_cpp.render(i, pathlib.Path("gen")).items()}
    files["eos_region.gd"] = render_gd.render(iface)
    files["gadgets_region.gd"] = render_gd.render(free)
    files["guards_region.gd"] = render_gd.render(guards)
    files.update({path.name: text for path, text in render_cpp.render_handles(ifaces, pathlib.Path("gen")).items()})
    files["cases.json"] = render_tests.render(ifaces)
    files["Widgets.g.cs"] = render_cs.render(sdk, iface, {})
    files["Gadgets.g.cs"] = render_cs.render(sdk, free, {})
    files["Guards.g.cs"] = render_cs.render(sdk, guards, {})
    files.update({path.name: text for path, text in render_cpp.render_wiring(ifaces, pathlib.Path("gen")).items()})
    shared = model.load_shared(SHARED, sdk)
    files["shared_enums.gd"] = render_gd.splice_shared(SHARED_TEMPLATE, shared)
    top_enums = render_cs.top_enums(files["shared_enums.gd"], shared)
    files["Enums.g.cs"] = render_cs.render_enums(top_enums)
    docs, sidebar = _reference(ifaces, shared)
    files.update({path.replace("/", "_"): text for path, text in docs.items()})
    files["reference-sidebar.json"] = sidebar
    autoloads = render_heos.read_autoloads((HEOS / "plugin.gd").read_text(encoding="utf-8"))
    files["heos_smoke_cases.json"] = render_heos_tests.render(_heos_sources(), autoloads)
    files.update(_heos_cs_outputs(ifaces, top_enums))
    files["editor_help.cpp"] = _editor_help(ifaces)
    return files


def _editor_help(ifaces, classes=None):
    autoloads = render_heos.read_autoloads((HEOS / "plugin.gd").read_text(encoding="utf-8")).values()
    manifest = (REFERENCE / "eosg_api.txt").read_text(encoding="utf-8").splitlines()
    return render_editor_help.render(ifaces, classes or (REFERENCE / "classes.toml").read_text(encoding="utf-8"), manifest, autoloads)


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


class NativeCodeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.files = _outputs(eos_sdk.load(FIXTURE))

    def test_handles_from_a_released_platform_have_no_eos_handle(self):
        header, source = self.files["eosg_widget_details.h"], self.files["eosg_widget_details.cpp"]
        self.assertIn("return eosg_is_current_platform(m_platform_generation) ? m_internal : nullptr;", header)
        self.assertNotIn("ERR_FAIL_NULL_V(m_internal", source)
        self.assertIn('ERR_FAIL_NULL_V_MSG(get_internal(), 0, "EOSGWidgetDetails has no EOS handle, or the platform it came from was released.");', source)

    def test_narrow_ints_are_range_checked(self):
        source = self.files["widgets_interface.cpp"]
        self.assertIn('if (!eosg_int_to(p_options->get("port_index"), options.PortIndex)) {', source)
        self.assertNotIn("static_cast<uint32_t>(static_cast<int>(", source)
        self.assertIn('must be between 0 and 4294967295.");', source)

    def test_audio_samples_are_clamped(self):
        self.assertIn("static_cast<int16_t>(CLAMP(buffer_frames[i], INT16_MIN, INT16_MAX));", self.files["widgets_interface.cpp"])

    def test_notification_ids_are_int64(self):
        source = self.files["widgets_interface.cpp"]
        self.assertIn("int64_t IEOS::widgets_interface_add_notify_widget_changed(Ref<RefCounted> p_options) {", source)
        self.assertIn("void IEOS::widgets_interface_remove_notify_widget_changed(int64_t p_notification_id) {", source)
        self.assertNotIn("static_cast<int>(EOS_INVALID_NOTIFICATIONID)", source)

    def test_ieos_methods_bind_their_argument_names(self):
        binds = self.files["widgets_interface_bind_methods.h"]
        self.assertNotIn("IEOS_BIND_METHOD", binds)
        self.assertIn('ClassDB::bind_method(D_METHOD("widgets_interface_remove_notify_widget_changed", "notification_id"), '
                      '&IEOS::widgets_interface_remove_notify_widget_changed);', binds)

    def test_missing_interface_says_what_to_do(self):
        self.assertIn('"The Widgets interface is not available: create the platform first, or check HPlatform.is_interface_available(\\"Widgets\\").");',
                      self.files["widgets_interface.cpp"])

    def test_struct_array_items_are_zeroed_and_range_checked(self):
        field = types.SimpleNamespace(name="count", field="Count", type="uint32", enum=None)
        element = types.SimpleNamespace(c_type="EOS_Widgets_Entry", api_version="EOS_WIDGETS_ENTRY_API_LATEST", fields=(field,))
        option = types.SimpleNamespace(name="entries", item="entry", shape=None, element=element, parallel=None)
        function = types.SimpleNamespace(options_class="SetEntriesOptions", kind="result", unwrap=False)
        lines = [line.strip() for line in kinds.StructArray().setup(None, option, function)]
        loop = lines.index("for (int i = 0; i < entries_count; i++) {")
        self.assertEqual(lines[loop + 1], "memset(&entries[i], 0, sizeof(entries[i]));")
        self.assertIn('if (!eosg_int_to(p_entry.get("count", Variant()), entries[i].Count)) {', lines)

    def _anticheat_setup(self, eos_function):
        option = types.SimpleNamespace(name="client_handle", field="ClientHandle", type="anticheat_handle")
        function = types.SimpleNamespace(options_class="SomeOptions", kind="result", unwrap=False, eos_function=eos_function)
        ctx = types.SimpleNamespace(anticheat_handles="anticheat_server_handles")
        return [line.strip() for line in kinds.AntiCheatHandle().setup(ctx, option, function)]

    def test_anticheat_ids_are_only_created_by_register(self):
        lookup = self._anticheat_setup("EOS_AntiCheatServer_LogPlayerSpawn")
        self.assertEqual(lookup[0], "void *client_handle_handle = _anticheat_find_handle(anticheat_server_handles, client_handle);")
        self.assertIn('ERR_FAIL_V_MSG(static_cast<int>(EOS_EResult::EOS_InvalidParameters), '
                      '"SomeOptions.client_handle is not registered: call register_client with it first.");', lookup)
        register = self._anticheat_setup("EOS_AntiCheatServer_RegisterClient")
        self.assertIn("void *client_handle_handle = _anticheat_handle_to_register(anticheat_server_handles, client_handle);", register)
        self.assertFalse(any("_anticheat_find_handle" in line for line in register))


class UnityBuildTest(unittest.TestCase):
    def test_every_generated_source_is_in_one_unity_file(self):
        gen = pathlib.Path("gen")
        files = {gen / "a.cpp": "x" * 50, gen / "b.cpp": "x" * 40, gen / "c.cpp": "x" * 30, gen / "d.cpp": "x" * 20, gen / "a.h": "x" * 999}
        unity = render_cpp.render_unity(files, gen, count=2)
        self.assertEqual(sorted(unity), [gen / "unity_1.cpp", gen / "unity_2.cpp"])
        self.assertEqual(unity[gen / "unity_1.cpp"], f'{render_cpp.MARKER}\n#include "gen/a.cpp"\n#include "gen/b.cpp"\n')
        self.assertEqual(unity[gen / "unity_2.cpp"], f'{render_cpp.MARKER}\n#include "gen/c.cpp"\n#include "gen/d.cpp"\n')

    def test_growing_one_source_moves_only_the_source_at_the_boundary(self):
        gen = pathlib.Path("gen")
        files = {gen / f"{name}.cpp": "x" * 10 for name in "abcdefgh"}

        def includes(unity):
            return [line.split('"')[1] for line in unity.splitlines()[1:]]

        before = render_cpp.render_unity(files, gen, count=2)
        files[gen / "b.cpp"] = "x" * 25
        after = render_cpp.render_unity(files, gen, count=2)
        self.assertEqual([includes(before[gen / f"unity_{i}.cpp"]) for i in (1, 2)],
                         [["gen/a.cpp", "gen/b.cpp", "gen/c.cpp", "gen/d.cpp"], ["gen/e.cpp", "gen/f.cpp", "gen/g.cpp", "gen/h.cpp"]])
        self.assertEqual([includes(after[gen / f"unity_{i}.cpp"]) for i in (1, 2)],
                         [["gen/a.cpp", "gen/b.cpp", "gen/c.cpp"], ["gen/d.cpp", "gen/e.cpp", "gen/f.cpp", "gen/g.cpp", "gen/h.cpp"]])

    def test_fewer_sources_than_unity_files_write_no_empty_file(self):
        gen = pathlib.Path("gen")
        self.assertEqual(sorted(render_cpp.render_unity({gen / "a.cpp": "x"}, gen, count=4)), [gen / "unity_1.cpp"])

    def test_only_interfaces_with_path_options_include_project_settings(self):
        source = _outputs(eos_sdk.load(FIXTURE))["widgets_interface.cpp"]
        self.assertNotIn("ProjectSettings::", source)
        self.assertNotIn("project_settings.hpp", source)


class OptionArrayTest(unittest.TestCase):
    @staticmethod
    def _option(kind, shape=None, element_kind=None):
        element = types.SimpleNamespace(fields=(types.SimpleNamespace(type=element_kind),)) if element_kind else None
        return types.SimpleNamespace(name="ids", type=kind, shape=shape, element=element, optional=False, nullable=False, default=None,
                                     default_constant=None, enum=None, wrapper=None, struct_class=None)

    def test_string_lists_are_packed_string_arrays(self):
        for option in (self._option("string_array"), self._option("product_user_id_array"), self._option("struct_array", "list", "string")):
            self.assertEqual(model.option_array_type(option), "PackedStringArray")
            self.assertEqual(render_gd._var(option), "var ids: PackedStringArray")
            iface = types.SimpleNamespace(name="Widgets", structs=(), enums=(), struct_classes=(), manual_members=())
            self.assertEqual(render_docs._Types(iface, None, {}).option(option), "PackedStringArray")

    def test_uint32_lists_are_packed_int64_arrays(self):
        option = self._option("uint32_array")
        self.assertEqual(render_gd._var(option), "var ids: PackedInt64Array")
        ctx = types.SimpleNamespace(get=lambda name: f'p_options->get("{name}")')
        self.assertEqual(kinds.Uint32Array().locals(ctx, option, None)[0], 'PackedInt64Array p_ids = p_options->get("ids");')

    def test_lists_of_mixed_values_stay_arrays(self):
        option = self._option("struct_array", "list", "variant")
        self.assertIsNone(model.option_array_type(option))
        self.assertEqual(render_gd._var(option), "var ids: Array")

    def test_fixture_string_list_is_read_as_packed_string_array(self):
        files = _outputs(eos_sdk.load(FIXTURE))
        self.assertIn('PackedStringArray p_shared_with = p_options->get("shared_with");', files["widgets_interface.cpp"])
        self.assertIn("\t\tvar shared_with: PackedStringArray\n", files["eos_region.gd"])
        self.assertNotIn("## Array of String", files["eos_region.gd"])

    def test_audio_samples_are_sent_as_packed_int32_array(self):
        source = _outputs(eos_sdk.load(FIXTURE))["widgets_interface.cpp"]
        self.assertIn("PackedInt32Array frames;", source)
        self.assertIn("frames_ptr[i] = data->Buffer->Frames[i];", source)
        self.assertNotIn("frames.append(", source)


class AntiCheatCallbackTest(unittest.TestCase):
    def test_client_peer_handles_map_the_local_peer_to_self(self):
        field = model.CallbackField("ClientHandle", "anticheat_handle", "client_handle", handle_map="anticheat_client_handles")
        self.assertEqual(cpp._callback_lines(field),
                         ['ret["client_handle"] = IEOS::get_singleton()->_anticheat_peer_handle_to_id(data->ClientHandle);'])

    def test_server_client_handles_use_their_own_map(self):
        field = model.CallbackField("ClientHandle", "anticheat_handle", "client_handle", handle_map="anticheat_server_handles")
        self.assertEqual(cpp._callback_lines(field), [
            'ret["client_handle"] = IEOS::get_singleton()->_anticheat_handle_to_id(IEOS::get_singleton()->anticheat_server_handles, data->ClientHandle);'])


class HeosDocTest(unittest.TestCase):
    def _render(self, file, old, new, autoloads=None):
        sources = _heos_sources()
        self.assertIn(old, sources[file])
        sources[file] = sources[file].replace(old, new, 1)
        return render_heos.render(sources, {"hwidgets.gd": "HWidgets"} if autoloads is None else autoloads)

    def assertDocError(self, file, old, new, message, autoloads=None):
        with self.assertRaises(gdscript.GdScriptError) as raised:
            self._render(file, old, new, autoloads)
        self.assertIn(message, str(raised.exception))

    def test_bare_reference_to_a_value_fails(self):
        self.assertDocError("hgadget.gd", "Label shown", "Label or [null]", "hgadget.gd:11: [null] is not a class")
        self.assertDocError("hgadget.gd", "Label shown", "Label or [EOS.Widgets.MAX_COUNT]", "is not a class")

    def test_reference_to_a_missing_member_fails(self):
        self.assertDocError("hgadget.gd", "Label shown", "See [method missing]", "[method missing] does not name a public method of HGadget")
        self.assertDocError("hgadget.gd", "Label shown", "See [member HWidgets.missing]", "does not name a public member of HWidgets")
        self.assertDocError("hgadget.gd", "Label shown", "See [method _private]", "does not name a public method")

    def test_param_must_belong_to_the_member(self):
        self.assertDocError("hgadget.gd", "Spins it", "Spins [param count]", "[param count] is not a parameter here")

    def test_unknown_or_unclosed_tags_fail(self):
        self.assertDocError("hgadget.gd", "Label shown", "[color=red]Label[/color]", "[color=red] is not a supported BBCode tag")
        self.assertDocError("hgadget.gd", "Spins it", "[code]Spins it", "[code] is never closed")
        self.assertDocError("hgadget.gd", "Label shown", "[b]Label", "[b] is never closed")

    def test_unregistered_script_without_class_name_fails(self):
        self.assertDocError("hgadget.gd", "class_name HGadget\n", "", "neither a class_name script nor an autoload")

    def test_autoloads_are_read_from_calls_and_tables(self):
        text = 'add_autoload_singleton("HWidgets", "res://addons/epic-online-services-godot/heos/hwidgets.gd")\nvar _autoloads: Dictionary = {\n\t"HGadgets": "res://addons/epic-online-services-godot/heos/hgadgets.gd",\n}\n'
        self.assertEqual(render_heos.read_autoloads(text), {"hwidgets.gd": "HWidgets", "hgadgets.gd": "HGadgets"})

    def test_page_needs_a_class_description(self):
        self.assertDocError("hgadget.gd", "## A gadget made by [signal HWidgets.changed]\n", "", "heos/hgadget.gd: add a ## class description")

    def test_qualified_reference_to_another_class_is_plain_code(self):
        files = self._render("hgadget.gd", "Label shown", "See [method EOS.Widgets.get_widget]")
        self.assertIn("See `EOS.Widgets.get_widget()`", files["heos/hgadget.md"])

    def test_constant_reference_uses_the_class_and_shows_the_enum(self):
        files = _heos_outputs()
        self.assertIn("see [`HWidgets.Kind.FANCY`](./hwidgets.md#Kind) and [`HWidgets.MAX_SIZE`](./hwidgets.md#MAX_SIZE)", files["heos_hgadget.md"])
        self.assertIn("Inline doc for [`Kind.FANCY`](#Kind)", files["heos_hwidgets.md"])

    def test_enum_qualified_constant_reference_fails(self):
        self.assertDocError("hgadget.gd", "[constant HWidgets.FANCY]", "[constant HWidgets.Kind.FANCY]",
                            "hgadget.gd:34: [constant HWidgets.Kind.FANCY] names its enum, which Godot's editor help does not resolve: write [constant HWidgets.FANCY]")
        self.assertDocError("hwidgets.gd", "[constant FANCY]", "[constant Kind.FANCY]", "write [constant FANCY]")

    def test_constant_in_two_enums_of_a_class_is_ambiguous(self):
        self.assertDocError("hwidgets.gd", "enum Flags { NONE = 0, BIG = 0x2 }", "enum Flags { NONE = 0, BIG = 0x2, FANCY = 8 }",
                            "hgadget.gd:34: [constant HWidgets.FANCY] is ambiguous in Godot's editor help, HWidgets has a FANCY in enum Flags, enum Kind: "
                            "reword it, for example [code]FANCY[/code] of [enum HWidgets.Kind]")

    def test_eos_constant_references_resolve_through_the_links(self):
        links = Links()
        links.add("EOS.Widgets.WidgetShape", "api/widgets.md", "widgetshape")
        links.add_constant("EOS", "TimedOut", "api/enums.md", "result", "Result")
        links.add_constant("EOS.Widgets", "Unknown", "api/widgets.md", "shape", "Shape")
        links.add_constant("EOS.Widgets", "Unknown", "api/widgets.md", "kind", "Kind")
        sources = _heos_sources()

        def render(text):
            changed = dict(sources, **{"hgadget.gd": sources["hgadget.gd"].replace("Label shown", text, 1)})
            return render_heos.render(changed, {"hwidgets.gd": "HWidgets"}, links=links)

        self.assertIn("Fails with [`EOS.Result.TimedOut`](../api/enums.md#result)", render("Fails with [constant EOS.TimedOut]")["heos/hgadget.md"])
        for text, message in (("[constant EOS.Result.TimedOut]", "names its enum, which Godot's editor help does not resolve: write [constant EOS.TimedOut]"),
                              ("[constant EOS.Widgets.Unknown]", "[constant EOS.Widgets.Unknown] is ambiguous in Godot's editor help, EOS.Widgets has a Unknown in enum Kind, enum Shape")):
            with self.assertRaises(gdscript.GdScriptError) as raised:
                render(text)
            self.assertIn(message, str(raised.exception))

    def test_script_without_public_members_gets_no_page(self):
        self.assertNotIn("heos_hinternal.md", _heos_outputs())

    def test_dash_lines_render_as_a_list(self):
        files = self._render("hgadget.gd", "## Label shown", "## Label keys:[br]\n## - name: [String][br]\n## - [code]size[/code]: [int]\n## Label shown")
        self.assertIn("Label keys:\n\n- `name`: `String`\n- `size`: `int`\n\nLabel shown", files["heos/hgadget.md"])

    def test_meta_description_is_the_plain_class_summary(self):
        files = self._render("hgadget.gd", "## A gadget made by [signal HWidgets.changed]\n",
                             "## A [b]gadget[/b] with [code]a*b[/code], [HWidgets], {x} <y> and [url=https://example.com]a link[/url].\n")
        self.assertIn('description: "A gadget with a*b, HWidgets, {x} <y> and a link."\n', files["heos/hgadget.md"])
        self.assertIn("custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hgadget.gd\n",
                      files["heos/hgadget.md"])

    def test_documented_inner_class_gets_a_page(self):
        files = self._render("hwidgets.gd", "class Inner extends RefCounted:", "## A helper inside [HWidgets]\nclass Inner extends RefCounted:")
        self.assertIn("Class, defined in `heos/hwidgets.gd` inside [`HWidgets`](./hwidgets.md), extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html)", files["heos/inner.md"])
        self.assertIn("### hidden {#hidden}", files["heos/inner.md"])
        self.assertNotIn("hidden", files["heos/hwidgets.md"])

    def test_strict_render_needs_every_public_member_documented(self):
        with self.assertRaises(gdscript.GdScriptError) as raised:
            render_heos.render(_heos_sources(), {"hwidgets.gd": "HWidgets"}, strict=True)
        self.assertIn("heos/hwidgets.gd:53: add a ## description to the public property HWidgets.untyped", str(raised.exception))
        self.assertIn("heos/hwidgets.gd:102: add a ## class description above class Inner", str(raised.exception))

    def _operation_error(self, body):
        sources = _heos_sources()
        sources["hwidgets.gd"] = sources["hwidgets.gd"].replace("func undocumented():\n\tpass", f"func undocumented():\n\t{body}", 1)
        pages = render_heos.load(sources, {"hwidgets.gd": "HWidgets"})
        with self.assertRaises(gdscript.GdScriptError) as raised:
            render_heos.check_operations(pages)
        return str(raised.exception)

    def test_operation_names_must_match_the_public_method(self):
        self.assertIn('HWidgets.undocumented reports its failures as "HWidgets.make_async", use "HWidgets.undocumented"',
                      self._operation_error('HUtil._report_result(self, "HWidgets.make_async", 1)'))
        self.assertIn('"HGadget.spin" does not name a public method or signal of HWidgets',
                      self._operation_error('_helper("HGadget.spin")'))
        self.assertIn('"HWidgets.missing" does not name a public method or signal of HWidgets',
                      self._operation_error('_helper("HWidgets.missing")'))
        self.assertIn('"HWidgets._private_signal" does not name a public method or signal of HWidgets',
                      self._operation_error('_helper("HWidgets._private_signal")'))

    def test_operation_names_can_name_a_public_signal(self):
        sources = _heos_sources()
        sources["hwidgets.gd"] = sources["hwidgets.gd"].replace("func undocumented():\n\tpass", "func _on_event():\n\tHUtil._report_result(self, \"HWidgets.reset\", 1)", 1)
        render_heos.check_operations(render_heos.load(sources, {"hwidgets.gd": "HWidgets"}))
        self.assertIn('_report_result operation "widgets make" is not <Class>.<method>',
                      self._operation_error('HUtil._report_result(self, "widgets make", 1)'))


class ReferenceTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        sdk = eos_sdk.load(FIXTURE)
        cls.ifaces = [model.load(spec, sdk, wired=WIRED) for spec in (SPEC, FREE_SPEC, GUARDS_SPEC)]
        cls.shared = model.load_shared(SHARED, sdk)
        cls.docs = _reference(cls.ifaces, cls.shared)[0]

    def _render(self, **changes):
        return _reference(self.ifaces, self.shared, **changes)[0]

    def assertReferenceError(self, error, message, **changes):
        with self.assertRaises(error) as raised:
            self._render(**changes)
        self.assertIn(message, str(raised.exception))

    def test_reference_to_an_eos_symbol_links_to_its_page(self):
        self.assertIn("[`EOS.Widgets.WidgetShape`](../api/widgets.md#widgetshape)", self.docs["heos/hwidgets.md"])
        self.assertIn("[`EOSGWidgetDetails`](./widgets.md#eosgwidgetdetails)", self.docs["api/eosgwidgetpeer.md"])
        self.assertIn("| [EOSGWidgetPeer](./api/eosgwidgetpeer.md) | Connects widgets over [`HWidgets`](./heos/hwidgets.md). |", self.docs["api-reference.md"])

    def test_reference_to_an_enum_value_links_to_its_enum(self):
        docs = self._render(**{"classes.toml": ('local_id = "The local user id."', 'local_id = "The local user id, or [constant MODE_B]."')})
        self.assertIn("The local user id, or [`MODE_B`](#Mode).", docs["api/eosgwidgetpeer.md"])

    def test_reference_to_a_missing_eos_symbol_fails(self):
        self.assertReferenceError(gdscript.GdScriptError, "[EOS.Widgets.Missing] does not name anything in the API reference",
                                  **{"classes.toml": ("Connects widgets over [HWidgets].", "Connects [enum EOS.Widgets.Missing].")})

    def test_heos_page_has_member_tables_csharp_names_and_related_pages(self):
        page = self.docs["heos/hgadget.md"]
        self.assertIn("| Returns | Method |", page)
        self.assertIn("| [`Array[HGadget]`](./hgadget.md) | [`children`](#children) | `[]` |", page)
        self.assertIn("C#: `HGadget.Spin`", page)
        self.assertIn("Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use). Low-level API: [Widgets](../api/widgets.md).", page)
        self.assertLess(page.index("## Signals"), page.index("## Method descriptions"))

    def test_deprecated_members_get_a_badge_and_come_last(self):
        page = self.docs["heos/hgadget.md"]
        badge = '<span className="badge badge--warning">Deprecated</span>'
        self.assertIn(f"| `bool` | [`twirl`](#twirl)`()` {badge} |", page)
        self.assertIn(f"### twirl {badge} {{#twirl}}", page)
        self.assertLess(page.index("### find_async"), page.index("### twirl"))

    def test_heos_index_and_sidebar_group_pages_by_feature(self):
        self.assertIn("## Widgets\n\nGuide: [Widgets](./topics/widgets.md), [Advanced use](./topics/widgets.md#advanced-use).", self.docs["heos-reference.md"])
        sidebar = json.loads(_reference(self.ifaces, self.shared)[1])
        self.assertEqual(sidebar["heos"], [{"type": "category", "label": "Widgets", "items": ["heos/hwidgets", "heos/hgadget"]}])
        self.assertEqual(sidebar["api"][0]["items"], ["api/eos", "api/eosgwidgetpeer", "api/eosgruntime"])

    def test_every_page_and_interface_belongs_to_one_feature(self):
        self.assertReferenceError(model.SpecError, "heos ['HGadget'] in no feature",
                                  **{"reference.toml": ('heos = ["HWidgets", "HGadget"]', 'heos = ["HWidgets"]')})
        self.assertReferenceError(model.SpecError, "api ['Widgets'] listed in more than one feature",
                                  **{"reference.toml": ('api = ["Gadgets", "Guards"]', 'api = ["Gadgets", "Guards", "Widgets"]')})
        self.assertReferenceError(model.SpecError, "has no heading with the anchor #missing",
                                  **{"reference.toml": ('"widgets#advanced-use"', '"widgets#missing"')})

    def test_class_pages_come_from_the_manifest_and_need_every_member_described(self):
        page = self.docs["api/eosgwidgetpeer.md"]
        self.assertIn("| `Error` | [`connect_to`](#connect_to)`(remote_user_id: String)` |", page)
        self.assertIn("enum Mode { MODE_A = 0, MODE_B = 1 }", page)
        self.assertNotIn("_hidden", page)
        self.assertReferenceError(model.SpecError, "add a description of EOSGWidgetPeer.local_id",
                                  **{"classes.toml": ('local_id = "The local user id."\n', "")})
        self.assertReferenceError(model.SpecError, "EOSGWidgetPeer has no members ['gone']",
                                  **{"classes.toml": ('local_id = "The local user id."\n', 'local_id = "The local user id."\ngone = "Gone."\n')})

    def test_interface_page_links_types_and_lists_dictionary_keys(self):
        page = self.docs["api/widgets.md"]
        self.assertIn("High-level API: [HWidgets](../heos/hwidgets.md). Classes: [EOS](./eos.md)", page)
        self.assertIn("[Result](./enums.md#result)", page)
        self.assertIn("## Dictionaries", page)
        self.assertRegex(page, r"\[Dictionary \((EOS_\w+)\)\]\(#eos_\w+\)")

    def test_manual_sdk_functions_are_listed_with_where_they_are_used(self):
        iface = dataclasses.replace(self.ifaces[0], manual=(("GetWidgetCount", "Used by [EOSGWidgetPeer]."),))
        links = render_reference.build_links(self.ifaces, self.shared, {})
        links.add("EOSGWidgetPeer", "api/eosgwidgetpeer.md")
        page = render_docs.render(iface, links)
        self.assertIn("| [EOS_Widgets_GetWidgetCount](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-widget-count) "
                      "| Used by [`EOSGWidgetPeer`](./eosgwidgetpeer.md). |", page)


class HeosCSharpTest(unittest.TestCase):
    EOS = {"EOS.Result": ("enum", "Result"), "EOS.Widgets.WidgetShape": ("enum", "Widgets.WidgetShape")}

    def _render(self, file, old, new):
        sources = _heos_sources()
        self.assertIn(old, sources[file])
        sources[file] = sources[file].replace(old, new, 1)
        return render_cs_heos.render(sources, {"hwidgets.gd": "HWidgets"}, self.EOS)

    def assertCsError(self, file, old, new, message):
        with self.assertRaises(gdscript.GdScriptError) as raised:
            self._render(file, old, new)
        self.assertIn(message, str(raised.exception))

    def test_constant_references_link_to_the_enum_value(self):
        self.assertIn('see <see cref="HWidgets.Kind.Fancy"/> and <see cref="HWidgets.MaxSize"/>', self._render("hgadget.gd", "Label shown", "Label shown")["HGadget.g.cs"])
        eos = render_cs_heos.eos_types([], {"Result": [("Success", "0"), ("TimedOut", "1")], "Shape": [("Unknown", "0")], "Kind": [("Unknown", "0")]})
        self.assertEqual((eos["EOS.TimedOut"], "EOS.Unknown" in eos), (("value", "Result.TimedOut"), False))
        self.EOS = {**self.EOS, "EOS.TimedOut": eos["EOS.TimedOut"]}
        files = self._render("hgadget.gd", "Label shown", "Fails with [constant EOS.TimedOut], see [enum EOS.Widgets.WidgetShape]")
        self.assertIn('Fails with <see cref="EOSG.Result.TimedOut"/>, see <see cref="EOSG.Widgets.WidgetShape"/>', files["HGadget.g.cs"])

    def test_deprecated_members_are_left_out(self):
        files = self._render("hgadget.gd", "func spin(", "func spin(")
        self.assertNotIn("Twirl", files["HGadget.g.cs"])
        self.assertNotIn("MaxSiz ", files["HWidgets.g.cs"])

    def test_default_that_cannot_be_written_in_csharp_must_come_last(self):
        self.assertCsError("hgadget.gd", "owner_id: String = label)", "owner_id: String = label, count: int = 2)", "must come after the others")

    def test_names_must_stay_unique_in_csharp(self):
        self.assertCsError("hgadget.gd", "var label: String", "var native: String", "native becomes Native in C#")

    def test_unknown_eos_type_fails(self):
        self.assertCsError("hgadget.gd", "-> EOS.Result:", "-> EOS.Widgets.Missing:", "EOS.Widgets.Missing has no C# type")

    def test_array_of_objects_cannot_be_an_argument(self):
        self.assertCsError("hgadget.gd", "func spin(times: int = 1)", "func spin(times: Array[HGadget])", "cannot be passed from C#")

    def test_read_only_vars_have_no_setter(self):
        files = self._render("hgadget.gd", "## Read-only. The gadget", "## Read-only. The gadget")
        self.assertIn('public HGadget? Parent => Heos.Object(Native.Get("parent"), o => new HGadget(o));', files["HGadget.g.cs"])
        self.assertIn('public static long Made => Node.Get("made").AsInt64();', files["HWidgets.g.cs"])
        files = self._render("hgadget.gd", "## Read-only. The gadget", "## The gadget")
        self.assertIn("public HGadget? Parent { get =>", files["HGadget.g.cs"])

    def test_read_only_marker_must_start_the_doc(self):
        files = self._render("hgadget.gd", "## Read-only. The gadget", "## The gadget, read-only.")
        self.assertIn("public HGadget? Parent { get =>", files["HGadget.g.cs"])

    def test_events_skip_freed_subscribers(self):
        files = self._render("hgadget.gd", "func spin(", "func spin(")
        self.assertIn('Signals.Connect(Native, "spun", value, live => Callable.From((Variant a0, Variant a1) => { if (live()) value(', files["HGadget.g.cs"])

    def test_events_with_arguments_use_named_delegates(self):
        files = self._render("hgadget.gd", "func spin(", "func spin(")
        self.assertIn("public delegate void SpunEventHandler(long times, EOSG.Widgets.WidgetShape shape);", files["HGadget.g.cs"])
        self.assertIn("public event SpunEventHandler Spun {", files["HGadget.g.cs"])
        self.assertIn("public static event Action Reset {", files["HWidgets.g.cs"])

    def test_event_delegate_name_must_be_free(self):
        self.assertCsError("hgadget.gd", "var label: String", "var spun_event_handler: String", "becomes SpunEventHandler in C#")

    def test_async_calls_watch_their_object(self):
        files = self._render("hgadget.gd", "func spin(", "func spin(")
        self.assertIn('await Heos.Await(Native, Heos.Call(Native, "find_async"', files["HGadget.g.cs"])
        self.assertIn('await Heos.Await(Node, Node.Call("make_async"', files["HWidgets.g.cs"])

    def test_init_with_required_arguments_has_no_default_constructor(self):
        files = self._render("hgadget.gd", "func _init(p_label: String)", "func _init(p_label: String = \"\")")
        self.assertIn("public HGadget() : base(Heos.New(ScriptPath)) { }", files["HGadget.g.cs"])
        self.assertNotIn("public HGadget()", (EXPECTED / "HGadget.g.cs").read_text(encoding="utf-8"))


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

    def test_platform_notification_needs_its_remove_function(self):
        self.assertSpecError("RemoveNotifyWidgetDeleted = {}\n", "", "['RemoveNotifyWidgetDeleted'] of EOS_HWidgets are neither generated")

    def test_platform_only_applies_to_notifications(self):
        self.assertSpecError("GetWidgetCount = {}", "GetWidgetCount = { platform = true }", "only applies to AddNotify functions")

    def test_deprecated_function_needs_no_skip(self):
        self.assertSpecError("name = \"Widgets\"\n", "name = \"Widgets\"\nskip = { OldThing = \"old\" }\n", "deprecated by the SDK")

    def test_skip_needs_a_reason(self):
        self.assertSpecError("name = \"Widgets\"\n", "name = \"Widgets\"\nskip = { OldThing = \"\" }\n", "skip must map each function name")

    def test_manual_needs_where_it_is_exposed(self):
        self.assertSpecError("name = \"Widgets\"\n", "name = \"Widgets\"\nmanual = [\"GetWidgetCount\"]\n", "manual must map each function name")

    def test_unknown_key(self):
        self.assertSpecError("GetWidgetCount = {}", "GetWidgetCount = { colour = 1 }", "unknown keys ['colour']")

    def test_note_must_be_one_line(self):
        self.assertSpecError("GetWidgetCount = {}", 'GetWidgetCount = { note = "" }', "note must be one non-empty line")
        self.assertSpecError("GetWidgetCount = {}", 'GetWidgetCount = { note = "a\\nb" }', "note must be one non-empty line")

    def test_note_only_applies_to_interface_functions(self):
        self.assertSpecError("GetPartCount = {}", 'GetPartCount = { note = "Counts parts." }', "note only applies to interface functions")

    def test_docs_must_name_fields(self):
        self.assertSpecError('CreateWidget = { optional = ["Name"] }', 'CreateWidget = { docs = "Makes a widget." }', "use note for the function")

    def test_optional_must_be_a_string_or_id(self):
        self.assertSpecError('CreateWidget = { optional = ["Name"] }', 'CreateWidget = { optional = ["Shape"] }', "optional 'Shape' is not")

    def test_string_buffer_without_a_derivable_length_needs_one(self):
        self.assertSpecError('GetSecret = { buffer_length = "EOS_WIDGETS_SECRET_BYTES" }', "GetSecret = {}", "add buffer_length")

    def test_buffer_length_and_key_are_derived(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "GetWidgetName")
        self.assertEqual((function.out.c_type, function.out.key), ("EOS_WIDGETS_WIDGETNAME_MAX_LENGTH", "widget_name"))

    def test_buffer_length_number_starts_a_buffer_that_grows(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "GetRoomName")
        self.assertEqual((function.out.c_type, function.out.retry, function.out.key, function.out.length_type), ("64", True, "room_name", "uint32_t"))
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "GetSecret")
        self.assertFalse(function.out.retry)

    def test_buffer_length_must_be_a_positive_size_or_a_define(self):
        for value in ("0", "true", "1.5"):
            with self.subTest(value=value):
                self.assertSpecError("GetRoomName = { buffer_length = 64 }", f"GetRoomName = {{ buffer_length = {value} }}",
                                     "buffer_length must be a positive starting size")

    def test_sized_string_buffer_hides_its_length_option(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "GetWidgetStatus")
        self.assertEqual([o.name for o in function.options], ["widget_id"])
        self.assertEqual([(o.key, o.sized_by) for o in function.outs], [("shape", None), ("reason", "OutReasonLength")])

    def test_sized_string_buffer_without_a_derivable_length_needs_one(self):
        self.assertSpecError("GetWidgetStatus = { buffer_length = 128 }", "GetWidgetStatus = {}", "add buffer_length")

    def test_flatten_only_applies_to_fills(self):
        self.assertSpecError("GetWidgetStatus = { buffer_length = 128 }", "GetWidgetStatus = { buffer_length = 128, flatten = true }",
                             "flatten must be true or false, and only applies to functions that fill a struct")

    def test_transfer_chunk_callbacks_come_from_the_options_struct(self):
        functions = {f.name: f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions}
        read, write = functions["ReadWidget"], functions["WriteWidget"]
        self.assertEqual((read.kind, read.out.wrapper, write.out.c_type), ("transfer", "EOSGWidgetTransfer", "EOS_HWidgetTransfer"))
        self.assertEqual([(c.signal, c.proceed, c.stop, c.complete) for c in read.chunks],
                         [("read_widget_data", "EOS_WRR_ContinueReading", "EOS_WRR_CancelRequest", None), ("transfer_progress", None, None, None)])
        self.assertEqual([f.name for f in read.chunks[0].fields], ["local_user_id", "filename", "is_last_chunk", "data_chunk_length_bytes", "data_chunk"])
        self.assertEqual((write.chunks[0].complete, write.chunks[0].capacity), ("EOS_WWR_CompleteRequest", "DataBufferLengthBytes"))
        self.assertEqual([(o.name, o.type) for o in write.options][-1], ("data", "upload"))
        self.assertNotIn("data", [o.name for o in read.options])
        self.assertNotIn("ReadWidgetDataCallback", [o.field for o in read.options])

    def test_transfer_takes_callback_skip(self):
        functions = self._load("WriteWidget = {}", 'WriteWidget = { callback_skip = ["Filename"] }').functions
        self.assertEqual([f.name for f in next(f for f in functions if f.name == "WriteWidget").callback], ["local_user_id"])

    def test_copy_key_comes_from_the_out_parameter(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "CopyWidgetByIndex")
        self.assertEqual(function.out.key, "widget_info")

    def test_api_version_comes_from_the_apiversion_comment(self):
        function = next(f for f in self._load("GetWidgetCount = {}", "GetWidgetCount = {}").functions if f.name == "GetWidgetCount")
        self.assertEqual(function.api_version, "EOS_WIDGETS_COUNTWIDGETS_API_LATEST")

    def test_native_fills_a_struct_field_from_cpp(self):
        function = next(f for f in self._load("GetWidgetName = {}", "GetWidgetName = {}").functions if f.name == "PlaySound")
        device = next(o for o in function.options if o.name == "device")
        self.assertEqual(device.element.native, (("PlatformData", "eosg_widgets_sound_device_data"),))
        self.assertEqual([f.name for f in device.element.fields], ["name"])

    def test_native_needs_a_void_pointer_struct_field(self):
        native = 'native = { "Device.PlatformData" = "eosg_widgets_sound_device_data" }'
        self.assertSpecError(native, 'native = { "Device.Name" = "eosg_widgets_sound_device_data" }', "is not a void* field of EOS_Widgets_SoundDevice")
        self.assertSpecError(native, 'native = { "LocalUserId" = "eosg_widgets_sound_device_data" }', "native only applies to fields of a struct option")
        self.assertSpecError(native, 'native = { "Device.PlatformData" = "sound_device_data()" }', "native must map Struct.Field names")

    def test_handle_methods_reject_struct_classes(self):
        self.assertSpecError("SetAttribute = {}", 'SetAttribute = { classes = { Attribute = "X" } }', "classes does not apply to handle methods")

    def test_handle_options_classes_carry_the_handle_name(self):
        handle = self._load("SetLabel = {}", "SetLabel = {}").handles[0]
        self.assertEqual([f.options_class for f in handle.functions],
                         ["WidgetDetailsAddPartsOptions", "WidgetDetailsGetAllPartOwnersOptions", "WidgetDetailsGetPartCountOptions",
                          "WidgetDetailsGetPartOwnerByIndexOptions", "WidgetDetailsSetAttributeOptions", "WidgetDetailsSetLabelOptions"])

    def test_handle_value_unions_take_an_explicit_type(self):
        handle = self._load("SetLabel = {}", "SetLabel = {}").handles[0]
        function = next(f for f in handle.functions if f.name == "SetAttribute")
        self.assertEqual([(p.name, p.type) for p in function.params], [("key", "string"), ("value", "variant"), ("value_type", "enum"),
                                                                       ("shape", "enum")])
        self.assertEqual(function.params[1].variant.tag_names, ("Int64", "Double", "Boolean", "String"))

    def test_interface_value_unions_keep_inferring_the_type(self):
        function = next(f for f in self._load("SetLabel = {}", "SetLabel = {}").functions if f.name == "CreateWidget")
        attribute = next(o for o in function.options if o.name == "attribute")
        self.assertEqual([f.name for f in attribute.element.fields], ["key", "value"])
        self.assertFalse(attribute.element.fields[1].variant.explicit)

    def test_handle_value_union_type_needs_a_mapped_enum(self):
        self.assertSpecError('[shared_enums]\nAttributeType = "EOS_EWidgetAttributeType"\n', "", "add EOS_EWidgetAttributeType to the shared_enums")

    def test_spec_enum_required_for_sdk_enum_fields(self):
        self.assertSpecError('enums = ["EOS_EWidgetShape"]\n', "", "add EOS_EWidgetShape to the enums list")

    def test_sample_buffers_hide_their_count_in_options_only(self):
        functions = {f.name: f for f in self._load("GetWidgetCount = {}", "GetWidgetCount = {}").functions}
        buffer = next(o for o in functions["PlaySound"].options if o.name == "buffer")
        self.assertEqual([(f.name, f.type) for f in buffer.element.fields], [("frames", "samples"), ("sample_rate", "uint32"), ("channels", "uint32")])
        self.assertEqual((buffer.element.fields[0].count, buffer.element.fields[0].channels), ("FramesCount", "Channels"))
        callback = functions["AddNotifySoundBeforePlay"].callback[0]
        self.assertEqual([(f.key, f.type) for f in callback.fields], [("frames_count", "uint32"), ("sample_rate", "uint32"), ("channels", "uint32"),
                                                                      ("frames", "samples")])

    def test_snapshot_copies_the_list_in_the_callback(self):
        function = next(f for f in self._load("GetWidgetCount = {}", "GetWidgetCount = {}").functions if f.name == "QueryPorts")
        snapshot = function.snapshot
        self.assertEqual((snapshot.key, snapshot.count, snapshot.copy, snapshot.index, snapshot.converter),
                         ("ports", "EOS_Widgets_GetPortsCount", "EOS_Widgets_CopyPortByIndex", "PortIndex", "eosg_widgets_port_to_dict_and_release"))

    def test_snapshot_only_applies_to_async_functions(self):
        self.assertSpecError("GetPortsCount = {}", 'GetPortsCount = { snapshot = { count = "GetPortsCount", copy = "CopyPortByIndex" } }',
                             "snapshot only applies to async functions")

    def test_snapshot_count_names_the_key(self):
        self.assertSpecError('count = "GetPortsCount"', 'count = "GetWidgetName"', "count must name a Get<Items>Count function")

    def test_snapshot_count_takes_no_options(self):
        self.assertSpecError('count = "GetPortsCount"', 'count = "GetWidgetCount"', "must return a count and take an Options struct with no fields")

    def test_snapshot_copy_takes_only_an_index(self):
        self.assertSpecError('copy = "CopyPortByIndex"', 'copy = "CopyWidgetByIndex"', "must copy one struct by a uint32_t index")

    def test_option_defaults_are_typed_and_read_the_local_user_at_call_time(self):
        text = SPEC.read_text(encoding="utf-8").replace('name = "Widgets"\n', 'name = "Widgets"\nconstants = { CHUNK = "EOS_WIDGETS_SECRET_BYTES" }\n', 1)
        text = text.replace("defaults = { ReadChunkLengthBytes = 4096 }", 'defaults = { ReadChunkLengthBytes = "CHUNK" }', 1)
        with tempfile.TemporaryDirectory() as tmp:
            spec = pathlib.Path(tmp) / SPEC.name
            spec.write_text(text, encoding="utf-8")
            text = render_gd.render(model.load(spec, self.sdk))
        self.assertIn("\t\tvar read_chunk_length_bytes: int = CHUNK\n", text)
        self.assertIn("\t\tvar local_user_id: String = EOS.get_local_product_user_id()\n", text)
        self.assertNotIn("EOSGRuntime", text)

    def _note(self, note):
        return self._load('note = "Fires only for widgets that change shape."', f'note = "{note}"')

    def test_note_references_are_qualified_for_the_editor_help(self):
        text = render_gd.render(self._note("Call [method get_widget_count] first, see [signal IEOS.widgets_interface_widget_deleted] and [code]x[/code]."))
        self.assertIn("## Call [method EOS.Widgets.WidgetsInterface.get_widget_count] first, see [signal IEOS.widgets_interface_widget_deleted] and [code]x[/code].", text)

    def test_note_reference_must_name_a_binding(self):
        with self.assertRaises(model.SpecError) as raised:
            render_gd.render(self._note("Call [method query_nothing] first."))
        self.assertIn("[method query_nothing] does not name a method of Widgets", str(raised.exception))

    def test_note_rejects_other_bbcode(self):
        with self.assertRaises(model.SpecError) as raised:
            render_gd.render(self._note("A [b]bold[/b] note."))
        self.assertIn("are supported in spec text", str(raised.exception))

    def test_copy_all_help_starts_with_its_summary(self):
        text = render_gd.render(self._load("GetWidgetCount = {}", "GetWidgetCount = {}"))
        start = text.index("static func copy_all_widgets(")
        doc = text[:start].rsplit("\n\n", 1)[1]
        self.assertTrue(doc.lstrip("\t").startswith("## Calls [method get_widget_count]"), doc)

    def _copy_alls(self, old="GetWidgetCount = {}", new="GetWidgetCount = {}"):
        iface = self._load(old, new)
        functions = [*iface.functions, *(f for h in iface.handles for f in h.functions)]
        return {f.short_name: f for f in functions if f.kind == "copy_all"}

    def test_copy_all_pairs_a_count_with_its_copy_by_index(self):
        copy_alls = self._copy_alls()
        self.assertEqual(sorted(copy_alls), ["copy_all_widgets", "get_all_part_owners", "get_all_tags"])
        widgets = copy_alls["copy_all_widgets"].copy_all
        self.assertEqual((widgets.count, widgets.index, widgets.fields, widgets.item, widgets.count_out),
                         ("EOS_Widgets_GetWidgetCount", "WidgetIndex", (("LocalUserId", "LocalUserId"),), "copy", False))
        self.assertEqual([o.field for o in copy_alls["copy_all_widgets"].options], ["LocalUserId"])
        self.assertEqual(copy_alls["copy_all_widgets"].options_class, "CopyAllWidgetsOptions")
        tags = copy_alls["get_all_tags"].copy_all
        self.assertEqual((tags.count_type, tags.count_out, tags.item), ("int32_t", True, "buffer"))
        self.assertEqual(copy_alls["get_all_part_owners"].options_class, "WidgetDetailsGetAllPartOwnersOptions")

    def test_copy_all_skips_snapshot_pairs(self):
        self.assertNotIn("copy_all_ports", self._copy_alls())

    def test_copy_all_can_be_turned_off(self):
        self.assertNotIn("copy_all_widgets", self._copy_alls("CopyWidgetByIndex = {}", "CopyWidgetByIndex = { copy_all = false }"))

    def test_copy_all_needs_matching_count_fields(self):
        self.assertSpecError("GetTagByIndex = {}", 'GetTagByIndex = { copy_all = { count = "GetWidgetCount", fields = { LocalUserId = "TagIndex" } } }',
                             "GetWidgetCountOptions.LocalUserId needs a field of the same type")

    def test_copy_all_count_must_be_a_count(self):
        self.assertSpecError("GetTagByIndex = {}", 'GetTagByIndex = { copy_all = { count = "GetWidgetName" } }',
                             "is not a bound Get<Items>Count function")

    def test_copy_all_only_applies_to_copies_by_index(self):
        self.assertSpecError("GetWidgetName = {}", 'GetWidgetName = { copy_all = { count = "GetWidgetCount" } }',
                             "copy_all only applies to Copy<Item>ByIndex")

    def test_copy_all_items_are_plural(self):
        self.assertEqual([model._items_name(n) for n in ("Stat", "Stats", "FileMetadata", "ExternalUserInfo", "AchievementDefinitionV2")],
                         ["stats", "stats", "file_metadata", "external_user_info", "achievement_definitions_v2"])


class FreeFunctionsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sdk = eos_sdk.load(FIXTURE)

    def _load(self, text):
        with tempfile.TemporaryDirectory() as tmp:
            spec = pathlib.Path(tmp) / "spec.toml"
            spec.write_text(text, encoding="utf-8")
            return model.load(spec, self.sdk)

    def assertSpecError(self, text, message):
        with self.assertRaises(model.SpecError) as raised:
            self._load(text)
        self.assertIn(message, str(raised.exception))

    def test_functions_without_the_interface_prefix_keep_the_eos_prefix(self):
        iface = self._load('name = "Gizmo"\nheader = "eos_gizmo.h"\n[functions]\nGetGizmoVersion = {}\n')
        function = iface.functions[0]
        self.assertEqual((function.eos_function, function.godot_name, function.kind, function.free),
                         ("EOS_GetGizmoVersion", "gizmo_interface_get_gizmo_version", "string", True))

    def test_every_header_function_needs_coverage(self):
        self.assertSpecError('name = "Gadgets"\nheader = "eos_gadgets.h"\nenums = ["EOS_EGadgetLevel"]\n[functions]\nGetVendor = {}\n',
                             "are neither generated, nor in manual, nor in skip")

    def test_header_needs_functions(self):
        self.assertSpecError('name = "Gadgets"\nheader = "eos_nothing.h"\n[functions]\n', "declares no EOS functions")

    def test_header_excludes_handles(self):
        self.assertSpecError('name = "Gadgets"\nheader = "eos_gadgets.h"\nhandle = "s_x"\n[functions]\n', "handle and handles do not apply")

    def test_null_result_needs_a_handle(self):
        self.assertSpecError('name = "Gadgets"\nheader = "eos_gadgets.h"\nenums = ["EOS_EGadgetLevel"]\n[functions]\n'
                             'GetVendor = {}\nSetLevel = { null_result = "EOS_Success" }\n', "null_result")

    def test_constants_must_be_integers_or_plain_strings(self):
        self.assertSpecError('name = "Gadgets"\nheader = "eos_gadgets.h"\nenums = ["EOS_EGadgetLevel"]\n'
                             '[constants]\nBANNER = "EOS_GADGETS_BANNER"\n[functions]\nGetVendor = {}\nSetLevel = {}\n',
                             "only integer and plain string constants are supported")

    def _flags(self, entry):
        return self._load(f'name = "Gadgets"\nheader = "eos_gadgets.h"\nenums = ["EOS_EGadgetLevel", {entry}]\n'
                          '[functions]\nGetVendor = {}\nSetLevel = {}\n')

    def test_flag_defines_become_an_enum_with_none(self):
        enum = self._flags('{ name = "GadgetFlags", flags = "EOS_GF_" }').enums[1]
        self.assertEqual((enum.name, enum.flags, enum.c_type), ("GadgetFlags", True, None))
        self.assertEqual(enum.members, (("None", 0), ("NoSound", 1), ("LowPowerUsb", 2), ("WifiOnly", 4)))

    def test_flag_defines_need_a_name(self):
        with self.assertRaises(model.SpecError) as raised:
            self._flags('{ flags = "EOS_GF_" }')
        self.assertIn("missing keys ['name']", str(raised.exception))
        with self.assertRaises(model.SpecError) as raised:
            self._flags('{ name = "gadget_flags", flags = "EOS_GF_" }')
        self.assertIn("name must be the PascalCase name of the enum", str(raised.exception))

    def test_flag_defines_must_be_single_bits(self):
        with self.assertRaises(model.SpecError) as raised:
            self._flags('{ name = "Major", flags = "EOS_GADGETS_MAJ" }')
        self.assertIn("is not a single bit", str(raised.exception))

    def test_flag_defines_need_a_match_and_known_renames(self):
        with self.assertRaises(model.SpecError) as raised:
            self._flags('{ name = "GadgetFlags", flags = "EOS_NOPE_" }')
        self.assertIn("no defines start with EOS_NOPE_", str(raised.exception))
        with self.assertRaises(model.SpecError) as raised:
            self._flags('{ name = "GadgetFlags", flags = "EOS_GF_", rename = { EOS_GF_NOPE = "Nope" } }')
        self.assertIn("are not defines starting with EOS_GF_", str(raised.exception))

    def test_constants_can_name_enum_members(self):
        iface = self._load('name = "Gadgets"\nheader = "eos_gadgets.h"\nenums = ["EOS_EGadgetLevel"]\n'
                           '[constants]\nLOUD = "EOS_GL_Loud"\n[functions]\nGetVendor = {}\nSetLevel = {}\n')
        self.assertEqual([(c.name, c.type, c.value) for c in iface.constants], [("LOUD", "int", "100")])


class SharedEnumsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sdk = eos_sdk.load(FIXTURE)

    def _load(self, text):
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "enums.toml"
            path.write_text(text, encoding="utf-8")
            return model.load_shared(path, self.sdk)

    def assertSharedError(self, text, message):
        with self.assertRaises(model.SpecError) as raised:
            self._load(text)
        self.assertIn(message, str(raised.exception))

    def test_result_members_keep_their_sub_prefix(self):
        result = self._load('enums = ["EOS_EResult"]\n').enums[0]
        self.assertEqual(result.members, (("Success", 0), ("InvalidParameters", 10), ("InvalidState", 38), ("Widgets_Broken", 1000)))

    def test_join_removes_underscores(self):
        result = self._load('enums = [{ type = "EOS_EResult", join = true }]\n').enums[0]
        self.assertEqual(result.members[-1], ("WidgetsBroken", 1000))

    def test_rename_needs_sdk_members(self):
        self.assertSharedError('enums = [{ type = "EOS_EResult", rename = { EOS_Nope = "X" } }]\n', "are not members of EOS_EResult")

    def test_join_only_applies_to_sdk_enums(self):
        self.assertSharedError('enums = [{ type = "EOS_WidgetPlatformType", defines = "EOS_WPT_", join = true }]\n', "only apply to SDK enums")

    def test_unknown_enum_fails(self):
        with self.assertRaises(eos_sdk.SdkError):
            self._load('enums = ["EOS_EMissing"]\n')

    def test_defines_need_an_integer_typedef(self):
        self.assertSharedError('enums = [{ type = "EOS_WidgetId", defines = "EOS_WPT_" }]\n', "is not an integer typedef")

    def test_defines_need_a_match(self):
        self.assertSharedError('enums = [{ type = "EOS_WidgetPlatformType", defines = "EOS_NOPE_" }]\n', "no defines start with EOS_NOPE_")

    def test_names_come_from_the_sdk_enum(self):
        enums = self._load('enums = ["EOS_EAttributeType", { type = "EOS_WidgetPlatformType", defines = "EOS_WPT_" }]\n').enums
        self.assertEqual([e.name for e in enums], ["AttributeType", "WidgetPlatformType"])

    def test_enums_must_be_a_list(self):
        self.assertSharedError('[enums]\nResult = "EOS_EResult"\n', "expected a list of SDK enums")

    def test_enum_names_must_be_unique(self):
        self.assertSharedError('enums = ["EOS_EResult", "EOS_EResult"]\n', "another enum is already named Result")

    def test_classes_are_not_a_key(self):
        self.assertSharedError('[classes.Logging]\nLogLevel = "EOS_EWidgetShape"\n', "unknown keys ['classes']")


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


class CsDocTest(unittest.TestCase):
    def resolve(self, kind, name):
        return cs_doc.see(render_cs.pascal(name)) if kind == "method" else cs_doc.code(name)

    def test_bbcode_becomes_xml_doc(self):
        text = "Call [method get_widget] with [code]a < b[/code], see [url=https://x.test/?a=1&b=2]docs[/url].[br]Done & [b]bold[/b]"
        self.assertEqual(cs_doc.inline(text, self.resolve),
                         'Call <see cref="GetWidget"/> with <c>a &lt; b</c>, see <see href="https://x.test/?a=1&amp;b=2">docs</see>.<br/>Done &amp; <b>bold</b>')

    def test_lists_and_codeblocks_become_xml_blocks(self):
        blocks = cs_doc.blocks("Keys:\n- a: one\n- b: two\n\n[codeblock]\n\tvar x := 1\n[/codeblock]", self.resolve)
        self.assertEqual(blocks, ["Keys:", '<list type="bullet"><item><description>a: one</description></item><item><description>b: two</description></item></list>',
                                  "<code>var x := 1</code>"])

    def test_summary_wraps_later_paragraphs(self):
        self.assertEqual(cs_doc.summary(["One.", "Two."], "    "), ["    /// <summary>", "    /// One.", "    /// <para>Two.</para>", "    /// </summary>"])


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

    def test_enum_name(self):
        cases = {"EOS_EEcomItemType": "EcomItemType", "EOS_ERTCAudioStatus": "RTCAudioStatus", "EOS_ENATType": "NATType",
                 "EOS_UI_EKeyCombination": "KeyCombination", "EOS_Presence_EStatus": "Status", "EOS_OnlinePlatformType": "OnlinePlatformType"}
        for name, expected in cases.items():
            self.assertEqual(naming.enum_name(name), expected)

    def test_versioned_notification_finds_its_remove_function(self):
        removes = [model.Function("RemoveNotifyAchievementsUnlocked", "remove_notify", "", "", "remove_notify_achievements_unlocked", "", (), (), None, None)]
        add = model.Function("AddNotifyAchievementsUnlockedV2", "notify", "", "", "add_notify_achievements_unlocked_v2", "", (), (), None, None)
        iface = type("Iface", (), {"functions": [*removes, add]})
        self.assertEqual(function_kinds.remove_notify(iface, add), "remove_notify_achievements_unlocked")

    def test_csharp_names_write_long_acronyms_as_words(self):
        cases = {"JoinRTCRoomOptions": "JoinRtcRoomOptions", "GetNATTypeOptions": "GetNatTypeOptions", "KWS": "Kws", "RTCAdmin": "RtcAdmin",
                 "UI": "UI", "P2P": "P2P", "AIBot": "AIBot", "IOMMU": "Iommu", "ConsoleInitCacheStorageSizeKBBelowMinimumSize": "ConsoleInitCacheStorageSizeKBBelowMinimumSize",
                 "LobbyDetailsInfo": "LobbyDetailsInfo"}
        for name, expected in cases.items():
            self.assertEqual(render_cs.dotnet(name), expected)

    def test_csharp_data_classes_print_enum_and_struct_fields_by_name(self):
        members = ['public string LobbyId => GetString("lobby_id");', 'public Lobby.Level Level => GetEnum<Lobby.Level>("level");',
                   'public Info? Info => GetStruct("info", d => new Info(d));', 'public Info[] Infos => GetStructs("infos", d => new Info(d));']
        text = "\n".join(render_cs._data_class("Thing", members))
        self.assertIn('protected override string? FieldText(string key) => key switch', text)
        self.assertIn('"level" => Level.ToString(),', text)
        self.assertIn('"info" => Info?.ToString(),', text)
        self.assertIn('"infos" => ObjectString.List(Infos),', text)
        self.assertNotIn('"lobby_id" =>', text)
        self.assertNotIn("FieldText", "\n".join(render_cs._data_class("Plain", members[:1])))

    def test_csharp_pascal(self):
        cases = {"join_rtc_room": "JoinRtcRoom", "ui_event_id": "UiEventId", "SEARCH_BUCKET_ID": "SearchBucketId", "MAJOR_VERSION": "MajorVersion",
                 "AddNotifyRTCRoomConnectionChanged": "AddNotifyRtcRoomConnectionChanged"}
        for name, expected in cases.items():
            self.assertEqual(render_cs.pascal(name), expected)

    def test_csharp_struct_fields_use_the_spec_shared_enums(self):
        sdk = eos_sdk.load(FIXTURE)
        iface = model.load(SPEC, sdk, wired=["Widgets", "Gadgets"])
        platform = model.Enum("WidgetPlatformType", "EOS_WidgetPlatformType", (), (), shared=True)
        iface = dataclasses.replace(iface, shared_enums=(*iface.shared_enums, platform))

        class Sdk:
            def struct(self, c_type):
                return types.SimpleNamespace(fields=[types.SimpleNamespace(name="Platform", type="EOS_WidgetPlatformType")])

            def resolve(self, c_type):
                return sdk.resolve(c_type)

        names = render_cs.Names(Sdk(), iface, {"WidgetPlatformType": []})
        self.assertEqual(names.enum_of("EOS_Widgets_Member", "Platform"), "WidgetPlatformType")

    def test_csharp_enum_members_must_stay_unique(self):
        with self.assertRaises(ValueError):
            render_cs._enum_lines("Kind", [("USB", "1"), ("Usb", "2")])



class EditorHelpTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        sdk = eos_sdk.load(FIXTURE)
        cls.ifaces = [model.load(spec, sdk, wired=WIRED) for spec in (SPEC, FREE_SPEC, GUARDS_SPEC)]
        cls.text = _editor_help(cls.ifaces)

    def test_bindings_point_to_their_eos_gd_method(self):
        function = next(f for f in self.ifaces[0].functions if f.args is None and not f.signal)
        self.assertIn(f'<method name="{function.godot_name}">', self.text)
        self.assertIn(f"Called by [method EOS.Widgets.WidgetsInterface.{function.short_name}], which takes", self.text)
        self.assertIn(f"[EOS.Widgets.{function.options_class}]", self.text)

    def test_notifications_document_their_signal(self):
        function = next(f for i in self.ifaces for f in i.functions if f.signal)
        self.assertIn(f'<signal name="{function.signal}">', self.text)

    def test_handles_and_merged_classes_get_a_page(self):
        self.assertIn('<class name="EOSGWidgetDetails" inherits="RefCounted">', self.text)
        self.assertIn('<class name="EOSGWidgetPeerChild" inherits="EOSGWidgetPeer">', self.text)
        self.assertIn('<method name="cancel">', self.text)

    def test_constants_have_their_value_and_enum(self):
        self.assertIn('<constant name="MODE_A" value="0" enum="Mode">Started with [method connect_to].</constant>', self.text)

    def test_autoloads_print_as_code_and_markup_is_escaped(self):
        text = _editor_help(self.ifaces, '[IEOS]\nsource = "x"\ndescription = "Use [HWidgets] or [method HWidgets.spin_async] & <EOS>."\n')
        self.assertIn("Use [code]HWidgets[/code] or [code]HWidgets.spin_async()[/code] &amp; &lt;EOS&gt;.", text)

    def test_long_help_is_split_into_short_raw_strings(self):
        help = render_editor_help.ClassHelp("IEOS", "Object", "x")
        help.methods = {f"m{i}": "word " * 200 for i in range(100)}
        chunks = render_editor_help._chunks(render_editor_help._xml(help, set()))
        self.assertGreater(len(chunks), 1)
        self.assertTrue(all(len("\n".join(c).encode("utf-8")) <= render_editor_help.CHUNK_BYTES for c in chunks))


if __name__ == "__main__":
    unittest.main()
