from cpp import INDENT, USER_ID_C_TYPES, VECTOR_TYPES, _id_value, _indent, explicit_tags, registers_handle
from function_kinds import fail_msg, fail_null
from model import GODOT_TYPES, NUMBERS, option_array_type
from naming import plural, snake

FROM_VARIANT = {"uint8": "static_cast<uint8_t>(static_cast<int>({}))", "uint16": "static_cast<uint16_t>(static_cast<int>({}))",
                "int32": "static_cast<int32_t>(static_cast<int>({}))", "uint32": "static_cast<uint32_t>(static_cast<int>({}))",
                "int64": "static_cast<int64_t>({})", "uint64": "static_cast<uint64_t>({})", "float": "static_cast<float>({})",
                "double": "static_cast<double>({})", "bool": "static_cast<bool>({}) ? EOS_TRUE : EOS_FALSE",
                "result": "static_cast<EOS_EResult>(static_cast<int>({}))", "vec3f": "eosg_variant_to_anticheat_vec3f({})",
                "quat": "eosg_variant_to_anticheat_quat({})"}
VARIANT_ENUMS = {"bool": "Variant::BOOL", "int64": "Variant::INT", "int32": "Variant::INT", "double": "Variant::FLOAT", "float": "Variant::FLOAT",
                 "string": "Variant::STRING", "vec3f": "Variant::VECTOR3", "quat": "Variant::QUATERNION"}
INT_RANGES = {"uint8": (0, 255), "uint16": (0, 65535), "int32": (-2147483648, 2147483647), "uint32": (0, 4294967295)}
ANTICHEAT_REGISTER = {"anticheat_server_handles": "register_client", "anticheat_client_handles": "register_peer"}


def _from_variant(kind, source, enum=None):
    if kind == "enum":
        return f"static_cast<{enum.c_type}>(static_cast<int>({source}))"
    if kind not in FROM_VARIANT:
        raise ValueError(f"no conversion from a Variant to {kind!r}")
    return FROM_VARIANT[kind].format(source)


def _assign_number(function, kind, target, source, where, enum=None):
    if kind not in INT_RANGES:
        return [f"{target} = {_from_variant(kind, source, enum)};"]
    low, high = INT_RANGES[kind]
    return [f"if (!eosg_int_to({source}, {target})) {{", f"{INDENT}{fail_msg(function, f'{where} must be between {low} and {high}.')}", "}"]


def _dict_get(dictionary, key):
    return f'{dictionary}.get("{key}", Variant())'


def _struct_get(ctx, option, key):
    if ctx.flat:
        return ctx.get(key)
    if option.struct_class:
        return f'p_{option.name}.get("{key}")'
    return _dict_get(f"p_{option.name}", key)


def _or(names):
    names = list(dict.fromkeys(names))
    return " or ".join([", ".join(names[:-1]), names[-1]] if len(names) > 1 else names)


def _accepted(kind, explicit):
    return [VARIANT_ENUMS[kind], *(["Variant::INT"] if explicit and kind in ("double", "float") else []),
            *(["Variant::STRING_NAME"] if kind == "string" else [])]


def _accepted_names(kind, explicit):
    return _or([GODOT_TYPES[kind], *(["int"] if explicit and kind in ("double", "float") else [])])


def _variant_assignments(function, target, field_name, union, source, holder, declare=True, tag_source=None, local=None):
    lines = [f"CharString {holder};"] if declare and any(kind == "string" for _, kind, _ in union.members) else []
    if union.explicit:
        lines += [f"Variant {local} = {source};", f"int {local}_type = static_cast<int>({tag_source});"]
        source = local
    for i, (member, kind, tag) in enumerate(union.members):
        types = _accepted(kind, union.explicit)
        check = " || ".join(f"{source}.get_type() == {t}" for t in types)
        if union.explicit:
            check = f"{local}_type == static_cast<int>({union.tag_type}::{tag}) && {check if len(types) == 1 else f'({check})'}"
        if kind == "string":
            value = [f"{holder} = VARIANT_TO_CHARSTRING({source});", f"{target}.{field_name}.{member} = {holder}.get_data();"]
        else:
            value = _assign_number(function, kind, f"{target}.{field_name}.{member}", source, snake(field_name))
        lines += [f"{'} else ' if i else ''}if ({check}) {{", f"{INDENT}{target}.{union.tag} = {union.tag_type}::{tag};", *_indent(value)]
    if union.explicit:
        pairs = ", ".join(f"{_accepted_names(kind, True)} for {name}" for (_, kind, _), name in zip(union.members, union.tag_names))
        message = f"{snake(field_name)} must match {snake(union.tag)}: {pairs}."
    else:
        message = f"{snake(field_name)} must be {_or([GODOT_TYPES[kind] for _, kind, _ in union.members])}."
    return [*lines, "} else {", f"{INDENT}{fail_msg(function, message)}", "}"]


def _anticheat_lookup(ctx, function, local, where):
    message = f"{where} is not registered: call {ANTICHEAT_REGISTER[ctx.anticheat_handles]} with it first."
    return [
        f"void *{local}_handle = _anticheat_find_handle({ctx.anticheat_handles}, {local});",
        f"if ({local}_handle == nullptr && {local}.length() != 0) {{",
        f"{INDENT}{fail_msg(function, message)}",
        "}",
    ]


class Kind:
    names = ()

    def locals(self, ctx, option, function):
        return []

    def setup(self, ctx, option, function):
        return []

    def assign(self, ctx, option, function):
        raise ValueError(f"no option assignment for {option.type!r}")


class Number(Kind):
    names = (*NUMBERS, "bool", "result", "enum")

    def assign(self, ctx, option, function):
        return _assign_number(function, option.type, f"options.{option.field}", ctx.get(option.name), f"{function.options_class}.{option.name}", option.enum)


class Text(Kind):

    def locals(self, ctx, option, function):
        return [f"CharString {option.name} = VARIANT_TO_CHARSTRING({ctx.get(option.name)});"]


class String(Text):
    names = ("string",)

    def locals(self, ctx, option, function):
        if option.path:
            source = f"String::utf8(VARIANT_TO_CHARSTRING({ctx.get(option.name)}).get_data())"
            return [f"CharString {option.name} = ProjectSettings::get_singleton()->globalize_path({source}).utf8();"]
        return super().locals(ctx, option, function)

    def assign(self, ctx, option, function):
        n, target = option.name, f"options.{option.field}"
        if option.optional:
            return [f"if ({n}.length() != 0) {{", f"{INDENT}{target} = {n}.get_data();", "}"]
        return [f"{target} = {n}.get_data();"]


class UserId(Text):
    names = tuple(USER_ID_C_TYPES)

    def assign(self, ctx, option, function):
        n, target = option.name, f"options.{option.field}"
        if option.optional:
            return [f"if ({n}.length() != 0) {{", f"{INDENT}{target} = {_id_value(option.type, n)};", "}"]
        return [f"{target} = {_id_value(option.type, n)};"]


class Union(Text):
    names = ("union",)

    def assign(self, ctx, option, function):
        return []


class AntiCheatHandle(Text):
    names = ("anticheat_handle",)

    def setup(self, ctx, option, function):
        n, where = option.name, f"{function.options_class}.{option.name}"
        if not registers_handle(function):
            return _anticheat_lookup(ctx, function, n, where)
        return [
            f"if ({n}.length() == 0) {{",
            f"{INDENT}{fail_msg(function, f'{where} is empty.')}",
            "}",
            f"void *{n}_handle = _anticheat_handle_to_register({ctx.anticheat_handles}, {n});",
        ]

    def assign(self, ctx, option, function):
        return [f"options.{option.field} = {option.name}_handle;"]


class Variant(Kind):
    names = ("variant",)

    def assign(self, ctx, option, function):
        tag = ctx.get(snake(option.variant.tag)) if option.variant.explicit else None
        return _variant_assignments(function, "options", option.field, option.variant, ctx.get(option.name), f"{option.name}_string", tag_source=tag,
                                    local=option.name)


class Vector(Kind):
    names = tuple(VECTOR_TYPES)

    def locals(self, ctx, option, function):
        n = option.name
        c_type, helper = VECTOR_TYPES[option.type]
        if option.optional:
            return [f"Variant p_{n} = {ctx.get(n)};", f"{c_type} {n} = {helper}(p_{n});"]
        return [f"{c_type} {n} = {helper}({ctx.get(n)});"]

    def assign(self, ctx, option, function):
        n, target = option.name, f"options.{option.field}"
        if option.optional:
            return [f"if (p_{n}.get_type() != Variant::NIL) {{", f"{INDENT}{target} = &{n};", "}"]
        return [f"{target} = &{n};"]


class Bytes(Kind):
    names = ("bytes",)

    def locals(self, ctx, option, function):
        return [f"PackedByteArray {option.name} = {ctx.get(option.name)};"]

    def assign(self, ctx, option, function):
        n = option.name
        return [f"options.{option.field} = {n}.ptr();", f"options.{option.count} = static_cast<uint32_t>({n}.size());"]


class Upload(Kind):
    names = ("upload",)

    def locals(self, ctx, option, function):
        return [f"PackedByteArray {option.name} = {ctx.get(option.name)};"]

    def assign(self, ctx, option, function):
        return []


class Handle(Kind):
    names = ("handle",)

    def locals(self, ctx, option, function):
        n, where = option.name, f"{function.options_class}.{option.name}"
        return [
            f"Ref<{option.wrapper}> {n} = Object::cast_to<{option.wrapper}>({ctx.get(n)});",
            fail_null(function, n, f"{where} is null."),
            fail_null(function, f"{n}->get_internal()", f"{where} has no EOS handle, or the platform it came from was released."),
        ]

    def assign(self, ctx, option, function):
        return [f"options.{option.field} = {option.name}->get_internal();"]


class Struct(Kind):
    names = ("struct",)

    def locals(self, ctx, option, function):
        n = option.name
        lines = [] if ctx.flat else [f'{"Variant" if option.struct_class else "Dictionary"} p_{n} = {ctx.get(n)};']
        if option.optional and option.struct_class:
            filled = " || ".join(f"{_struct_get(ctx, option, f.name)}.booleanize()" for f in option.element.fields)
            lines.append(f"bool has_{n} = {filled};")
        elif option.optional:
            lines.append(f"bool has_{n} = !p_{n}.is_empty();")
        for f in option.element.fields:
            source = _struct_get(ctx, option, f.name)
            if f.type in ("string", "anticheat_handle", *USER_ID_C_TYPES):
                lines.append(f"CharString {n}_{f.name} = VARIANT_TO_CHARSTRING({source});")
            elif f.type in VECTOR_TYPES:
                c_type, helper = VECTOR_TYPES[f.type]
                lines.append(f"{c_type} {n}_{f.name} = {helper}({source});")
            elif f.type == "samples":
                lines.append(f"PackedInt32Array {n}_{f.name} = {source};")
        return lines

    def _samples(self, ctx, option, function, field):
        n, local, channels = option.name, f"{option.name}_{field.name}", f"{option.name}_{snake(field.channels)}"
        return [
            f"int {channels} = static_cast<int>({_struct_get(ctx, option, snake(field.channels))});",
            f"if ({channels} <= 0) {{",
            f"{INDENT}{fail_msg(function, f'{n}.{snake(field.channels)} must be at least 1.')}",
            "}",
            f"if ({local}.size() % {channels} != 0) {{",
            f"{INDENT}{fail_msg(function, f'{n}.{field.name} must hold the same number of samples for every channel.')}",
            "}",
            f"LocalVector<int16_t> {local}_samples;",
            f"{local}_samples.resize({local}.size());",
            f"for (int i = 0; i < {local}.size(); i++) {{",
            f"{INDENT}{local}_samples[i] = static_cast<int16_t>(CLAMP({local}[i], INT16_MIN, INT16_MAX));",
            "}",
            "",
        ]

    def setup(self, ctx, option, function):
        n, element = option.name, option.element
        samples = [line for f in element.fields if f.type == "samples" for line in self._samples(ctx, option, function, f)]
        lines = [*samples, f"{element.c_type} {n};", f"memset(&{n}, 0, sizeof({n}));"]
        if element.api_version:
            lines.append(f"{n}.ApiVersion = {element.api_version};")
        lines += [f"{n}.{field} = {function_name}();" for field, function_name in element.native]
        tags = explicit_tags(element.fields)
        for field in element.fields:
            local = f"{n}_{field.name}"
            if field.field in tags:
                continue
            if field.optional:
                lines += [f"if ({local}.length() != 0) {{", f"{INDENT}{n}.{field.field} = {_id_value(field.type, local)};", "}"]
                continue
            if field.type == "string":
                value = f"{local}.get_data()"
            elif field.type == "anticheat_handle":
                lines += _anticheat_lookup(ctx, function, local, f"{function.options_class}.{n}.{field.name}")
                value = f"{local}_handle"
            elif field.type in USER_ID_C_TYPES:
                value = _id_value(field.type, local)
            elif field.type in VECTOR_TYPES:
                value = f"&{local}"
            elif field.type == "samples":
                lines += [f"{n}.{field.field} = {local}_samples.ptr();",
                          f"{n}.{field.count} = static_cast<uint32_t>({local}.size() / {n}_{snake(field.channels)});"]
                continue
            elif field.type == "variant":
                tag = _struct_get(ctx, option, snake(field.variant.tag)) if field.variant.explicit else None
                lines += _variant_assignments(function, n, field.field, field.variant, _struct_get(ctx, option, field.name), f"{local}_string",
                                              tag_source=tag, local=local)
                continue
            else:
                lines += _assign_number(function, field.type, f"{n}.{field.field}", _struct_get(ctx, option, field.name),
                                        f"{function.options_class}.{n}.{field.name}", field.enum)
                continue
            lines.append(f"{n}.{field.field} = {value};")
        return lines

    def assign(self, ctx, option, function):
        n, target = option.name, f"options.{option.field}"
        if option.optional:
            return [f"if (has_{n}) {{", f"{INDENT}{target} = &{n};", "}"]
        return [f"{target} = &{n};"]


class Array(Kind):
    pointer = "{}.ptr()"

    def locals(self, ctx, option, function):
        n = option.name
        container = "Dictionary" if option.shape == "map" else option_array_type(option) or "Array"
        return [f"{container} p_{n} = {ctx.get(n)};", f"int {n}_count = p_{n}.size();"]

    def assign(self, ctx, option, function):
        n, target, value = option.name, f"options.{option.field}", self.pointer.format(option.name)
        if option.parallel:
            message = f"{n} must be empty or have one entry per {option.parallel}."
            return [f"if ({n}_count != 0) {{", f"{INDENT}if ({n}_count != {option.parallel}_count) {{", f"{INDENT * 2}{fail_msg(function, message)}",
                    f"{INDENT}}}", f"{INDENT}{target} = {value};", "}"]
        return [f"{target} = {value};", f"options.{option.count} = {n}_count;"]


class StringArray(Array):
    names = ("string_array",)
    pointer = "{}"

    def setup(self, ctx, option, function):
        n, charstrings = option.name, f"{option.item}_charstrings"
        return [
            f"PERSISTENT_CHAR_ARRAY_CREATE({n}, {charstrings}, {n}_count)",
            f"for (int i = 0; i < {n}_count; i++) {{",
            f"{INDENT}PERSISTENT_CHAR_ARRAY_SET({n}, {charstrings}, i, p_{n}[i]);",
            "}",
        ]


class UserIdArray(Array):
    names = ("product_user_id_array",)

    def setup(self, ctx, option, function):
        n = option.name
        return [
            f"LocalVector<EOS_ProductUserId> {n};",
            f"{n}.resize({n}_count);",
            f"for (int i = 0; i < {n}_count; i++) {{",
            f"{INDENT}{n}[i] = eosg_string_to_product_user_id(VARIANT_TO_CHARSTRING(p_{n}[i]).get_data());",
            "}",
        ]


class Uint32Array(Array):
    names = ("uint32_array",)

    def setup(self, ctx, option, function):
        n = option.name
        return [
            f"LocalVector<uint32_t> {n};",
            f"{n}.resize({n}_count);",
            f"for (int i = 0; i < {n}_count; i++) {{",
            *_indent(_assign_number(function, "uint32", f"{n}[i]", f"p_{n}[i]", f"Every {function.options_class}.{n} value")),
            "}",
        ]


class StructArray(Array):
    names = ("struct_array",)

    def setup(self, ctx, option, function):
        n, item, element = option.name, f"p_{option.item}", option.element
        strings = [f for f in element.fields if f.type == "string"]
        variants = [f for f in element.fields if f.type == "variant" and any(kind == "string" for _, kind, _ in f.variant.members)]
        prelude, loop = [f"Vector<CharString> {n}_{f.name}_strings;" for f in variants], []
        prelude += [f"{n}_{f.name}_strings.resize({n}_count);" for f in variants]
        if option.shape == "map":
            prelude = [f"Array {n}_keys = p_{n}.keys();"]
            sources = {"key": f"{n}_keys[i]", "value": f"p_{n}[{n}_keys[i]]"}
        elif option.shape == "list":
            sources = {element.fields[0].name: f"p_{n}[i]"}
        else:
            loop = [f"Dictionary {item} = p_{n}[i];"]
            sources = {f.name: _dict_get(item, f.name) for f in element.fields}
        loop += [f'PERSISTENT_CHAR_ARRAY_SET({plural(f.name)}, {f.name}_charstrings, i, {sources[f.name]});' for f in strings]
        loop.insert(0, f"memset(&{n}[i], 0, sizeof({n}[i]));")
        if element.api_version:
            loop.append(f"{n}[i].ApiVersion = {element.api_version};")
        tags = explicit_tags(element.fields)
        for field in element.fields:
            if field.field in tags:
                continue
            if field.type == "variant":
                holder = f"{n}_{field.name}_strings.write[i]"
                tag = sources[snake(field.variant.tag)] if field.variant.explicit else None
                loop += _variant_assignments(function, f"{n}[i]", field.field, field.variant, sources[field.name], holder, declare=False,
                                             tag_source=tag, local=f"{n}_{field.name}")
                continue
            if field.type == "string":
                loop.append(f"{n}[i].{field.field} = {plural(field.name)}[i];")
                continue
            loop += _assign_number(function, field.type, f"{n}[i].{field.field}", sources[field.name], f"Every {function.options_class}.{n} {field.name}",
                                   field.enum)
        return [
            *prelude,
            f"LocalVector<{element.c_type}> {n};",
            f"{n}.resize({n}_count);",
            *[f"PERSISTENT_CHAR_ARRAY_CREATE({plural(f.name)}, {f.name}_charstrings, {n}_count)" for f in strings],
            f"for (int i = 0; i < {n}_count; i++) {{",
            *_indent(loop),
            "}",
        ]

    def assign(self, ctx, option, function):
        if option.parallel:
            raise ValueError("struct arrays cannot be parallel arrays")
        return super().assign(ctx, option, function)


KINDS = {name: kind for kind in (Number(), String(), UserId(), Union(), AntiCheatHandle(), Variant(), Vector(), Bytes(), Upload(), Handle(),
                                 Struct(), StringArray(), UserIdArray(), Uint32Array(), StructArray()) for name in kind.names}


def kind(name):
    if name not in KINDS:
        raise ValueError(f"no marshalling for option kind {name!r}")
    return KINDS[name]


