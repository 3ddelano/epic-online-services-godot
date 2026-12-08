import function_kinds
import render_editor_help
from cpp import (INDENT, MARKER, USER_ID_C_TYPES, Ctx, _id_value, _indent, _item_lines, _struct_array_lines, explicit_tags, snake_var,
                 stale_handle_message)
from function_kinds import cpp_guard, fail_null, payload_name
from kinds import kind as option_kind


def _file(lines):
    return "\n".join([MARKER, *lines]) + "\n"


def _union_assignments(option):
    lines = []
    for i, (tag_value, member, kind) in enumerate(option.union):
        lines.append(f"{'} else ' if i else ''}if (options.{option.tag} == {tag_value}) {{")
        lines.append(f"{INDENT}options.{option.field}.{member} = {_id_value(kind, option.name)};")
    return [*lines, "}"]


def _register_notifications(iface, functions):
    lines = [f"void IEOS::{iface.godot_prefix}_register_notifications() {{", f"{INDENT}if ({iface.handle} == nullptr) {{",
             f"{INDENT * 2}return;", f"{INDENT}}}", ""]
    lines += [f'{INDENT}_keep_platform_notification("{f.signal}", {f.godot_name}(Ref<RefCounted>()));' for f in functions]
    return [*lines, "}"]


def _notification_payloads(iface, functions):
    lines = [f"Variant IEOS::{iface.godot_prefix}_notification_payload(const String &p_signal) {{"]
    for f in functions:
        lines += [f'{INDENT}if (p_signal == "{f.signal}") {{', f"{INDENT * 2}{f.callback_info} data;", f"{INDENT * 2}memset(&data, 0, sizeof(data));",
                  f"{INDENT * 2}return {payload_name(f)}(&data);", f"{INDENT}}}"]
    return [*lines, f"{INDENT}return Variant();", "}"]


def _declaration(function):
    kind = function_kinds.of(function)
    return f"{kind.cpp_return_type(function)} {function.godot_name}({kind.cpp_params(function)});"


def _function(ctx, function):
    kind = function_kinds.of(function)
    body = kind.cpp_args_body(ctx, function) if function.args is not None else _options_body(ctx, function, kind)
    signature = f"{kind.cpp_return_type(function)} {ctx.cls}::{function.godot_name}({kind.cpp_params(function, 'p_')}) {{"
    return [signature, *_indent(body), "}"]


def _options_body(ctx, function, kind):
    locals_ = [line for option in function.options for line in option_kind(option.type).locals(ctx, option, function)]
    locals_ += [f"CharString {a.name} = p_{a.name}.utf8();" for a in function.extra_args if a.type in (*USER_ID_C_TYPES, "string")]
    setups = [setup for option in function.options if (setup := option_kind(option.type).setup(ctx, option, function))]
    body = [fail_null(function, "p_options", "options is null.")] if function.options else []
    body += [cpp_guard(ctx, function), *locals_]
    for setup in setups:
        body += ["", *setup]
    if locals_ or setups:
        body.append("")
    body += [
        f"{function.options_struct} options;",
        "memset(&options, 0, sizeof(options));",
        f"options.ApiVersion = {function.api_version};",
        *[line for option in function.options if option.field not in explicit_tags(function.options)
          for line in option_kind(option.type).assign(ctx, option, function)],
        *[line for option in function.options if option.type == "union" for line in _union_assignments(option)],
        *kind.cpp_returns(ctx, function),
    ]
    return body


def _converter_body(struct):
    v = struct.var
    body = [f"if ({v} == nullptr) {{", f"{INDENT}return Variant();", "}", "Dictionary ret;"]
    for field in struct.fields:
        if field.type != "array":
            body += _item_lines("ret", (field,), f"{v}->", "i")
            continue
        body += _struct_array_lines("ret", field.key, f"{field.item}_dict", f"{v}->{field.count}", f"{v}->{field.field}", field.fields)
    return body


def _converter(iface, struct):
    v, body = struct.var, _converter_body(struct)
    blocks = []
    if struct.plain:
        blocks.append([f"static Variant {struct.converter}(const {struct.c_type} *{v}) {{", *_indent([*body, "return ret;"]), "}"])
    if struct.release and struct.plain:
        release = [f"Variant ret = {struct.converter}({v});", f"if ({v} != nullptr) {{", f"{INDENT}{struct.c_type}_Release({v});", "}", "return ret;"]
        blocks.append([f"static Variant {struct.release_converter}({struct.c_type} *{v}) {{", *_indent(release), "}"])
    elif struct.release:
        body += [f"{struct.c_type}_Release({v});", "return ret;"]
        blocks.append([f"static Variant {struct.release_converter}({struct.c_type} *{v}) {{", *_indent(body), "}"])
    return _blocks(blocks)


def _wrapper_converter(out):
    v = f"p_{snake_var(out.wrapper)}"
    return [f"static Variant {out.converter}({out.c_type} {v}) {{", f"{INDENT}EOSG_EOS_HANDLE_TO_WRAPPER({v}, {out.wrapper});", "}"]


def _blocks(blocks):
    lines = []
    for block in blocks:
        if lines:
            lines.append("")
        lines += block
    return lines


def _handle_header(handle):
    cls = handle.wrapper
    lifetime = [
        f"~{cls}() {{",
        f"{INDENT}if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {{",
        f"{INDENT * 2}{handle.release}(m_internal);",
        f"{INDENT}}}",
        "}",
        "",
        f"void set_internal({handle.c_type} p_internal) {{",
        f"{INDENT}m_internal = p_internal;",
        f"{INDENT}m_platform_generation = eosg_current_platform_generation();",
        "}",
        "",
        f"{handle.c_type} get_internal() const {{",
        f"{INDENT}return eosg_is_current_platform(m_platform_generation) ? m_internal : nullptr;",
        "}",
    ]
    includes = sorted({line for f in handle.functions for line in function_kinds.of(f).cpp_includes(f)})
    return _file([
        "#pragma once",
        f'#include "{handle.header}"',
        '#include "eosg_platform_generation.h"',
        *includes,
        '#include "godot_cpp/classes/ref_counted.hpp"',
        "",
        "namespace godot {",
        "",
        f"class {cls} : public RefCounted {{",
        f"{INDENT}GDCLASS({cls}, RefCounted)",
        "",
        f"{INDENT}{handle.c_type} m_internal = nullptr;",
        f"{INDENT}uint64_t m_platform_generation = 0;",
        "",
        "protected:",
        f"{INDENT}static void _bind_methods();",
        "",
        "public:",
        *_indent([_declaration(f) for f in handle.functions]),
        "",
        *_indent(lifetime),
        "};",
        "",
        "}",
    ])


def _handle_source(iface, handle):
    cls = handle.wrapper
    ctx = Ctx("m_internal", cls, iface.anticheat_handles, flat=True)
    binds = []
    for f in handle.functions:
        names = ", ".join(f'"{n}"' for n in [f.godot_name, *function_kinds.of(f).cpp_param_names(f)])
        default = ", DEFVAL(Variant())" if f.args is None and not f.options else ""
        binds.append(f"ClassDB::bind_method(D_METHOD({names}), &{cls}::{f.godot_name}{default});")
    return _file([
        '#include "utils.h"',
        "",
        "using namespace godot;",
        "",
        f"void {cls}::_bind_methods() {{",
        *_indent(binds),
        "}",
        "",
        *_blocks(_function(ctx, f) for f in handle.functions),
    ])


def _transfer_header(transfer):
    cls, handle = transfer.wrapper, transfer.c_type
    return _file([
        "#pragma once",
        f'#include "{transfer.header}"',
        '#include "eosg_file_transfer_request.h"',
        '#include "eosg_platform_generation.h"',
        "",
        "namespace godot {",
        "",
        f"class {cls} : public EOSGFileTransferRequest {{",
        f"{INDENT}GDCLASS({cls}, EOSGFileTransferRequest)",
        "",
        f"{INDENT}{handle} m_internal = nullptr;",
        f"{INDENT}uint64_t m_platform_generation = 0;",
        "",
        "protected:",
        f"{INDENT}static void _bind_methods();",
        "",
        "public:",
        *_indent([
            "int cancel_request() override;",
            "int get_file_request_state() override;",
            "Dictionary get_filename() override;",
            "",
            f"~{cls}() {{",
            f"{INDENT}if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {{",
            f"{INDENT * 2}{transfer.eos_prefix}_Release(m_internal);",
            f"{INDENT}}}",
            "}",
            "",
            f"void set_internal({handle} p_internal) {{",
            f"{INDENT}m_internal = p_internal;",
            f"{INDENT}m_platform_generation = eosg_current_platform_generation();",
            "}",
            "",
            f"{handle} get_internal() const {{",
            f"{INDENT}return eosg_is_current_platform(m_platform_generation) ? m_internal : nullptr;",
            "}",
        ]),
        "};",
        "",
        "}",
    ])


def _transfer_source(transfer):
    cls, prefix = transfer.wrapper, transfer.eos_prefix
    stale = stale_handle_message(cls)
    state = "static_cast<int>(EOS_EResult::EOS_InvalidState)"
    return _file([
        '#include "utils.h"',
        "",
        "using namespace godot;",
        "",
        f"void {cls}::_bind_methods() {{",
        *_indent([f'ClassDB::bind_method(D_METHOD("{name}"), &{cls}::{name});' for name in ("cancel_request", "get_file_request_state", "get_filename")]),
        "}",
        "",
        f"int {cls}::cancel_request() {{",
        f'{INDENT}ERR_FAIL_NULL_V_MSG(get_internal(), {state}, "{stale}");',
        f"{INDENT}return static_cast<int>({prefix}_CancelRequest(m_internal));",
        "}",
        "",
        f"int {cls}::get_file_request_state() {{",
        f'{INDENT}ERR_FAIL_NULL_V_MSG(get_internal(), {state}, "{stale}");',
        f"{INDENT}return static_cast<int>({prefix}_GetFileRequestState(m_internal));",
        "}",
        "",
        f"Dictionary {cls}::get_filename() {{",
        f'{INDENT}ERR_FAIL_NULL_V_MSG(get_internal(), eosg_invalid_state_result(), "{stale}");',
        f"{INDENT}char out_buffer[{transfer.filename_length} + 1] = {{}};",
        f"{INDENT}int32_t out_length = 0;",
        f"{INDENT}EOS_EResult result = {prefix}_GetFilename(m_internal, sizeof(out_buffer), out_buffer, &out_length);",
        f"{INDENT}Dictionary ret;",
        f'{INDENT}ret["result_code"] = static_cast<int>(result);',
        f'{INDENT}ret["filename"] = eosg_get_string(out_buffer);',
        f"{INDENT}return ret;",
        "}",
    ])


def _ieos_bind(function):
    names = ", ".join(f'"{n}"' for n in [function.godot_name, *function_kinds.of(function).cpp_param_names(function)])
    return f"ClassDB::bind_method(D_METHOD({names}), &IEOS::{function.godot_name});"


def render(iface, out_dir):
    prefix = iface.godot_prefix
    ctx = Ctx(iface.handle, anticheat_handles=iface.anticheat_handles, interface=iface.name)
    lifetime = [f for f in iface.functions if f.platform]
    notifications = [f for f in iface.functions if f.signal]
    blocks = [block for f in iface.functions for block in (*function_kinds.of(f).cpp_helpers(f), _function(ctx, f))]
    blocks += [_register_notifications(iface, lifetime)] if lifetime else []
    blocks += [_notification_payloads(iface, notifications)] if notifications else []
    paths = any(o.type == "string" and o.path for f in iface.functions for o in f.options or ())
    includes = ['#include "godot_cpp/classes/project_settings.hpp"'] if paths else []
    source = [*includes, '#include "ieos.h"', "", "using namespace godot;", "", *_blocks(blocks)]
    declarations = [_declaration(f) for f in iface.functions] + ([f"void {prefix}_register_notifications();"] if lifetime else [])
    declarations += [line for f in iface.functions for line in function_kinds.of(f).cpp_helper_declarations(f)]
    declarations += [f"Variant {prefix}_notification_payload(const String &p_signal);"] if notifications else []
    files = {
        out_dir / f"{prefix}.cpp": _file(source),
        out_dir / f"{prefix}_methods.h": _file(declarations),
        out_dir / f"{prefix}_bind_methods.h": _file([_ieos_bind(f) for f in iface.functions]),
        out_dir / f"{prefix}_bind_signals.h": _file([f"IEOS_BIND_SIGNAL({s});" for s in iface.signal_names]),
        out_dir / f"{prefix}_utils.h": _file(_blocks([*(_converter(iface, s) for s in iface.structs), *(_wrapper_converter(o) for o in iface.wrappers)])),
    }
    for handle in iface.handles:
        files[out_dir / f"eosg_{handle.snake_name}.h"] = _handle_header(handle)
        files[out_dir / f"eosg_{handle.snake_name}.cpp"] = _handle_source(iface, handle)
    for transfer in iface.transfers:
        files[out_dir / f"eosg_{transfer.snake_name}.h"] = _transfer_header(transfer)
        files[out_dir / f"eosg_{transfer.snake_name}.cpp"] = _transfer_source(transfer)
    return files


def render_handles(ifaces, out_dir):
    handles = sorted((h for iface in ifaces for h in iface.handles), key=lambda h: h.wrapper)
    transfers = sorted((t for iface in ifaces for t in iface.transfers), key=lambda t: t.wrapper)
    return {
        out_dir / "handles.h": _file(["#pragma once", *[f'#include "gen/eosg_{h.snake_name}.h"' for h in handles]]),
        out_dir / "transfer_requests.h": _file(["#pragma once", *[f'#include "gen/eosg_{t.snake_name}.h"' for t in transfers]]),
        out_dir / "register_handles.h": _file([f"ClassDB::register_class<godot::{c.wrapper}>();" for c in [*handles, *transfers]]),
    }


def _wiring_order(ifaces):
    by_type = {f"EOS_H{i.name}": i for i in ifaces}
    ordered, seen = [], set()

    def visit(iface):
        if iface.name in seen or not iface.getter:
            return
        seen.add(iface.name)
        parent = by_type.get(iface.parent)
        if parent:
            visit(parent)
        ordered.append(iface)

    for iface in sorted(ifaces, key=lambda i: i.godot_prefix):
        visit(iface)
    return ordered


def render_wiring(ifaces, out_dir):
    handles = {"EOS_HPlatform": "s_platformInterface", **{f"EOS_H{i.name}": i.handle for i in ifaces}}
    wired = _wiring_order(ifaces)
    acquire = []
    for iface in wired:
        acquire.append(f"{INDENT}{iface.handle} = {iface.getter}({handles[iface.parent]});")
        if any(f.platform for f in iface.functions):
            acquire.append(f"{INDENT}{iface.godot_prefix}_register_notifications();")
    release = [f"{INDENT}{iface.handle} = nullptr;" for iface in reversed(wired)]
    availability = [f'{INDENT}availability["{iface.name}"] = {iface.handle} != nullptr;'
                    for iface in sorted(wired, key=lambda i: i.name)]
    by_prefix = sorted(ifaces, key=lambda i: i.godot_prefix)
    payloads = []
    for iface in (i for i in by_prefix if any(f.signal for f in i.functions)):
        payloads += [f'{INDENT}if (p_signal.begins_with("{iface.godot_prefix}_")) {{', f"{INDENT * 2}return {iface.godot_prefix}_notification_payload(p_signal);",
                     f"{INDENT}}}"]
    return {
        out_dir / "interface_sdk_includes.h": _file(["#pragma once", *sorted({f'#include "{i.header}"' for i in ifaces})]),
        out_dir / "interface_members.h": _file([
            *[f"EOS_H{i.name} {i.handle} = nullptr;" for i in sorted(wired, key=lambda i: i.handle)],
            "",
            "void _acquire_interfaces();",
            "void _release_interfaces();",
            "Dictionary _interface_availability() const;",
            "Variant _notification_payload(const String &p_signal);",
        ]),
        out_dir / "interface_methods.h": _file([f'#include "gen/{i.godot_prefix}_methods.h"' for i in by_prefix]),
        out_dir / "interface_bind_methods.h": _file([*(f'#include "gen/{i.godot_prefix}_bind_methods.h"' for i in by_prefix),
                                                     'ClassDB::bind_method(D_METHOD("_notification_payload", "signal"), &IEOS::_notification_payload);']),
        out_dir / "interface_bind_signals.h": _file([f'#include "gen/{i.godot_prefix}_bind_signals.h"' for i in by_prefix]),
        out_dir / "interface_utils.h": _file([f'#include "gen/{i.godot_prefix}_utils.h"' for i in by_prefix]),
        out_dir / "interface_wiring.cpp": _file(['#include "ieos.h"', "", "using namespace godot;", "",
                                           "void IEOS::_acquire_interfaces() {", *acquire, "}", "",
                                           "void IEOS::_release_interfaces() {", *release, "}", "",
                                           "Dictionary IEOS::_interface_availability() const {",
                                           f"{INDENT}Dictionary availability;", *availability,
                                           f"{INDENT}return availability;", "}", "",
                                           "Variant IEOS::_notification_payload(const String &p_signal) {", *payloads,
                                           f"{INDENT}return Variant();", "}"]),
    }


UNITY_FILES = 4


def render_unity(files, out_dir, count=UNITY_FILES, unsized=()):
    sources = sorted((path.name, len(text)) for path, text in files.items() if path.suffix == ".cpp")
    total = sum(size for _, size in sources)
    groups, done = [[]], 0
    for name, size in sources:
        if groups[-1] and len(groups) < count and done + size / 2 > total * len(groups) / count:
            groups.append([])
        groups[-1].append(name)
        done += size
    groups[-1] = sorted([*groups[-1], *(path.name for path in unsized)])
    return {out_dir / f"unity_{i}.cpp": _file([f'#include "gen/{name}"' for name in names]) for i, names in enumerate(groups, 1) if names}


def emit(sdk, ifaces, repo, shared):
    out_dir = repo / "src" / "gen"
    files = {}
    for iface in ifaces:
        files.update(render(iface, out_dir))
    files.update(render_handles(ifaces, out_dir))
    files.update(render_wiring(ifaces, out_dir))
    editor_help = render_editor_help.emit(sdk, ifaces, repo, shared)
    files.update(render_unity(files, out_dir, unsized=editor_help))
    files.update(editor_help)
    return files
