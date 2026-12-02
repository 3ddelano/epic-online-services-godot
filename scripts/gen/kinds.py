from cpp import (INDENT, USER_ID_C_TYPES, VECTOR_TYPES, _dict_get, _element_value, _fail_msg, _fail_null, _from_variant, _id_value, _indent,
                 _struct_get, _variant_assignments)
from model import NUMBERS
from naming import plural


class Kind:
    names = ()
    declarations = {}

    def locals(self, ctx, option, function):
        return []

    def setup(self, ctx, option, function):
        return []

    def assign(self, ctx, option, function):
        raise ValueError(f"no option assignment for {option.type!r}")

    def declaration(self, param):
        if param.type not in self.declarations:
            raise ValueError(f"{param.type!r} cannot be a plain parameter")
        return self.declarations[param.type]


class Number(Kind):
    names = (*NUMBERS, "bool", "result", "enum")
    declarations = {"int32": "int", "uint32": "int", "uint16": "int", "uint8": "int", "enum": "int", "result": "int", "int64": "int64_t",
                    "uint64": "int64_t", "bool": "bool", "float": "double", "double": "double"}

    def assign(self, ctx, option, function):
        return [f"options.{option.field} = {_from_variant(option.type, ctx.get(option.name), option.enum)};"]


class Text(Kind):
    declarations = {"string": "const String &", "product_user_id": "const String &", "epic_account_id": "const String &",
                    "anticheat_handle": "const String &", "union": "const String &"}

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

    def assign(self, ctx, option, function):
        return [f"options.{option.field} = _anticheat_id_to_handle({ctx.anticheat_handles}, {option.name});"]


class Variant(Kind):
    names = ("variant",)
    declarations = {"variant": "const Variant &"}

    def assign(self, ctx, option, function):
        return _variant_assignments(function, "options", option.field, option.variant, ctx.get(option.name), f"{option.name}_string")


class Vector(Kind):
    names = tuple(VECTOR_TYPES)
    declarations = {name: "const Variant &" for name in VECTOR_TYPES}

    def locals(self, ctx, option, function):
        n = option.name
        c_type, helper = VECTOR_TYPES[option.type]
        if option.optional:
            declare = [] if ctx.params else [f"Variant p_{n} = {ctx.get(n)};"]
            return [*declare, f"{c_type} {n} = {helper}(p_{n});"]
        return [f"{c_type} {n} = {helper}({ctx.get(n)});"]

    def assign(self, ctx, option, function):
        n, target = option.name, f"options.{option.field}"
        if option.optional:
            return [f"if (p_{n}.get_type() != Variant::NIL) {{", f"{INDENT}{target} = &{n};", "}"]
        return [f"{target} = &{n};"]


class Bytes(Kind):
    names = ("bytes",)
    declarations = {"bytes": "const PackedByteArray &"}

    def locals(self, ctx, option, function):
        return [f"PackedByteArray {option.name} = {ctx.get(option.name)};"]

    def assign(self, ctx, option, function):
        n = option.name
        return [f"options.{option.field} = {n}.ptr();", f"options.{option.count} = static_cast<uint32_t>({n}.size());"]


class Handle(Kind):
    names = ("handle",)

    def locals(self, ctx, option, function):
        n, where = option.name, f"{function.options_class}.{option.name}"
        return [
            f"Ref<{option.wrapper}> {n} = Object::cast_to<{option.wrapper}>({ctx.get(n)});",
            _fail_null(function, n, f"{where} is null."),
            _fail_null(function, f"{n}->get_internal()", f"{where} has no EOS handle."),
        ]

    def assign(self, ctx, option, function):
        return [f"options.{option.field} = {option.name}->get_internal();"]


class Struct(Kind):
    names = ("struct",)

    def locals(self, ctx, option, function):
        n = option.name
        lines = [] if ctx.params else [f'{"Variant" if option.struct_class else "Dictionary"} p_{n} = {ctx.get(n)};']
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
        return lines

    def setup(self, ctx, option, function):
        n, element = option.name, option.element
        lines = [f"{element.c_type} {n};", f"memset(&{n}, 0, sizeof({n}));"]
        if element.api_version:
            lines.append(f"{n}.ApiVersion = {element.api_version};")
        for field in element.fields:
            local = f"{n}_{field.name}"
            if field.optional:
                lines += [f"if ({local}.length() != 0) {{", f"{INDENT}{n}.{field.field} = {_id_value(field.type, local)};", "}"]
                continue
            if field.type == "string":
                value = f"{local}.get_data()"
            elif field.type == "anticheat_handle":
                value = f"_anticheat_id_to_handle({ctx.anticheat_handles}, {local})"
            elif field.type in USER_ID_C_TYPES:
                value = _id_value(field.type, local)
            elif field.type in VECTOR_TYPES:
                value = f"&{local}"
            elif field.type == "variant":
                lines += _variant_assignments(function, n, field.field, field.variant, _struct_get(ctx, option, field.name), f"{local}_string")
                continue
            else:
                value = _element_value(field, _struct_get(ctx, option, field.name))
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
        declare = [] if ctx.params else [f"Array p_{n} = {ctx.get(n)};"]
        return [*declare, f"int {n}_count = p_{n}.size();"]

    def assign(self, ctx, option, function):
        n, target, value = option.name, f"options.{option.field}", self.pointer.format(option.name)
        if option.parallel:
            message = f"{n} must be empty or have one entry per {option.parallel}."
            return [f"if ({n}_count != 0) {{", f"{INDENT}if ({n}_count != {option.parallel}_count) {{", f"{INDENT * 2}{_fail_msg(function, message)}",
                    f"{INDENT}}}", f"{INDENT}{target} = {value};", "}"]
        return [f"{target} = {value};", f"options.{option.count} = {n}_count;"]


class StringArray(Array):
    names = ("string_array",)
    declarations = {"string_array": "const Array &"}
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
    declarations = {"product_user_id_array": "const Array &"}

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
    declarations = {"uint32_array": "const Array &"}

    def setup(self, ctx, option, function):
        n = option.name
        return [
            f"LocalVector<uint32_t> {n};",
            f"{n}.resize({n}_count);",
            f"for (int i = 0; i < {n}_count; i++) {{",
            f"{INDENT}{n}[i] = static_cast<uint32_t>(static_cast<int64_t>(p_{n}[i]));",
            "}",
        ]


class StructArray(Array):
    names = ("struct_array",)

    def declaration(self, param):
        return "const Dictionary &" if param.shape == "map" else "const Array &"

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
        if element.api_version:
            loop.append(f"{n}[i].ApiVersion = {element.api_version};")
        for field in element.fields:
            if field.type == "variant":
                holder = f"{n}_{field.name}_strings.write[i]"
                loop += _variant_assignments(function, f"{n}[i]", field.field, field.variant, sources[field.name], holder, declare=False)
                continue
            value = f"{plural(field.name)}[i]" if field.type == "string" else _element_value(field, sources[field.name])
            loop.append(f"{n}[i].{field.field} = {value};")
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


KINDS = {name: kind for kind in (Number(), String(), UserId(), Union(), AntiCheatHandle(), Variant(), Vector(), Bytes(), Handle(),
                                 Struct(), StringArray(), UserIdArray(), Uint32Array(), StructArray()) for name in kind.names}


def kind(name):
    if name not in KINDS:
        raise ValueError(f"no marshalling for option kind {name!r}")
    return KINDS[name]


def param_declaration(param, prefix):
    declaration = kind(param.type).declaration(param)
    return f"{declaration}{'' if declaration.endswith('&') else ' '}{prefix}{param.name}"
