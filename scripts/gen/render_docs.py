from model import ElementField
from naming import epic_slug, snake
from render_cs import Names, _notify_name, _result_name, pascal, wrapper_name
from render_gd import GD_DEFAULTS, GD_TYPES, notify_doc, return_type

DOCS_DIR = ("docs", "docs", "api")
EPIC = "https://dev.epicgames.com/docs/api-ref"
SHARED_PAGE = "enums.md"
RESULT_KINDS = ("copy", "fill", "get", "buffer", "handle", "id_result", "bytes_out")


def _epic(c_name, kind):
    return f"[{c_name}]({EPIC}/{kind}/{epic_slug(c_name)})"


def _code(text):
    return f"`{text}`"


def _option_type(option):
    if option.struct_class:
        return option.struct_class
    if option.type == "handle":
        return option.wrapper
    if option.enum:
        return option.enum.name
    return GD_TYPES.get(option.type, "Variant")


def _option_note(option):
    notes = []
    if option.default in ("local_user",):
        notes.append("defaults to the local user")
    if option.default_constant is not None and option.default != "local_user":
        notes.append(f"defaults to {option.default_constant}")
    if option.optional:
        notes.append("optional")
    return ", ".join(notes)


def _method_link(name):
    return _code(f"{name}()") if "." in name else f"[{_code(name + '()')}](#{name})"


def _note(function):
    return [function.note, ""] if function.note else []


def _callback_type(field):
    if field.type == "handle":
        return field.handle.wrapper
    if field.type == "anticheat_handle":
        return "String"
    if field.type == "echo":
        return "Dictionary"
    if field.type == "enum":
        return "int"
    return GD_TYPES.get(field.type, "Variant")


def _table(headers, rows):
    if not rows:
        return []
    lines = [f"| {' | '.join(headers)} |", f"| {' | '.join('---' for _ in headers)} |"]
    lines += [f"| {' | '.join(str(c) for c in row)} |" for row in rows]
    return [*lines, ""]


def _result_rows(function):
    if function.kind in ("async", "notify", "transfer"):
        rows = [[_code("result_code"), "Result"]] if function.callback_result else []
        rows += [[_code(f.name), _callback_type(f)] for f in function.callback]
        return rows + ([[_code(function.snapshot.key), f"Array of Dictionary ({function.snapshot.struct})"]] if function.snapshot else [])
    outs = function.outs or ((function.out,) if function.out else ())
    rows = [[_code("result_code"), "Result"]]
    if function.flatten:
        return rows + [[_code(key), "int" if kind == "enum" else GD_TYPES.get(kind, "Variant")] for key, kind in function.flatten]
    for out in outs:
        if out.wrapper:
            rows.append([_code(out.key), out.wrapper])
        elif out.struct:
            rows.append([_code(out.key), f"Dictionary ({out.struct})"])
        elif out.enum:
            rows.append([_code(out.key), out.enum.name])
        elif out.c_type == "EOS_Bool":
            rows.append([_code(out.key), "bool"])
        elif function.kind in ("buffer", "id_result") or out.sized_by or out.c_type in ("EOS_ProductUserId", "EOS_EpicAccountId"):
            rows.append([_code(out.key), "String"])
        elif function.kind == "bytes_out":
            rows.append([_code(out.key), "PackedByteArray" if out is outs[0] else "int"])
        else:
            rows.append([_code(out.key), "int"])
    return rows


def _gd_signature(iface, function):
    result = return_type(function)
    if function.kind == "remove_notify":
        return f"{function.short_name}(notification_id: int) -> void"
    if function.args is not None:
        params = [f"{a.name}: {a.enum.name if a.enum else GD_TYPES[a.type]}" + (f" = {GD_DEFAULTS[a.type]}" if a.default else "") for a in function.args]
    else:
        default = not function.options and all(a.default for a in function.extra_args)
        params = [f"options: {function.options_class}" + (" = new()" if default else "")]
        params += [f"{a.name}: {GD_TYPES[a.type]}" for a in function.extra_args]
    return f"{function.short_name}({', '.join(params)}) -> {result}"


def _copy_all(function, method):
    if not function.copy_all:
        return []
    copy_all = function.copy_all
    item = {"copy": f"Dictionary ({function.out.struct})", "handle": function.out.wrapper}.get(copy_all.item, "String")
    return [f"Calls {_code(method(copy_all.count_short))}, then {_code(method(copy_all.item_short))} for each index, and returns every item, "
            f"each a {item}. An item the SDK fails to copy is left out with a warning.", ""]


def _cs_copy_all(iface, function):
    if function.copy_all.item == "copy":
        names = Names(None, iface, {})
        return f"{names.struct_class(names.structs[function.out.struct])}[]"
    if function.copy_all.item == "handle":
        return f"{wrapper_name(function.out.wrapper)}[]"
    return "string[]"


def _cs_return(iface, function, result_cls):
    kind = function.return_kind
    if kind == "copy_all":
        return _cs_copy_all(iface, function)
    if kind == "async":
        return f"Request<{result_cls}>"
    if kind == "transfer":
        return f"FileTransferRequest<{result_cls}>"
    if kind in RESULT_KINDS:
        return result_cls
    return {"result": "Result", "count": "long", "notify": "long", "id": "string", "string": "string", "bool": "bool"}.get(kind, "void")


def _function(iface, function):
    lines = [f"### {function.short_name}", "", f"```gdscript\nEOS.{iface.name}.{iface.gd_interface_class}.{_gd_signature(iface, function)}\n```", ""]
    result_cls = _notify_name(function) if function.kind == "notify" else _result_name(function)
    lines += [f"C#: {_code(f'{iface.name}.{iface.gd_interface_class}.{pascal(function.short_name)}')} returns {_code(_cs_return(iface, function, result_cls))}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_note(function), *_copy_all(function, lambda name: name)]
    if function.kind == "notify":
        for line in notify_doc(iface, function, lambda name: f"[{_code(name)}](#{name})", _method_link, _code):
            lines += [line, ""]
    if function.kind == "remove_notify" or function.args is not None:
        return lines
    rows = [[_code(o.name), _option_type(o), _option_note(o)] for o in function.options]
    if rows:
        lines += [f"Options: {_code(function.options_class)} ({_epic(function.options_struct, 'structs')})", ""]
        lines += _table(["Field", "Type", "Notes"], rows)
    for chunk in function.chunks:
        lines += [f"Emits {_code(chunk.signal)} on the request:", ""] + _table(["Key", "Type"], [[_code(f.name), _callback_type(f)] for f in chunk.fields])
    if function.kind in ("async", "transfer"):
        lines += ["Completes with:", ""] + _table(["Key", "Type"], _result_rows(function))
    elif function.return_kind in RESULT_KINDS:
        lines += ["Returns:", ""] + _table(["Key", "Type"], _result_rows(function))
    return lines


def _notification(iface, function):
    event = pascal(function.name.removeprefix("AddNotify"))
    lines = [f"### {function.signal}", "", f"Signal on `IEOS`. C#: event {_code(f'{iface.name}.{iface.gd_interface_class}.{event}')}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_note(function)]
    if function.platform:
        lines += [f"Subscribed when the platform is created, so connect to it without calling {_code(function.short_name + '()')}, which would make it fire "
                  f"twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()[\"{function.signal}\"]`.", ""]
    return lines + _table(["Key", "Type"], _result_rows(function))


def _field_type(field):
    if isinstance(field, ElementField):
        return field.enum.name if field.enum else GD_TYPES.get(field.type, "Variant")
    if field.shape == "map":
        return "Dictionary"
    return _option_type(field)


def _field_note(field):
    notes = [] if isinstance(field, ElementField) else [_option_note(field)]
    if field.type == "variant" and field.variant.explicit:
        notes.append(f"matching {_code(snake(field.variant.tag))}")
    return ", ".join(n for n in notes if n)


def _handle_method(iface, handle, function):
    result = return_type(function)
    if function.args is not None:
        params = ", ".join(f"{a.name}: {a.enum.name if a.enum else GD_TYPES[a.type]}" for a in function.args)
    else:
        params = f"options: EOS.{iface.name}.{function.options_class}" + ("" if function.options else " = null")
    lines = [f"### {handle.wrapper}.{function.godot_name}", "", f"```gdscript\n{function.godot_name}({params}) -> {result}\n```", ""]
    result_cls = _result_name(function, wrapper_name(handle.wrapper))
    lines += [f"C#: {_code(f'{wrapper_name(handle.wrapper)}.{pascal(function.godot_name)}')} returns {_code(_cs_return(iface, function, result_cls))}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_copy_all(function, lambda name: f"{handle.wrapper}.{name}")]
    if function.args is not None:
        return lines
    rows = [[_code(f.name), _field_type(f), _field_note(f)] for f in function.params]
    if rows:
        lines += [f"Options: {_code(function.options_class)} ({_epic(function.options_struct, 'structs')})", ""]
        lines += _table(["Field", "Type", "Notes"], rows)
    if function.kind == "async":
        lines += ["Completes with:", ""] + _table(["Key", "Type"], _result_rows(function))
    elif function.return_kind in RESULT_KINDS:
        lines += ["Returns:", ""] + _table(["Key", "Type"], _result_rows(function))
    return lines


def _handle(iface, handle):
    lines = [f"## {handle.wrapper}", "", f"C#: {_code(wrapper_name(handle.wrapper))}. Released with {_epic(handle.release, 'functions')}.", ""]
    for function in handle.functions:
        lines += _handle_method(iface, handle, function)
    return lines


def _enum(enum):
    if enum.flags:
        sdk = f"bit flags, the {_code(enum.defines + '*')} defines"
    elif enum.defines:
        sdk = f"{_code(enum.c_type)} and the {_code(enum.defines + '*')} defines"
    else:
        sdk = _epic(enum.c_type, "enums")
    return [f"### {enum.name}", "", f"SDK: {sdk}", "", *_table(["Name", "Value"], [[_code(n), v] for n, v in enum.members])]


def render_shared(shared):
    lines = ["---", "title: Shared enums", "---", "", "# Shared enums", ""]
    lines += ["Enums used by several interfaces, generated from `scripts/gen/enums.toml`. "
              "SDK enums link to Epic's API reference.", ""]
    lines += ["## Top level", "", "GDScript: `EOS.<Enum>`. C#: `EOSG.<Enum>`.", ""]
    for enum in shared.enums:
        lines += _enum(enum)
    return "\n".join(lines).rstrip("\n") + "\n"


def render(iface):
    lines = ["---", f"title: {iface.name}", "---", "", f"# {iface.name}", ""]
    lines += [f"GDScript: `EOS.{iface.name}`. C#: `EOSG.{iface.name}`. Generated from `scripts/gen/specs`. "
              "Each entry links to Epic's API reference for what the call does.", ""]
    enums = [e for e in iface.enums if not e.shared]
    if enums:
        lines += ["## Enums", ""]
        for enum in enums:
            lines += _enum(enum)
    if iface.constants:
        lines += ["## Constants", ""]
        lines += _table(["Name", "Type", "Value"], [[_code(c.name), c.type, _code(c.value)] for c in iface.constants])
    functions = sorted(iface.functions, key=lambda f: f.short_name)
    if functions:
        lines += ["## Functions", ""]
        for function in functions:
            lines += _function(iface, function)
    notifications = sorted((f for f in iface.functions if f.kind == "notify"), key=lambda f: f.signal)
    if notifications:
        lines += ["## Notifications", ""]
        for function in notifications:
            lines += _notification(iface, function)
    for handle in iface.handles:
        lines += _handle(iface, handle)
    return "\n".join(lines).rstrip("\n") + "\n"


def render_index(ifaces):
    lines = ["---", "title: Low-level API reference", "---", "", "# Low-level API reference", "",
             "Every generated binding under `EOS.*`, by interface. Hand-written calls (platform creation and a few others) are "
             "documented in the topics and in `eos.gd`. For what each call does in the SDK, follow the links to Epic's API reference. "
             "For the `H*` autoloads and classes, see the [high-level API reference](./heos-reference.md).", ""]
    lines += [f"- [{i.name}](./api/{i.name.lower()}.md)" for i in sorted(ifaces, key=lambda i: i.name)]
    lines.append(f"- [Shared enums](./api/{SHARED_PAGE})")
    return "\n".join(lines) + "\n"


def emit(sdk, ifaces, repo, shared):
    out_dir = repo.joinpath(*DOCS_DIR)
    files = {out_dir.parent / "api-reference.md": render_index(ifaces), out_dir / SHARED_PAGE: render_shared(shared)}
    for iface in ifaces:
        files[out_dir / f"{iface.name.lower()}.md"] = render(iface)
    return files
