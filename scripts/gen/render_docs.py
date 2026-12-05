import re

import gdscript
import render_heos
from links import Links, slug
from model import ElementField, option_array_type
from naming import epic_slug, snake
from render_cs import Names, _notify_name, _result_name, class_name, dotnet, pascal, wrapper_name
from render_gd import GD_DEFAULTS, GD_TYPES, RESULT_KINDS, callback_type, check_spec_text, notify_doc, result_rows, return_type, spec_text

DOCS_DIR = ("docs", "docs", "api")
API_DIR = "api"
EPIC = "https://dev.epicgames.com/docs/api-ref"
SHARED_PAGE = "enums.md"
SHARED_PATH = f"{API_DIR}/{SHARED_PAGE}"
STRUCT_TYPE = re.compile(r"(Array of )?Dictionary \((\w+)\)")
ARRAY_OF_DICTIONARIES = "Array of Dictionary"
FIELD_TYPES = {"string_array": "Array of String", "uint32_array": "Array of int", "product_user_id_array": "Array of String"}


def page_path(iface):
    return f"{API_DIR}/{iface.name.lower()}.md"


def _epic(c_name, kind):
    return f"[{c_name}]({EPIC}/{kind}/{epic_slug(c_name)})"


def _code(text):
    return f"`{text}`"


def _escape(text):
    return text.replace("[", "\\[").replace("]", "\\]")


def _method_link(name):
    return _code(f"{name}()") if "." in name else f"[{_code(name + '()')}](#{name})"


def _markdown_ref(kind, name):
    if kind == "method":
        return _method_link(name)
    if kind == "signal":
        name = name.removeprefix("IEOS.")
        return f"[{_code(name)}](#{name})"
    return _code(name)


def _note(iface, function):
    if not function.note:
        return []
    check_spec_text(iface, function, function.note, f"{iface.name}.{function.name}")
    return [spec_text(function.note, _markdown_ref), ""]


def _table(headers, rows):
    if not rows:
        return []
    lines = [f"| {' | '.join(headers)} |", f"| {' | '.join('---' for _ in headers)} |"]
    lines += [f"| {' | '.join(str(c) for c in row)} |" for row in rows]
    return [*lines, ""]


def add_links(links, iface):
    path = page_path(iface)
    prefix = f"EOS.{iface.name}"
    links.add(prefix, path)
    links.add(f"{prefix}.{iface.gd_interface_class}", path, "functions")
    for enum in iface.enums:
        if not enum.shared:
            links.add(f"{prefix}.{enum.name}", path, slug(enum.name))
            for member, _ in enum.members:
                links.add_constant(prefix, member, path, slug(enum.name), enum.name)
    for constant in iface.constants:
        links.add_constant(prefix, constant.name, path, "constants")
    for function in iface.functions:
        links.add(f"{prefix}.{iface.gd_interface_class}.{function.short_name}", path, function.short_name)
        if function.args is None and function.kind != "remove_notify":
            links.add(f"{prefix}.{function.options_class}", path, function.short_name)
        if function.kind == "notify":
            links.add(f"IEOS.{function.signal}", path, function.signal)
    for name, _ in iface.manual_functions:
        links.add(f"{prefix}.{iface.gd_interface_class}.{name}", path, name)
    for name in [n for n, _ in iface.struct_classes] + [c.class_name for c in _manual_classes(iface)]:
        links.add(f"{prefix}.{name}", path, slug(name))
    for handle in iface.handles:
        links.add(handle.wrapper, path, slug(handle.wrapper))
        for function in handle.functions:
            links.add(f"{handle.wrapper}.{function.godot_name}", path, slug(f"{handle.wrapper}.{function.godot_name}"))
            if function.args is None:
                links.add(f"{prefix}.{function.options_class}", path, slug(f"{handle.wrapper}.{function.godot_name}"))


def add_shared_links(links, shared):
    for enum in shared.enums:
        links.add(f"EOS.{enum.name}", SHARED_PATH, slug(enum.name))
        for member, _ in enum.members:
            links.add_constant("EOS", member, SHARED_PATH, slug(enum.name), enum.name)


class _Types:
    def __init__(self, iface, links, structs):
        self.iface = iface
        self.links = links or Links()
        self.path = page_path(iface)
        self.structs = structs or {s.c_type: s for s in iface.structs}
        self.enums = {e.name: e for e in iface.enums}
        self.classes = {n for n, _ in iface.struct_classes} | {c.class_name for c in _manual_classes(iface)}
        self.used = {}

    def _link(self, text, symbol):
        url = self.links.href(symbol, self.path)
        return f"[{text}]({url})" if url else text

    def struct(self, c_type, label, element=None):
        if c_type not in self.used:
            self.used[c_type] = element if element is not None else self.structs.get(c_type)
        if self.used[c_type] is None:
            return f"{label} ({c_type})"
        return f"[{label} ({c_type})](#{slug(c_type)})"

    def name(self, text):
        match = STRUCT_TYPE.fullmatch(text)
        if match:
            return self.struct(match.group(2), ARRAY_OF_DICTIONARIES if match.group(1) else "Dictionary")
        if text == "Result":
            return self._link(text, "EOS.Result")
        enum = self.enums.get(text)
        if enum is not None:
            return self._link(text, f"EOS.{text}" if enum.shared else f"EOS.{self.iface.name}.{text}")
        if text in self.classes:
            return self._link(text, f"EOS.{self.iface.name}.{text}")
        if self.links.get(text):
            return self._link(text, text)
        return _escape(text)

    def enum(self, enum):
        return self._link(enum.name, f"EOS.{enum.name}" if enum.shared else f"EOS.{self.iface.name}.{enum.name}")

    def option(self, option):
        if option.struct_class:
            return self.name(option.struct_class)
        if option.type == "handle":
            return self.name(option.wrapper)
        if option.enum:
            return self.enum(option.enum)
        if option.shape == "map":
            return "Dictionary (String keys and values)"
        if option_array_type(option):
            return option_array_type(option)
        if option.shape == "list":
            return f"Array of {self.element(option.element.fields[0])}"
        if option.element is not None:
            return self.struct(option.element.c_type, ARRAY_OF_DICTIONARIES if option.type == "struct_array" else "Dictionary", option.element)
        return self.name(GD_TYPES.get(option.type, "Variant"))

    def element(self, field):
        if field.enum:
            return self.enum(field.enum)
        return _escape(FIELD_TYPES.get(field.type) or GD_TYPES.get(field.type, "Variant"))

    def field(self, field):
        if isinstance(field, ElementField):
            return self.element(field)
        return self.option(field)

    def callback(self, field):
        if field.type in FIELD_TYPES:
            return _escape(FIELD_TYPES[field.type])
        if field.type in ("struct", "struct_array") and field.fields:
            keys = ", ".join(f"{_code(f.key)} ({self.struct_field(f)})" for f in field.fields)
            return f"{ARRAY_OF_DICTIONARIES if field.type == 'struct_array' else 'Dictionary'} with {keys}"
        if field.type == "echo":
            return f"Dictionary, the {_code(field.name)} passed in the Options"
        if field.type == "result":
            return self.name("Result")
        return self.name(callback_type(field))

    def struct_field(self, field):
        if field.type == "struct" and field.converter:
            nested = next((s for s in self.structs.values() if getattr(s, "converter", None) == field.converter), None)
            return self.struct(nested.c_type, "Dictionary") if nested else "Dictionary"
        if field.type == "array" and field.fields:
            keys = ", ".join(f"{_code(f.key)} ({self.struct_field(f)})" for f in field.fields)
            return f"{ARRAY_OF_DICTIONARIES} with {keys}"
        if field.type == "enum":
            return self.enum(field.enum) if field.enum else "int"
        return _escape(FIELD_TYPES.get(field.type) or GD_TYPES.get(field.type, "Variant"))


def _option_note(option):
    notes = []
    if option.default in ("local_user",):
        notes.append("defaults to the local user")
    if option.default_constant is not None and option.default != "local_user":
        notes.append(f"defaults to {option.default_constant}")
    if option.optional:
        notes.append("optional")
    return ", ".join(notes)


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


def _copy_all(function, method, types):
    if not function.copy_all:
        return []
    copy_all = function.copy_all
    item = types.struct(function.out.struct, "Dictionary") if copy_all.item == "copy" else types.name(function.out.wrapper) if copy_all.item == "handle" else "String"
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


def _result_table(function, types):
    fields = {f.name: f for f in function.callback} if function.kind in ("async", "notify", "transfer") else {}
    return _table(["Key", "Type"], [[_code(key), types.callback(fields[key]) if key in fields else types.name(kind)] for key, kind in result_rows(function)])


def _returns(function, types):
    lines = []
    if function.kind in ("async", "transfer"):
        request = "EOSGRequest" if function.kind == "async" else function.out.wrapper
        lines += [f"Returns {types.name(request)}, which completes with:", ""] + _result_table(function, types)
    elif function.return_kind in RESULT_KINDS:
        lines += ["Returns:", ""] + _result_table(function, types)
    return lines


def _function(iface, function, types):
    lines = [f"### {function.short_name}", "", f"```gdscript\nEOS.{iface.name}.{iface.gd_interface_class}.{_gd_signature(iface, function)}\n```", ""]
    result_cls = _notify_name(function) if function.kind == "notify" else _result_name(function)
    lines += [f"C#: {_code(f'{class_name(iface)}.{dotnet(iface.gd_interface_class)}.{pascal(function.short_name)}')} returns {_code(_cs_return(iface, function, result_cls))}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_note(iface, function), *_copy_all(function, lambda name: name, types)]
    if function.kind == "notify":
        for line in notify_doc(iface, function, lambda name: f"[{_code(name)}](#{name})", _method_link, _code):
            lines += [line, ""]
    if function.kind == "remove_notify" or function.args is not None:
        return lines
    rows = [[_code(o.name), types.option(o), _option_note(o)] for o in function.options]
    if rows:
        lines += [f"Options: {_code(function.options_class)} ({_epic(function.options_struct, 'structs')})", ""]
        lines += _table(["Field", "Type", "Notes"], rows)
    for chunk in function.chunks:
        lines += [f"Emits {_code(chunk.signal)} on the request:", ""] + _table(["Key", "Type"], [[_code(f.name), types.name(callback_type(f))] for f in chunk.fields])
    return lines + _returns(function, types)


def _notification(iface, function, types):
    event = pascal(function.name.removeprefix("AddNotify"))
    lines = [f"### {function.signal}", "", f"Signal on {types._link('`IEOS`', 'IEOS')}. C#: event {_code(f'{class_name(iface)}.{dotnet(iface.gd_interface_class)}.{event}')}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_note(iface, function)]
    if function.platform:
        lines += [f"Subscribed when the platform is created, so connect to it without calling {_code(function.short_name + '()')}, which would make it fire "
                  f"twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()[\"{function.signal}\"]`.", ""]
    return lines + _result_table(function, types)


def _field_note(field):
    notes = [] if isinstance(field, ElementField) else [_option_note(field)]
    if field.type == "variant" and field.variant.explicit:
        notes.append(f"matching {_code(snake(field.variant.tag))}")
    return ", ".join(n for n in notes if n)


def _handle_method(iface, handle, function, types):
    result = return_type(function)
    if function.args is not None:
        params = ", ".join(f"{a.name}: {a.enum.name if a.enum else GD_TYPES[a.type]}" for a in function.args)
    else:
        params = f"options: EOS.{iface.name}.{function.options_class}" + ("" if function.options else " = null")
    lines = [f"### {handle.wrapper}.{function.godot_name}", "", f"```gdscript\n{function.godot_name}({params}) -> {result}\n```", ""]
    result_cls = _result_name(function, wrapper_name(handle.wrapper))
    lines += [f"C#: {_code(f'{wrapper_name(handle.wrapper)}.{pascal(function.godot_name)}')} returns {_code(_cs_return(iface, function, result_cls))}.", ""]
    lines += [f"SDK: {_epic(function.eos_function, 'functions')}", "", *_copy_all(function, lambda name: f"{handle.wrapper}.{name}", types)]
    if function.args is not None:
        return lines
    rows = [[_code(f.name), types.field(f), _field_note(f)] for f in function.params]
    if rows:
        lines += [f"Options: {_code(function.options_class)} ({_epic(function.options_struct, 'structs')})", ""]
        lines += _table(["Field", "Type", "Notes"], rows)
    return lines + _returns(function, types)


def _handle(iface, handle, types):
    lines = [f"## {handle.wrapper}", "", f"C#: {_code(wrapper_name(handle.wrapper))}. Released with {_epic(handle.release, 'functions')}.", ""]
    for function in handle.functions:
        lines += _handle_method(iface, handle, function, types)
    return lines


def _enum(enum):
    if enum.flags:
        sdk = f"bit flags, the {_code(enum.defines + '*')} defines"
    elif enum.defines:
        sdk = f"{_code(enum.c_type)} and the {_code(enum.defines + '*')} defines"
    else:
        sdk = _epic(enum.c_type, "enums")
    return [f"### {enum.name}", "", f"SDK: {sdk}", "", *_table(["Name", "Value"], [[_code(n), v] for n, v in enum.members])]


def _manual_script(iface):
    return gdscript.parse("\n".join(iface.manual_members), f"scripts/gen/specs/{iface.name.lower()}.gd")


def _manual_classes(iface):
    return _manual_script(iface).inner if iface.manual_members else []


def _bbcode(iface, links, doc):
    script = gdscript.Script(f"scripts/gen/specs/{iface.name.lower()}.gd", iface.name, None, doc, [])
    page = render_heos.Page(f"EOS.{iface.name}.{iface.gd_interface_class}", "", script, False, dir=API_DIR)
    return render_heos.markdown(render_heos.Context({}, page, page_path(iface), links=links), doc)


def _manual_function(iface, name, body, types, links):
    text = "\n".join(line[1:] if line.startswith("\t") else line for line in body)
    member = next(m for m in gdscript.parse(text, f"scripts/gen/specs/{iface.name.lower()}.gd").members if m.name == name)
    signature = member.declaration.removeprefix("static func ")
    lines = [f"### {name}", "", f"```gdscript\nEOS.{iface.name}.{iface.gd_interface_class}.{signature}\n```", ""]
    lines += [f"C#: {_code(f'{class_name(iface)}.{dotnet(iface.gd_interface_class)}.{pascal(name)}')}. Hand-written in `scripts/gen/specs/{iface.name.lower()}.gd`.", ""]
    for block in _bbcode(iface, links, member.doc):
        lines += [block, ""]
    options = re.search(r"\(options: (\w+)\)", signature)
    if options:
        lines += [f"Options: {types.name(options.group(1))}", ""]
    return lines


def _manual_class(iface, script, types, links):
    rows = []
    for member in script.public("var"):
        match = render_heos.VAR_DECL.match(" ".join(member.declaration.split()))
        gd, default = match.group(1), (match.group(2) or "").strip()
        doc = " ".join(_bbcode(iface, links, member.doc))
        notes = [doc if not doc or doc.endswith(".") else doc + "."]
        notes.append(f"Defaults to {_code(default)}." if default and default != "null" else "")
        rows.append([_code(member.name), types.name(gd or "Variant"), " ".join(n for n in notes if n)])
    return [f"### {script.class_name}", "", f"GDScript: {_code(f'EOS.{iface.name}.{script.class_name}')}. Hand-written in `scripts/gen/specs/{iface.name.lower()}.gd`.", "",
            *_table(["Field", "Type", "Notes"], rows)]


def _classes(iface, types, links):
    lines = []
    for name, element in iface.struct_classes:
        rows = [[_code(f.name), types.field(f), _field_note(f)] for f in element.fields]
        lines += [f"### {name}", "", f"GDScript: {_code(f'EOS.{iface.name}.{name}')}. SDK: {_epic(element.c_type, 'structs')}", "", *_table(["Field", "Type", "Notes"], rows)]
    for script in _manual_classes(iface):
        lines += _manual_class(iface, script, types, links)
    return ["## Classes", "", "Classes that Options fields take.", "", *lines] if lines else []


def _manual(iface, links):
    rows = [[_epic(f"{iface.eos_prefix}_{name}", "functions"), " ".join(_bbcode(iface, links, gdscript.Doc([note], 0)))] for name, note in iface.manual]
    return ["## Hand-written SDK calls", "", "These SDK functions have no generated binding; the plugin's own code calls them.", "",
            *_table(["SDK function", "Where"], rows)] if rows else []


def _dictionaries(types):
    lines = []
    done = set()
    while len(done) < len(types.used):
        for c_type, struct in list(types.used.items()):
            if c_type in done or struct is None:
                done.add(c_type)
                continue
            done.add(c_type)
            if hasattr(struct, "converter"):
                rows = [[_code(f.key), types.struct_field(f)] for f in struct.fields]
            else:
                rows = [[_code(f.name), types.field(f)] for f in struct.fields]
            lines += [(c_type, [f"### {c_type}", "", f"SDK: {_epic(c_type, 'structs')}", "", *_table(["Key", "Type"], rows)])]
    if not lines:
        return []
    body = [line for _, chunk in sorted(lines) for line in chunk]
    return ["## Dictionaries", "", "The keys of the Dictionaries that the entries above take and return.", "", *body]


def render(iface, links=None, related=(), structs=None):
    types = _Types(iface, links, structs)
    lines = ["---", f"title: {iface.name}", "---", "", f"# {iface.name}", ""]
    lines += [f"GDScript: `EOS.{iface.name}`. C#: `EOSG.{class_name(iface)}`. Generated from `scripts/gen/specs`. "
              "Each entry links to Epic's API reference for what the call does.", ""]
    if related:
        lines += [" ".join(related), ""]
    enums = [e for e in iface.enums if not e.shared]
    if enums:
        lines += ["## Enums", ""]
        for enum in enums:
            lines += _enum(enum)
    if iface.constants:
        lines += ["## Constants", ""]
        lines += _table(["Name", "Type", "Value"], [[_code(c.name), c.type, _code(c.value)] for c in iface.constants])
    manual = {name: body for name, body in iface.manual_functions}
    entries = sorted([(f.short_name, f) for f in iface.functions] + [(name, None) for name in manual], key=lambda e: e[0])
    if entries:
        lines += ["## Functions", ""]
        for name, function in entries:
            lines += _function(iface, function, types) if function else _manual_function(iface, name, manual[name], types, links)
    lines += _manual(iface, links)
    notifications = sorted((f for f in iface.functions if f.kind == "notify"), key=lambda f: f.signal)
    if notifications:
        lines += ["## Notifications", ""]
        for function in notifications:
            lines += _notification(iface, function, types)
    for handle in iface.handles:
        lines += _handle(iface, handle, types)
    lines += _classes(iface, types, links)
    lines += _dictionaries(types)
    return "\n".join(lines).rstrip("\n") + "\n"


def render_shared(shared):
    lines = ["---", "title: Shared enums", "---", "", "# Shared enums", ""]
    lines += ["Enums used by several interfaces, generated from `scripts/gen/enums.toml`. "
              "SDK enums link to Epic's API reference.", ""]
    lines += ["## Top level", "", "GDScript: `EOS.<Enum>`. C#: `EOSG.<Enum>`, with acronyms of three or more letters written as words in C# (`RTCAllocationFailed` is `RtcAllocationFailed`).", ""]
    for enum in shared.enums:
        lines += _enum(enum)
    return "\n".join(lines).rstrip("\n") + "\n"
