import os
import re
import tomllib
from dataclasses import dataclass, replace

from naming import enum_name, lower_first, plural, singular, snake

SCALARS = {"const char*": "string", "int32_t": "int32", "uint32_t": "uint32", "uint16_t": "uint16", "uint8_t": "uint8", "int64_t": "int64",
           "uint64_t": "uint64", "float": "float", "double": "double", "EOS_Bool": "bool", "EOS_EResult": "result",
           "EOS_ProductUserId": "product_user_id", "EOS_EpicAccountId": "epic_account_id", "EOS_AntiCheatCommon_ClientHandle": "anticheat_handle",
           "EOS_AntiCheatCommon_Vec3f*": "vec3f", "EOS_AntiCheatCommon_Quat*": "quat"}
ARRAYS = {"const char**": "string_array", "const char* const*": "string_array", "const EOS_ProductUserId*": "product_user_id_array",
          "EOS_ProductUserId*": "product_user_id_array", "const uint32_t*": "uint32_array"}
NUMBERS = ("uint8", "uint16", "int32", "uint32", "int64", "uint64", "float", "double")
OPTION_KINDS = ("string", "bool", "result", "product_user_id", "epic_account_id", "anticheat_handle", "vec3f", "quat", *NUMBERS)
ELEMENT_KINDS = ("string", "bool", "product_user_id", "epic_account_id", "anticheat_handle", "vec3f", "quat", "int32", "uint32", "double")
OUTPUT_KINDS = ("string", "bool", "result", "product_user_id", "epic_account_id", *NUMBERS)
OUTPUT_ARRAY_KINDS = ("string_array", "uint32_array", "product_user_id_array")
ARG_KINDS = ("int32", "uint32", "product_user_id", "epic_account_id")
VARIANT_KINDS = {"EOS_AntiCheatCommon_Vec3f": "vec3f", "EOS_AntiCheatCommon_Quat": "quat"}
GODOT_TYPES = {"string": "String", "bool": "bool", "result": "Result", "product_user_id": "String", "epic_account_id": "String",
               "anticheat_handle": "String", "union": "String", "vec3f": "Vector3", "quat": "Quaternion", "float": "float", "double": "float",
               **{k: "int" for k in NUMBERS if k not in ("float", "double")}, "bytes": "PackedByteArray", "struct": "Dictionary", "samples": "PackedInt32Array",
               "variant": "Variant", "upload": "PackedByteArray", "notification_id": "int", **{k: "Array" for k in ("string_array", "struct_array", "product_user_id_array", "uint32_array")}}


OPTION_ARRAY_TYPES = {"string_array": "PackedStringArray", "product_user_id_array": "PackedStringArray", "uint32_array": "PackedInt64Array"}
STRING_KINDS = ("string", "product_user_id", "epic_account_id", "anticheat_handle")


def option_array_type(option):
    if option.type == "struct_array" and option.shape == "list" and option.element.fields[0].type in STRING_KINDS:
        return "PackedStringArray"
    return OPTION_ARRAY_TYPES.get(option.type)


def off_thread(declaration):
    return OFF_THREAD_NOTE in " ".join(declaration.doc)


def _kind(sdk, c_type, allowed, table=SCALARS):
    kind = table.get(c_type) or table.get(sdk.resolve(c_type))
    return kind if kind in allowed else None


ARRAY_ELEMENT_TYPES = ("string", "int32", "uint32", "bool", "enum", "variant")
OPTIONAL_ELEMENT_TYPES = ("string", "product_user_id", "epic_account_id")
INTEGER_ELEMENT_TYPES = ("int32", "uint32", "enum")
VARIANT_MEMBER_KINDS = ("int64", "int32", "double", "float", "bool", "string", "vec3f", "quat")
OPTIONAL_KINDS = ("string", "product_user_id", "epic_account_id", "vec3f", "quat")
OPTIONS_PARAM = re.compile(r"const EOS_[A-Za-z0-9]+_\w*Options\*")
STRUCT_NAME = re.compile(r"EOS_([A-Za-z0-9]+)_(\w+)")
CONSTANT_DEFAULT_TYPES = ("uint32", "int64")
VARIANT_UNIONS = {"EOS_EAttributeType": {"AsBool": "EOS_AT_BOOLEAN", "AsInt64": "EOS_AT_INT64", "AsDouble": "EOS_AT_DOUBLE", "AsUtf8": "EOS_AT_STRING"},
                  "EOS_EPresenceModificationTemplateType": {"AsInt32": "EOS_PMT_INT", "AsStringId": "EOS_PMT_STRING"},
                  "EOS_EAntiCheatCommonEventParamType": {"Int64": "EOS_ACCEPT_Int64", "Float": "EOS_ACCEPT_Float", "String": "EOS_ACCEPT_String",
                                                         "Vec3f": "EOS_ACCEPT_Vector3f", "Quat": "EOS_ACCEPT_Quat"}}
COUNT_TYPES = ("int32_t", "uint32_t")
BYTES_TYPE = "const void*"
BYTES_LENGTH_SUFFIXES = ("LengthBytes", "SizeBytes")
COUNT_RESULTS = ("int32_t", "uint32_t")
GET_INTEGER_TYPES = ("int32_t", "uint32_t", "uint16_t")
UNION_MEMBER_TYPES = ("string", "product_user_id", "epic_account_id")
SKIPPED_OPTION_FIELDS = ("ApiVersion",)
SKIPPED_CALLBACK_FIELDS = ("ResultCode", "ClientData")
NOTIFICATION_ID = "EOS_NotificationId"
OFF_THREAD_NOTE = "may be called from a thread other than the one from which the SDK is ticking"
LOCAL_USER = "LocalUserId"
USER_ID_TYPES = {c: k for c, k in SCALARS.items() if k in ("product_user_id", "epic_account_id")}
CALLBACK_HANDLE_TYPES = ("EOS_ContinuanceToken",)
BUFFER_LENGTH_TYPES = ("int32_t*", "uint32_t*")
HANDLE_TYPE = re.compile(r"EOS_(\w+_)?H[A-Z]\w*")
UNBOUND_HANDLES = {"EOS_HIntegratedPlatform": "the Integrated Platform interface is not wrapped",
                   "EOS_HIntegratedPlatformOptionsContainer": "the Integrated Platform interface is not wrapped"}
CHUNK_SUFFIX = "Callback"
UPLOAD_PARAMS = ("void*", "uint32_t*")
UPLOAD_DOC = "The bytes to send. The call keeps the bytes it was given, so changing this field later does not affect the transfer."
BUFFER_SIZE = re.compile(r"\bEOS_\w+_(?:MAX_LENGTH|MAX_LENGTH_BYTES|BUFFER_SIZE|SIZE|LENGTH)\b")
DEPRECATED = re.compile(r"^DEPRECATED!|\bThis API is deprecated\b")
SHARED_ENUM_BASES = ("int32_t", "uint32_t")
INTEGER = re.compile(r"-?\d+")
STRING_LITERAL = re.compile(r'"[^"\\]*"')
NATIVE_FUNCTION = re.compile(r"eosg_[a-z0-9_]+")
SAMPLE_TYPES = ("int16_t*", "const int16_t*")
SAMPLE_CHANNELS = "Channels"
SNAPSHOT_COUNT = re.compile(r"Get(\w+)Count")
COPY_ALL_ITEM = re.compile(r"(Copy|Get)(\w+?)(?:By|At)Index")
COPY_ALL_ITEM_KINDS = ("copy", "handle", "id", "buffer")
COPY_ALL_COUNT_KINDS = ("string", "product_user_id", "epic_account_id", "int32", "uint32", "enum")
COPY_ALL_VERSION = re.compile(r"V\d+$")
UNCOUNTABLE_ITEMS = ("info", "data")
MANUAL_CLASS = re.compile(r"class (\w+)\b")
MANUAL_FUNCTION = re.compile(r"\tstatic func (\w+)\(")
MANUAL_DOC = re.compile(r"\t##")
ENUM_VALUE = re.compile(r"-?\d+|0x[0-9A-Fa-f]+|\(\s*1\s*<<\s*(\d+)\s*\)")


def _is_get_param(sdk, param):
    c_type = param.type[:-1]
    return param.type.endswith("*") and (c_type in sdk.enums or c_type in GET_INTEGER_TYPES or c_type == "EOS_Bool")


def _is_buffer(params):
    return len(params) == 2 and params[0].type == "char*" and params[1].type in BUFFER_LENGTH_TYPES


class SpecError(Exception):
    pass


@dataclass(frozen=True)
class VariantUnion:
    tag: str
    tag_type: str
    members: tuple
    tag_names: tuple = ()

    @property
    def explicit(self):
        return bool(self.tag_names)


@dataclass(frozen=True)
class OptionField:
    field: str
    type: str
    name: str
    default: str | None
    count: str | None
    item: str | None
    enum: "Enum | None" = None
    default_constant: str | None = None
    element: "OptionStruct | None" = None
    optional: bool = False
    doc: str | None = None
    tag: str | None = None
    union: tuple = ()
    wrapper: str | None = None
    struct_class: str | None = None
    nullable: bool = False
    variant: VariantUnion | None = None
    shape: str | None = None
    path: bool = False
    parallel: str | None = None


@dataclass(frozen=True)
class ElementField:
    field: str
    type: str
    name: str
    enum: "Enum | None" = None
    optional: bool = False
    default_constant: int | None = None
    nullable: bool = False
    variant: VariantUnion | None = None
    count: str | None = None
    channels: str | None = None


@dataclass(frozen=True)
class OptionStruct:
    c_type: str
    api_version: str
    fields: tuple
    native: tuple = ()


@dataclass(frozen=True)
class CallbackField:
    field: str
    type: str
    name: str
    count: str | None = None
    fields: tuple = ()
    handle: "Output | None" = None
    handle_map: str | None = None


@dataclass(frozen=True)
class StructField:
    field: str
    type: str
    key: str
    count: str | None = None
    item: str | None = None
    fields: tuple = ()
    variant: VariantUnion | None = None
    converter: str | None = None
    channels: str | None = None
    enum: "Enum | None" = None


@dataclass(frozen=True)
class Snapshot:
    key: str
    count: str
    count_short: str
    count_type: str
    count_options: str
    count_api_version: str
    copy: str
    copy_short: str
    copy_options: str
    copy_api_version: str
    index: str
    struct: str
    converter: str


@dataclass(frozen=True)
class CopyAll:
    count: str
    count_short: str
    item_short: str
    count_options: str
    count_api_version: str
    count_type: str
    count_out: bool
    fields: tuple
    index: str
    item: str


@dataclass(frozen=True)
class Arg:
    name: str
    type: str
    default: str | None = None
    enum: "Enum | None" = None


@dataclass(frozen=True)
class Struct:
    name: str
    c_type: str
    var: str
    converter: str
    fields: tuple
    release: bool = True
    api_version: str | None = None
    plain: bool = False
    release_converter: str | None = None
    level: int = 0


@dataclass(frozen=True)
class Enum:
    name: str
    c_type: str
    members: tuple
    c_names: tuple = ()
    shared: bool = False
    defines: str | None = None
    flags: bool = False


@dataclass(frozen=True)
class Output:
    struct: str | None
    var: str
    key: str
    enum: Enum | None = None
    c_type: str | None = None
    wrapper: str | None = None
    converter: str | None = None
    length_type: str = "int32_t"
    api_version: str | None = None
    retry: bool = False
    sized_by: str | None = None


@dataclass(frozen=True)
class Chunk:
    field: str
    signal: str
    info: str
    fields: tuple
    params: tuple = ()
    result: str | None = None
    proceed: str | None = None
    stop: str | None = None
    complete: str | None = None
    capacity: str | None = None


@dataclass(frozen=True)
class Function:
    name: str
    kind: str
    options_struct: str
    api_version: str
    short_name: str
    godot_name: str
    options: tuple
    callback: tuple
    callback_info: str | None
    out: Output | None
    return_enum: Enum | None = None
    options_class: str = ""
    async_result: bool = False
    signal: str | None = None
    callback_result: bool = False
    args: tuple | None = None
    null_result: str | None = None
    off_thread: bool = False
    release_handle: str | None = None
    outs: tuple = ()
    eos_function: str = ""
    unwrap: bool = False
    extra_args: tuple = ()
    platform: bool = False
    free: bool = False
    chunks: tuple = ()
    snapshot: Snapshot | None = None
    note: str | None = None
    string_buffer: Output | None = None
    flatten: tuple = ()
    copy_all: CopyAll | None = None

    @property
    def params(self):
        params = []
        for option in self.options:
            params += option.element.fields if option.type == "struct" else [option]
        return tuple(params)


@dataclass(frozen=True)
class Owner:
    eos_prefix: str
    handle_type: str | None
    godot_prefix: str | None = None
    wrapper: str | None = None

    @property
    def is_handle(self):
        return self.wrapper is not None

    def godot_name(self, short_name):
        return short_name if self.is_handle else f"{self.godot_prefix}_{short_name}"


@dataclass(frozen=True)
class Handle:
    c_type: str
    eos_prefix: str
    wrapper: str
    header: str
    release: str
    functions: tuple

    @property
    def snake_name(self):
        return snake(self.wrapper.removeprefix("EOSG"))


@dataclass(frozen=True)
class Transfer:
    c_type: str
    wrapper: str
    eos_prefix: str
    filename_length: str
    header: str

    @property
    def snake_name(self):
        return snake(self.wrapper.removeprefix("EOSG"))


@dataclass(frozen=True)
class Constant:
    name: str
    type: str
    value: str


@dataclass(frozen=True)
class Interface:
    name: str
    handle: str
    godot_prefix: str
    constants: tuple
    enums: tuple
    structs: tuple
    functions: tuple
    manual_members: tuple = ()
    manual_functions: tuple = ()
    manual: tuple = ()
    handles: tuple = ()
    transfers: tuple = ()
    getter: str | None = None
    parent: str | None = None
    header: str = ""
    shared_enums: tuple = ()

    @property
    def eos_prefix(self):
        return f"EOS_{self.name}"

    @property
    def gd_interface_class(self):
        return f"{self.name}Interface"

    @property
    def anticheat_handles(self):
        return f"{self.godot_prefix.removesuffix('_interface')}_handles"

    @property
    def signal_names(self):
        names = [f.signal for f in self.all_functions if f.kind == "notify"]
        return tuple(sorted(names))

    @property
    def all_functions(self):
        return (*self.functions, *(f for h in self.handles for f in h.functions))

    @property
    def struct_classes(self):
        return tuple(sorted({(o.struct_class, o.element) for f in self.functions for o in f.options if o.struct_class}, key=lambda c: c[0]))

    @property
    def wrappers(self):
        outs = [f.out for f in self.all_functions if f.kind == "handle"]
        outs += [c.handle for f in self.all_functions for c in f.callback if c.handle]
        return tuple(sorted({o.converter: o for o in outs}.values(), key=lambda o: o.converter))


def wrapper_class(sdk, c_type):
    if c_type in CALLBACK_HANDLE_TYPES:
        return "EOSG" + c_type.removeprefix("EOS_")
    match = HANDLE_TYPE.fullmatch(c_type)
    if not match or c_type == "EOS_HPlatform" or not any(f.name.endswith("_Release") and [p.type for p in f.params] == [c_type]
                                                         for f in sdk.functions.values()):
        return None
    return "EOSG" + c_type.split("_H", 1)[1] if c_type.startswith("EOS_H") else "EOSG" + c_type.rsplit("_H", 1)[1]


def _unmapped_enum(sdk, c_type):
    return c_type in sdk.enums and c_type not in SCALARS


def _buffer_length(sdk, prefix, declaration, name, given, where):
    if isinstance(given, int) and not isinstance(given, bool):
        if given <= 0:
            raise SpecError(f"{where}: buffer_length must be a positive starting size or the name of a size define")
        return given
    if given is not None and not isinstance(given, str):
        raise SpecError(f"{where}: buffer_length must be a positive starting size or the name of a size define")
    if given:
        sdk.define(given)
        return given
    named = sorted({d for d in BUFFER_SIZE.findall(" ".join(declaration.doc)) if d in sdk.defines})
    if len(named) == 1:
        return named[0]
    noun = re.sub(r"By\w+$", "", name.removeprefix("Get"))
    fallback = f"{prefix.upper()}_{noun.upper()}_MAX_LENGTH"
    if fallback in sdk.defines:
        return fallback
    raise SpecError(f"{where}: the SDK names no buffer size define for {declaration.name}, add buffer_length")


def _buffer_output(var, key, length, length_type):
    return Output(None, var, key, c_type=str(length), length_type=length_type, retry=isinstance(length, int))


def _take(table, where, required=(), optional=()):
    if not isinstance(table, dict):
        raise SpecError(f"{where}: expected a table")
    unknown = sorted(set(table) - set(required) - set(optional))
    if unknown:
        raise SpecError(f"{where}: unknown keys {unknown}")
    missing = [k for k in required if k not in table]
    if missing:
        raise SpecError(f"{where}: missing keys {missing}")
    return [table.get(k) for k in (*required, *optional)]


def _ordered(fields, is_array):
    local = [f for f in fields if f.name == LOCAL_USER]
    scalars = [f for f in fields if f.name != LOCAL_USER and not is_array(f)]
    arrays = [f for f in fields if f.name != LOCAL_USER and is_array(f)]
    return local + scalars + arrays


def _count_partner(fields, index, where):
    candidates = [fields[i] for i in (index - 1, index + 1)
                  if 0 <= i < len(fields) and fields[i].name.endswith("Count") and fields[i].type in COUNT_TYPES]
    named = [c for c in candidates if c.name in (f"{fields[index].name}Count", f"{singular(fields[index].name)}Count")]
    candidates = named or candidates
    if len(candidates) != 1:
        raise SpecError(f"{where}.{fields[index].name}: expected exactly one adjacent count field, found {len(candidates)}")
    return candidates[0]


def _pair_arrays(fields, is_array, where, parallel=None):
    counts = {}
    for i, field in enumerate(fields):
        if is_array(field):
            counts[field.name] = _count_partner(fields, i, where)
    sharing = {}
    for name, count in counts.items():
        sharing.setdefault(count.name, []).append(name)
    for count, names in sharing.items():
        if len(names) == 1:
            continue
        owners = [n for n in names if count in (f"{n}Count", f"{singular(n)}Count")]
        if len(owners) != 1 or parallel is None:
            raise SpecError(f"{where}: {names} share {count}, which only arrays of Options can do, and only when it is named after one of them")
        parallel.update({n: owners[0] for n in names if n != owners[0]})
    used = {c.name for c in counts.values()}
    return [f for f in fields if f.name not in used], counts


def _pair_bytes(fields, where):
    lengths = {}
    for i, field in enumerate(fields):
        if field.type != BYTES_TYPE:
            continue
        names = {field.name + suffix for suffix in BYTES_LENGTH_SUFFIXES}
        partners = [fields[j] for j in (i - 1, i + 1)
                    if 0 <= j < len(fields) and fields[j].name in names and fields[j].type in COUNT_TYPES]
        if len(partners) != 1:
            raise SpecError(f"{where}.{field.name}: expected a byte buffer next to its {field.name}LengthBytes field")
        lengths[field.name] = partners[0]
    used = {p.name for p in lengths.values()}
    return [f for f in fields if f.name not in used], lengths


def _named_api_version(sdk, iface_name, struct_name, suffix):
    if struct_name.startswith(f"EOS_{iface_name}_"):
        short = struct_name[len(f"EOS_{iface_name}_"):]
        short = short[:-len(suffix)] if suffix and short.endswith(suffix) else short
        names = [f"EOS_{iface_name.upper()}_{short.upper()}_API_LATEST", f"EOS_{iface_name.upper()}_{struct_name[len(f'EOS_{iface_name}_'):].upper()}_API_LATEST"]
    elif (match := STRUCT_NAME.fullmatch(struct_name)) and suffix and match.group(2).endswith(suffix):
        names = [f"EOS_{match.group(1).upper()}_{match.group(2)[:-len(suffix)].upper()}_API_LATEST"]
    else:
        names = [f"{struct_name.upper()}_API_LATEST"]
    return next((n for n in names if n in sdk.defines), None)


def _canonical_define(sdk, name):
    seen = set()
    while name in sdk.defines and re.fullmatch(r"EOS_\w+", sdk.defines[name]) and name not in seen:
        seen.add(name)
        name = sdk.defines[name]
    return name


def _api_version(sdk, iface_name, struct_name, suffix=""):
    commented = sdk.struct(struct_name).api_version
    named = _named_api_version(sdk, iface_name, struct_name, suffix)
    if commented and named and _canonical_define(sdk, commented) != _canonical_define(sdk, named):
        return named
    define = _canonical_define(sdk, commented or named) if commented or named else None
    if define is None:
        raise SpecError(f"{struct_name}: no EOS_*_API_LATEST define is named in its ApiVersion comment or after the struct")
    sdk.define(define)
    return define


def _struct_pointer(sdk, type_, const=True):
    name = type_.removeprefix("const ")
    if (const and name == type_) or not (name.startswith("EOS_") and name.endswith("*")) or name.endswith("**"):
        return None
    name = name[:-1]
    return name if name in sdk.structs else None


def _counted_structs(sdk, fields):
    def counted(i):
        return any(0 <= j < len(fields) and fields[j].name.endswith("Count") and fields[j].type in COUNT_TYPES
                   for j in (i - 1, i + 1))
    return {f.name for i, f in enumerate(fields) if _struct_pointer(sdk, f.type) and counted(i)}


def _sample_buffers(fields, where):
    by_name = {f.name: f for f in fields}
    found = {}
    for field in fields:
        if field.type not in SAMPLE_TYPES:
            continue
        count, channels = by_name.get(f"{field.name}Count"), by_name.get(SAMPLE_CHANNELS)
        if not count or not channels or count.type != "uint32_t" or channels.type != "uint32_t":
            raise SpecError(f"{where}.{field.name}: expected int16_t samples next to a uint32_t {field.name}Count and a uint32_t {SAMPLE_CHANNELS} field")
        found[field.name] = (count.name, channels.name)
    return found


def _option_struct(sdk, iface_name, struct_name, enums, nested=None, where="", explicit=False):
    optional, defaults, nullable, skip, native = nested or ((), {}, (), (), {})
    fields = []
    struct = sdk.struct(struct_name)
    unknown = sorted(set(skip) - {f.name for f in struct.fields})
    if unknown:
        raise SpecError(f"{where}: skip {unknown} are not fields of {struct_name}")
    field_types = {f.name: f.type for f in struct.fields}
    for name in native:
        if field_types.get(name) != "void*":
            raise SpecError(f"{where}: native {name!r} is not a void* field of {struct_name}")
    skip = (*skip, *native)
    unions = _variant_unions(sdk, struct.fields, struct_name, explicit)
    samples = _sample_buffers(struct.fields, struct_name)
    counted = {count for count, _ in samples.values()}
    for field in _without_tags(struct.fields, unions):
        if field.name in SKIPPED_OPTION_FIELDS or field.name in skip or (field.name.startswith("Reserved") and field.type == "void*"):
            continue
        if field.name in counted:
            continue
        if field.name in samples:
            count, channels = samples[field.name]
            fields.append(ElementField(field.name, "samples", snake(field.name), count=count, channels=channels))
            continue
        if field.name in unions:
            fields.append(ElementField(field.name, "variant", snake(field.name), variant=unions[field.name]))
            continue
        if field.type in enums:
            fields.append(ElementField(field.name, "enum", snake(field.name), enums[field.type]))
            continue
        if _unmapped_enum(sdk, field.type):
            raise SpecError(f"{struct_name}.{field.name}: add {field.type} to the enums list of the spec")
        if _unmapped_enum(sdk, sdk.resolve(field.type)):
            raise SpecError(f"{struct_name}.{field.name}: add {field.type} to the shared_enums of the spec")
        kind = _kind(sdk, field.type, ELEMENT_KINDS)
        if kind is None:
            raise SpecError(f"{struct_name}.{field.name}: unsupported option element type {field.type!r}")
        fields.append(ElementField(field.name, kind, snake(field.name)))
    by_name = {f.field: f for f in fields}
    for name in optional:
        if name not in by_name or by_name[name].type not in OPTIONAL_ELEMENT_TYPES:
            raise SpecError(f"{where}: optional {name!r} is not a string or user id field of {struct_name}")
    for name, value in defaults.items():
        if name not in by_name or by_name[name].type not in ("bool", *INTEGER_ELEMENT_TYPES):
            raise SpecError(f"{where}: defaults {name!r} is not an integer, enum or EOS_Bool field of {struct_name}")
        if isinstance(value, bool) != (by_name[name].type == "bool") or not isinstance(value, int):
            raise SpecError(f"{where}: defaults {name!r} must be true or false for an EOS_Bool field, and an integer otherwise")
    for name in nullable:
        if name not in optional or by_name[name].type != "string":
            raise SpecError(f"{where}: nullable {name!r} is not an optional string field of {struct_name}")
    fields = [replace(f, optional=f.field in optional, default_constant=defaults.get(f.field), nullable=f.field in nullable) for f in fields]
    versioned = any(f.name == "ApiVersion" for f in struct.fields)
    return OptionStruct(struct_name, _api_version(sdk, iface_name, struct_name) if versioned else None, tuple(fields), tuple(sorted(native.items())))


def _native(native, where):
    if native is None:
        return {}
    if not isinstance(native, dict) or not all(isinstance(v, str) and NATIVE_FUNCTION.fullmatch(v) for v in native.values()):
        raise SpecError(f"{where}: native must map Struct.Field names to the eosg_* C++ function that returns their value")
    return native


def _split_nested(names):
    top, nested = [], {}
    for name in names:
        struct, _, field = name.partition(".")
        if field:
            nested.setdefault(struct, []).append(field)
        else:
            top.append(name)
    return top, nested


def _options(sdk, iface_name, struct_name, local_user_defaults, defaults, optional, docs, constants, enums, where, skip=(), classes=None,
             nullable=(), explicit=False, native=None):
    optional, nested_optional = _split_nested(optional)
    nullable, nested_nullable = _split_nested(nullable)
    skip, nested_skip = _split_nested(skip)
    native = native or {}
    top_native, nested_native = _split_nested(native)
    if top_native:
        raise SpecError(f"{where}: native only applies to fields of a struct option (Struct.Field), not {top_native}")
    nested_native = {struct: {field: native[f"{struct}.{field}"] for field in fields_} for struct, fields_ in nested_native.items()}
    top_defaults, nested_defaults = _split_nested(defaults)
    nested_defaults = {struct: {field: defaults[f"{struct}.{field}"] for field in fields_} for struct, fields_ in nested_defaults.items()}
    defaults = {name: defaults[name] for name in top_defaults}
    struct = sdk.struct(struct_name)
    for name in skip:
        if name not in {f.name for f in struct.fields}:
            raise SpecError(f"{where}: skip {name!r} is not a field of {struct_name}")
    unions = _variant_unions(sdk, struct.fields, struct_name, explicit)
    fields = [f for f in _without_tags(struct.fields, unions)
              if f.name not in SKIPPED_OPTION_FIELDS and not f.name.endswith("_DEPRECATED") and f.name not in skip]
    fields, lengths = _pair_bytes(fields, struct_name)
    struct_arrays = _counted_structs(sdk, fields)
    is_array = lambda f: _kind(sdk, f.type, ARRAYS.values(), ARRAYS) or f.name in struct_arrays
    parallel = {}
    fields, counts = _pair_arrays(fields, is_array, struct_name, parallel)
    counts.update(lengths)
    by_name = {f.name: f for f in fields}
    for name in local_user_defaults:
        if name not in by_name or by_name[name].type not in USER_ID_TYPES:
            raise SpecError(f"{where}: local_user_defaults {name!r} is not a user id field of {struct_name}")
    for name, constant in defaults.items():
        if name not in by_name:
            raise SpecError(f"{where}: defaults {name!r} is not a field of {struct_name}")
        if isinstance(constant, bool) != (by_name[name].type == "EOS_Bool"):
            raise SpecError(f"{where}: defaults {name!r} must be true or false for an EOS_Bool field, and only there")
        if not isinstance(constant, int) and constant not in constants:
            raise SpecError(f"{where}: defaults {name!r} uses {constant!r}, which is neither an integer nor in the constants table")
    for name in optional:
        field_type = sdk.resolve(by_name[name].type) if name in by_name else None
        if name not in by_name or _kind(sdk, field_type, OPTIONAL_KINDS) is None and not _struct_pointer(sdk, field_type, const=False):
            raise SpecError(f"{where}: optional {name!r} is not a string, user id, vector, quaternion or struct field of {struct_name}")
    if not isinstance(docs, dict):
        raise SpecError(f"{where}: docs must map Options fields to their doc line, use note for the function")
    for name in docs:
        if name not in by_name:
            raise SpecError(f"{where}: docs {name!r} is not a field of {struct_name}")
    for name in nullable:
        if name not in optional or sdk.resolve(by_name[name].type) != "const char*":
            raise SpecError(f"{where}: nullable {name!r} is not an optional string field of {struct_name}")
    is_struct = lambda name: name in by_name and name not in struct_arrays and _struct_pointer(sdk, by_name[name].type, const=False)
    for name in (*nested_optional, *nested_defaults, *nested_nullable, *nested_skip, *nested_native):
        if not is_struct(name):
            raise SpecError(f"{where}: {name!r} in a nested key is not a struct field of {struct_name}")
    classes = classes or {}
    for name in classes:
        if not is_struct(name):
            raise SpecError(f"{where}: classes {name!r} is not a struct field of {struct_name}")
    for name in (*nested_defaults, *nested_nullable):
        if name not in classes:
            raise SpecError(f"{where}: nested defaults and nullable only apply to struct fields with a classes entry, not {name!r}")
    options = []
    for field in _ordered(fields, is_array):
        if field.name in unions:
            options.append(OptionField(field.name, "variant", snake(field.name), None, None, None, variant=unions[field.name]))
            continue
        if field.type == "union":
            options.append(_union_option(field, by_name, enums, struct_name))
            continue
        kind = (_kind(sdk, field.type, OPTION_KINDS) or _kind(sdk, field.type, ARRAYS.values(), ARRAYS) or ("bytes" if field.name in lengths else None)
                or ("handle" if wrapper_class(sdk, field.type) else None))
        element_name = None if kind else _struct_pointer(sdk, field.type, const=field.name in struct_arrays)
        nested = (nested_optional.get(field.name, ()), nested_defaults.get(field.name, {}), nested_nullable.get(field.name, ()),
                  nested_skip.get(field.name, ()), nested_native.get(field.name, {}))
        element = _option_struct(sdk, iface_name, element_name, enums, nested, where, explicit) if element_name else None
        if element:
            kind = "struct_array" if field.name in struct_arrays else "struct"
        if kind == "struct" and field.name in optional and any(f.type == "variant" for f in element.fields):
            raise SpecError(f"{struct_name}.{field.name}: an optional struct cannot hold a value union, whose type check would fail while it is unset")
        if kind == "struct_array" and element.native:
            raise SpecError(f"{struct_name}.{field.name}: native only applies to a single struct option, not an array of {element_name}")
        if kind == "struct_array" and any(f.type not in ARRAY_ELEMENT_TYPES for f in element.fields):
            raise SpecError(f"{struct_name}.{field.name}: unsupported field type in an array of {element_name}")
        enum = enums.get(field.type)
        if enum:
            kind = "enum"
        elif _unmapped_enum(sdk, field.type):
            raise SpecError(f"{struct_name}.{field.name}: add {field.type} to the enums list of the spec")
        elif kind is None and _unmapped_enum(sdk, sdk.resolve(field.type)):
            raise SpecError(f"{struct_name}.{field.name}: add {field.type} to the shared_enums of the spec")
        if kind is None:
            raise SpecError(f"{struct_name}.{field.name}: unsupported option type {field.type!r}")
        name = snake(wrapper_class(sdk, field.type).removeprefix("EOSG") if kind == "handle" else field.name)
        default = "local_user" if field.name == LOCAL_USER or field.name in local_user_defaults else None
        if default and kind not in USER_ID_TYPES.values():
            raise SpecError(f"{struct_name}.{field.name}: only user id fields can default to the local user")
        default_constant = defaults.get(field.name)
        if isinstance(default_constant, bool):
            raise SpecError(f"{struct_name}.{field.name}: boolean fields default to false, like a zeroed SDK struct")
        if (default_constant is not None and kind not in CONSTANT_DEFAULT_TYPES
                and not (kind == "enum" and isinstance(default_constant, int))):
            raise SpecError(f"{struct_name}.{field.name}: only integer fields can default to a constant, and enum fields to an integer")
        count = counts[field.name].name if field.name in counts else None
        item = (singular(name) if singular(name) != name else f"{name}_item") if count and kind != "bytes" else None
        options.append(OptionField(field.name, kind, name, default, count, item, enum,
                                   default_constant, element, field.name in optional, docs.get(field.name),
                                   wrapper=wrapper_class(sdk, field.type), struct_class=classes.get(field.name),
                                   nullable=field.name in nullable, parallel=snake(parallel[field.name]) if field.name in parallel else None))
    return tuple(options)


def _union_option(field, by_name, enums, struct_name):
    where = f"{struct_name}.{field.name}"
    tag = by_name.get(f"{field.name}Type")
    enum = enums.get(tag.type) if tag else None
    if enum is None:
        raise SpecError(f"{where}: a union needs an enum field {field.name}Type listed in the enums list of the spec")
    names = dict(zip((name for name, _ in enum.members), enum.c_names))
    members = []
    for member in field.members:
        kind = SCALARS.get(member.type)
        if kind not in UNION_MEMBER_TYPES:
            raise SpecError(f"{where}.{member.name}: unsupported union member type {member.type!r}")
        if member.name not in names:
            raise SpecError(f"{where}.{member.name}: no {enum.c_type} member named {member.name}")
        members.append((f"{enum.c_type}::{names[member.name]}", member.name, kind))
    return OptionField(field.name, "union", snake(field.name), None, None, None, tag=tag.name, union=tuple(members))


def _out_key(name):
    return snake(re.sub(r"^b?Out", "", name))


def _buffer_key(name, buffer):
    return snake(re.sub(r"By\w+$", "", name.removeprefix("Get"))) if buffer.name == "OutBuffer" else _out_key(buffer.name)


def _handle_output(sdk, snake_name, c_type, var, key=None):
    wrapper = wrapper_class(sdk, c_type)
    short = snake(wrapper.removeprefix("EOSG"))
    return Output(None, var, key or short, c_type=c_type, wrapper=wrapper, converter=f"eosg_{snake_name}_{short}_to_wrapper")


def _callback(sdk, iface_name, snake_name, info_name, enums, inputs=None, skip=(), where="", lengths_kept=False):
    struct = sdk.struct(info_name)
    unknown = sorted(set(skip) - {f.name for f in struct.fields})
    if unknown:
        raise SpecError(f"{where}: callback_skip {unknown} are not fields of {info_name}")
    fields = [f for f in struct.fields if f.name not in SKIPPED_CALLBACK_FIELDS and not f.name.endswith("_DEPRECATED") and f.name not in skip]
    paired, lengths = _pair_bytes(fields, info_name)
    fields = fields if lengths_kept else paired
    element = lambda f: _struct_pointer(sdk, f.type, const=False)
    struct_arrays = _counted_structs(sdk, fields)
    is_array = lambda f: _kind(sdk, f.type, OUTPUT_ARRAY_KINDS, ARRAYS) or f.name in struct_arrays
    fields, counts = _pair_arrays(fields, is_array, info_name)
    result = []
    for field in _ordered(fields, is_array):
        if field.name in lengths:
            result.append(CallbackField(field.name, "bytes", snake(field.name), lengths[field.name].name))
            continue
        if element(field) and field.name not in struct_arrays and (field.name, field.type) in (inputs or ()):
            result.append(CallbackField(field.name, "echo", snake(field.name)))
            continue
        if element(field) and field.name not in struct_arrays:
            result.append(CallbackField(field.name, "struct", snake(field.name), None, _element_fields(sdk, element(field), enums)))
            continue
        if element(field):
            result.append(CallbackField(field.name, "struct_array", snake(field.name), counts[field.name].name,
                                        _element_fields(sdk, element(field), enums)))
            continue
        if is_array(field):
            result.append(CallbackField(field.name, _kind(sdk, field.type, OUTPUT_ARRAY_KINDS, ARRAYS), plural(snake(field.name)),
                                        counts[field.name].name))
            continue
        if field.type in enums:
            result.append(CallbackField(field.name, "enum", snake(field.name)))
            continue
        if _unmapped_enum(sdk, field.type):
            raise SpecError(f"{info_name}.{field.name}: add {field.type} to the enums list of the spec")
        if field.type in CALLBACK_HANDLE_TYPES:
            result.append(CallbackField(field.name, "handle", snake(field.name), handle=_handle_output(sdk, snake_name, field.type, field.name)))
            continue
        kind = _kind(sdk, field.type, (*OUTPUT_KINDS, "anticheat_handle"))
        if kind is None:
            raise SpecError(f"{info_name}.{field.name}: unsupported callback type {field.type!r}")
        result.append(CallbackField(field.name, kind, snake(field.name), handle_map=f"{snake_name}_handles" if kind == "anticheat_handle" else None))
    return tuple(result)


def _chunk_member(sdk, enum, test, label, where):
    c_names = [m.name for m in sdk.enum(enum)]
    found = [c for c, name in zip(c_names, _member_names(c_names)) if test(name)]
    if len(found) != 1:
        raise SpecError(f"{where}: expected one {label} member in {enum}, found {len(found)}")
    return found[0]


def _chunks(sdk, iface_name, snake_name, struct_name, enums, where):
    chunks = []
    for field in sdk.struct(struct_name).fields:
        signature = sdk.signatures.get(field.type)
        if signature is None:
            continue
        at = f"{where}.{field.name}"
        if not field.name.endswith(CHUNK_SUFFIX):
            raise SpecError(f"{at}: expected a callback field named *{CHUNK_SUFFIX}")
        fields = _callback(sdk, iface_name, snake_name, signature.info, enums, where=at, lengths_kept=True)
        chunk = Chunk(field.name, snake(field.name.removesuffix(CHUNK_SUFFIX)), signature.info, fields,
                      tuple((p.type, lower_first(p.name)) for p in signature.params))
        types = tuple(p.type for p in signature.params)
        if signature.result == "void" and not types:
            chunks.append(chunk)
            continue
        if signature.result not in sdk.enums or types not in ((), UPLOAD_PARAMS):
            raise SpecError(f"{at}: unsupported chunk callback {field.type}, expected no result, or an SDK enum result and "
                            f"either no extra parameters or {UPLOAD_PARAMS}")
        member = lambda test, label: _chunk_member(sdk, signature.result, test, label, at)
        chunk = replace(chunk, result=signature.result, proceed=member(lambda n: n.startswith("Continue"), "Continue*"),
                        stop=member(lambda n: n == "CancelRequest", "CancelRequest"))
        if types:
            capacity = [f for f in sdk.struct(signature.info).fields if f.name.endswith("LengthBytes") and f.type == "uint32_t"]
            if len(capacity) != 1:
                raise SpecError(f"{at}: expected one uint32_t *LengthBytes field in {signature.info} for the buffer size")
            chunk = replace(chunk, complete=member(lambda n: n == "CompleteRequest", "CompleteRequest"), capacity=capacity[0].name)
        chunks.append(chunk)
    if sum(1 for c in chunks if c.complete) > 1:
        raise SpecError(f"{where}: {struct_name} has several callbacks that fill an upload buffer, expected at most one")
    return tuple(chunks)


def _variant_unions(sdk, fields, where, explicit=False):
    unions = {}
    for field in fields:
        tag = next((f for f in fields if f.name == f"{field.name}Type"), None) if field.type == "union" else None
        mapping = VARIANT_UNIONS.get(sdk.resolve(tag.type)) if tag else None
        if mapping is None:
            continue
        names = {m.name for m in field.members}
        mapping = {name: tag_value for name, tag_value in mapping.items() if name in names}
        if not mapping:
            raise SpecError(f"{where}.{field.name}: none of the members VARIANT_UNIONS maps for {tag.type} are in the union")
        enum_members = {m.name for m in sdk.enum(sdk.resolve(tag.type))}
        members = []
        for member in (m for m in field.members if m.name in mapping):
            kind = VARIANT_KINDS.get(member.type) or _kind(sdk, member.type, VARIANT_MEMBER_KINDS)
            if kind is None:
                raise SpecError(f"{where}.{field.name}.{member.name}: unsupported union member type {member.type!r}")
            if mapping[member.name] not in enum_members:
                raise SpecError(f"{where}.{field.name}: {tag.type} has no member {mapping[member.name]}")
            members.append((member.name, kind, mapping[member.name]))
        variant_types = [GODOT_TYPES[kind] for _, kind, _ in members]
        if len(set(variant_types)) != len(variant_types):
            raise SpecError(f"{where}.{field.name}: two union members take the same Godot type, so a Variant cannot pick between them")
        c_names = [m.name for m in sdk.enum(sdk.resolve(tag.type))]
        tag_names = tuple(dict(zip(c_names, _member_names(c_names)))[tag] for _, _, tag in members) if explicit else ()
        unions[field.name] = VariantUnion(tag.name, tag.type, tuple(members), tag_names)
    return unions


def _without_tags(fields, unions):
    tags = {u.tag for u in unions.values() if not u.explicit}
    return [f for f in fields if f.name not in tags]


def _scalar_struct_field(sdk, field, enums, where):
    field_type = field.type if field.type in enums else sdk.resolve(field.type)
    if field_type in enums:
        return StructField(field.name, "enum", snake(field.name), enum=enums[field_type])
    if kind := _kind(sdk, field.type, OUTPUT_KINDS):
        return StructField(field.name, kind, snake(field.name))
    if _unmapped_enum(sdk, field_type):
        raise SpecError(f"{where}.{field.name}: add {field_type} to the enums list of the spec")
    return None


def _variant_field(field, unions):
    return StructField(field.name, "variant", snake(field.name), variant=unions[field.name]) if field.name in unions else None


def _element_fields(sdk, struct_name, enums):
    struct = sdk.struct(struct_name)
    unions = _variant_unions(sdk, struct.fields, struct_name)
    samples = _sample_buffers(struct.fields, struct_name)
    fields = [f for f in _without_tags(struct.fields, unions) if f.name not in SKIPPED_OPTION_FIELDS and not f.name.endswith("_DEPRECATED")]
    is_array = lambda f: _kind(sdk, f.type, OUTPUT_ARRAY_KINDS, ARRAYS) is not None
    fields, counts = _pair_arrays(fields, is_array, struct_name)
    result = []
    for field in _ordered(fields, lambda f: is_array(f) or f.name in samples):
        if field.name in samples:
            count, channels = samples[field.name]
            result.append(StructField(field.name, "samples", snake(field.name), count, channels=channels))
            continue
        if is_array(field):
            result.append(StructField(field.name, _kind(sdk, field.type, OUTPUT_ARRAY_KINDS, ARRAYS), snake(field.name), counts[field.name].name))
            continue
        scalar = _variant_field(field, unions) or _scalar_struct_field(sdk, field, enums, struct_name)
        if scalar is None:
            raise SpecError(f"{struct_name}.{field.name}: unsupported array element type {field.type!r}")
        result.append(scalar)
    return tuple(result)


class _Structs:
    def __init__(self, sdk, iface_name, snake_name, enums, handle_prefixes=()):
        self.sdk, self.iface_name, self.snake_name, self.enums = sdk, iface_name, snake_name, enums
        self.handle_prefixes = tuple(f"{p}_" for p in handle_prefixes)
        self.models, self.uses, self.filled = {}, {}, set()

    def use(self, full_name, release, fill=False):
        if full_name not in self.models:
            self.models[full_name] = self._model(full_name)
        if release:
            self.sdk.function(f"{full_name}_Release")
        if fill:
            self.filled.add(full_name)
        self.uses.setdefault(full_name, set()).add(release)
        model = self.models[full_name]
        return model.release_converter if release else model.converter

    def _model(self, full_name):
        sdk, iface_name = self.sdk, self.iface_name
        prefix = f"EOS_{iface_name}_"
        if full_name == f"EOS_{iface_name}":
            short = iface_name
        elif full_name.startswith(prefix):
            short = full_name[len(prefix):]
        elif full_name.startswith(self.handle_prefixes):
            short = full_name[len("EOS_"):]
        else:
            raise SpecError(f"{full_name}: output structs must belong to the {iface_name} interface or one of its handles")
        struct = sdk.struct(full_name)
        unions = _variant_unions(sdk, struct.fields, full_name)
        fields = [f for f in _without_tags(struct.fields, unions) if f.name not in SKIPPED_OPTION_FIELDS and not f.name.endswith("_DEPRECATED")]
        pointer = lambda f: _struct_pointer(sdk, f.type, const=False)
        counts_of = lambda f: (f"{f.name}Count", f"{singular(f.name)}Count")
        struct_arrays = {f.name for i, f in enumerate(fields) if pointer(f) and any(
            0 <= j < len(fields) and fields[j].name in counts_of(f) and fields[j].type in COUNT_TYPES for j in (i - 1, i + 1))}
        is_struct_array = lambda f: f.name in struct_arrays
        is_string_array = lambda f: _kind(sdk, f.type, OUTPUT_ARRAY_KINDS, ARRAYS) is not None
        is_array = lambda f: is_struct_array(f) or is_string_array(f)
        fields, counts = _pair_arrays(fields, is_array, full_name)
        result, level = [], 0
        for field in _ordered(fields, is_array):
            if is_struct_array(field):
                key = plural(snake(field.name))
                element = pointer(field)
                result.append(StructField(field.name, "array", key, counts[field.name].name, singular(key), _element_fields(sdk, element, self.enums)))
            elif is_string_array(field):
                result.append(StructField(field.name, _kind(sdk, field.type, OUTPUT_ARRAY_KINDS, ARRAYS), snake(field.name), counts[field.name].name))
            elif pointer(field):
                converter = self.use(pointer(field), release=False)
                level = max(level, self.models[pointer(field)].level + 1)
                result.append(StructField(field.name, "struct", snake(field.name), converter=converter))
            elif scalar := _variant_field(field, unions) or _scalar_struct_field(sdk, field, self.enums, full_name):
                result.append(scalar)
            else:
                raise SpecError(f"{full_name}.{field.name}: unsupported output field type {field.type!r}")
        var = snake(short)
        return Struct(short, full_name, var, f"eosg_{self.snake_name}_{var}_to_dict", tuple(result), False,
                      release_converter=f"eosg_{self.snake_name}_{var}_to_dict_and_release", level=level)

    def api_version(self, full_name):
        if not any(f.name == "ApiVersion" for f in self.sdk.struct(full_name).fields):
            return None
        return _api_version(self.sdk, self.iface_name, full_name)

    def done(self):
        structs = [replace(m, release=True in self.uses[n], plain=False in self.uses[n], api_version=self.api_version(n) if n in self.filled else None)
                   for n, m in self.models.items()]
        return tuple(sorted(structs, key=lambda s: (s.level, s.release_converter if s.release else s.converter)))


FUNCTION_KEYS = ("local_user_defaults", "defaults", "optional", "docs", "note", "key", "options_class", "buffer_length",
                 "skip", "null_result", "rename", "release_handle", "classes", "nullable", "paths",
                 "platform", "callback_skip", "snapshot", "flatten", "copy_all", "native")
ARGS_FUNCTION_KEYS = ("key", "buffer_length", "null_result", "rename", "unwrap", "note")
PARAM_KINDS = ("string", "product_user_id", "epic_account_id", "anticheat_handle", "union", "int32", "uint32", "uint16", "int64", "uint64",
               "enum", "result", "bool", "float", "variant", "vec3f", "quat", "string_array", "product_user_id_array", "uint32_array",
               "struct_array", "bytes", "struct")


def _spec(table, where, keys):
    _take(table, where, optional=keys)
    return {k: table.get(k) for k in keys}


def _note(note, owner, where):
    if note is None:
        return None
    if not isinstance(note, str) or not note.strip() or "\n" in note:
        raise SpecError(f"{where}: note must be one non-empty line")
    if owner.is_handle:
        raise SpecError(f"{where}: note only applies to interface functions")
    return note


def _function(sdk, owner, iface_name, snake_name, name, table, where, structs, enums, constants):
    eos_name = f"{owner.eos_prefix}_{name}"
    declaration = sdk.function(eos_name)
    params = declaration.params
    handle_type = owner.handle_type
    if handle_type is None:
        if any(OPTIONS_PARAM.fullmatch(p.type) for p in params):
            raise SpecError(f"{eos_name}: functions without an interface handle are only supported without an Options struct")
        return _args_function(sdk, owner, declaration, name, table, where, enums)
    if (not owner.is_handle and declaration.result == "void" and len(params) == 2 and params[0].type == handle_type
            and params[1].type == NOTIFICATION_ID):
        if table:
            raise SpecError(f"{where}: a function that takes only a notification id has no keys")
        short_name = snake(name)
        return Function(name=name, kind="remove_notify", options_struct="", api_version="", short_name=short_name,
                        godot_name=owner.godot_name(short_name), options=(), callback=(), callback_info=None, out=None,
                        args=(Arg("notification_id", "notification_id"),), eos_function=eos_name)
    if params and params[0].type == handle_type and not any(OPTIONS_PARAM.fullmatch(p.type) for p in params[1:]):
        return _args_function(sdk, owner, declaration, name, table, where, enums)
    if len(params) < 2 or params[0].type != handle_type or not OPTIONS_PARAM.fullmatch(params[1].type):
        raise SpecError(f"{eos_name}: expected ({handle_type} Handle, const EOS_*Options* Options, ...)")
    spec = _spec(table, where, FUNCTION_KEYS)
    key, buffer_length = spec["key"], spec["buffer_length"]
    if spec["null_result"] is not None:
        raise SpecError(f"{where}: null_result only applies to functions without an Options struct")
    if owner.is_handle and spec["classes"] is not None:
        raise SpecError(f"{where}: classes does not apply to handle methods, whose Options flatten struct fields")
    options_struct = params[1].type[len("const "):-1]
    api_version = _api_version(sdk, owner.eos_prefix.removeprefix("EOS_"), options_struct, "Options")
    out, callback, callback_info, return_enum, outs, extra_args, chunks = None, (), None, None, [], [], ()
    sized = None
    if (declaration.result == "EOS_EResult" and len(params) >= 4 and params[-1].type == "char*"
            and sdk.struct(options_struct).field(f"{params[-1].name}Length")):
        sized, params = params[-1], params[:-1]
    if (declaration.result in COUNT_RESULTS or declaration.result in enums) and len(params) == 2:
        kind = "count"
        return_enum = enums.get(declaration.result)
    elif declaration.result == "EOS_EResult" and len(params) == 2:
        kind = "result"
    elif declaration.result == "EOS_Bool" and len(params) == 2:
        kind = "bool"
    elif declaration.result == "EOS_EResult" and _is_buffer(params[2:]):
        kind = "buffer"
        key = key or _buffer_key(name, params[2])
        buffer_length = _buffer_length(sdk, owner.eos_prefix, declaration, name, buffer_length, where)
        out = _buffer_output(lower_first(params[2].name), key, buffer_length, params[3].type[:-1])
    elif declaration.result == "EOS_EResult" and len(params) == 3 and wrapper_class(sdk, params[2].type[:-1]):
        kind = "handle"
        out = _handle_output(sdk, snake_name, params[2].type[:-1], lower_first(params[2].name), key)
    elif declaration.result in USER_ID_TYPES and len(params) == 2:
        kind = "id"
        out = Output(None, "", "", None, USER_ID_TYPES[declaration.result])
    elif (declaration.result == "EOS_EResult" and len(params) >= 3 and params[-1].type.endswith("**")
          and params[-1].type[:-2] in sdk.structs and all(SCALARS.get(p.type) in ARG_KINDS for p in params[2:-1])):
        kind = "copy"
        struct_name = params[-1].type[:-2]
        converter = structs.use(struct_name, release=True)
        out = Output(struct_name, lower_first(params[-1].name), key or _out_key(params[-1].name), converter=converter)
        extra_args = [Arg(snake(p.name), SCALARS[p.type], "local_user" if p.name == LOCAL_USER else None) for p in params[2:-1]]
        extra_args = [a if all(b.default for b in extra_args[i:]) else replace(a, default=None) for i, a in enumerate(extra_args)]
    elif (declaration.result == "EOS_EResult" and len(params) == 3 and params[2].type.endswith("*")
          and params[2].type[:-1] in sdk.structs):
        kind = "fill"
        struct_name = params[2].type[:-1]
        converter = structs.use(struct_name, release=False, fill=True)
        out = Output(struct_name, lower_first(params[2].name), key or _out_key(params[2].name), converter=converter,
                     api_version=structs.api_version(struct_name))
    elif declaration.result == "EOS_EResult" and len(params) >= 3 and all(_is_get_param(sdk, p) for p in params[2:]):
        kind = "get"
        if key and len(params) > 3:
            raise SpecError(f"{where}: key only applies to a function with one out parameter")
        outs = []
        for param in params[2:]:
            c_type = param.type[:-1]
            enum = enums.get(c_type)
            if enum is None and _unmapped_enum(sdk, c_type):
                raise SpecError(f"{eos_name}.{param.name}: add {c_type} to the enums list of the spec")
            outs.append(Output(None, lower_first(param.name), key or _out_key(param.name), enum, c_type))
        out = outs[0]
    elif (declaration.result == "EOS_EResult" and len(params) == 4 and params[2].type == "void*" and params[3].type == "uint32_t*"
          and sdk.struct(options_struct).field(f"{params[2].name}SizeBytes")):
        kind = "bytes_out"
        out = Output(None, lower_first(params[2].name), snake(params[2].name), c_type=f"{params[2].name}SizeBytes")
        outs = [out, Output(None, lower_first(params[3].name), snake(params[3].name))]
    elif (declaration.result in ("void", "EOS_EResult", NOTIFICATION_ID) and len(params) == 4 and params[2].type == "void*"
          and params[3].type.removeprefix("const ") in sdk.callbacks):
        kind = "notify" if declaration.result == NOTIFICATION_ID else "async"
        callback_info = sdk.callbacks[params[3].type.removeprefix("const ")]
        inputs = {(f.name, f.type) for f in sdk.struct(options_struct).fields} if kind == "async" and not owner.is_handle else set()
        callback = _callback(sdk, iface_name, snake_name, callback_info, enums, inputs, tuple(spec["callback_skip"] or ()), where)
    elif (wrapper_class(sdk, declaration.result) and not owner.is_handle and len(params) == 4 and params[2].type == "void*"
          and params[3].type.removeprefix("const ") in sdk.callbacks
          and (chunks := _chunks(sdk, iface_name, snake_name, options_struct, enums, where))):
        kind = "transfer"
        callback_info = sdk.callbacks[params[3].type.removeprefix("const ")]
        inputs = {(f.name, f.type) for f in sdk.struct(options_struct).fields}
        callback = _callback(sdk, iface_name, snake_name, callback_info, enums, inputs, tuple(spec["callback_skip"] or ()), where)
        out = Output(None, "request_handle", "", c_type=declaration.result, wrapper=wrapper_class(sdk, declaration.result))
    else:
        raise SpecError(f"{eos_name}: unsupported signature {declaration.result} ({declaration.params_text})")
    string_buffer = None
    if sized:
        if kind not in ("get", "fill"):
            raise SpecError(f"{eos_name}: a string buffer sized by an Options field only follows get or fill out parameters")
        length = _buffer_length(sdk, owner.eos_prefix, declaration, name, buffer_length, where)
        string_buffer = Output(None, lower_first(sized.name), _out_key(sized.name), c_type=str(length), sized_by=f"{sized.name}Length")
        if kind == "get":
            outs.append(string_buffer)
    if spec["buffer_length"] and kind != "buffer" and not sized:
        raise SpecError(f"{where}: buffer_length only applies to functions that fill a string buffer")
    flatten = ()
    if spec["flatten"] is not None:
        if kind != "fill" or not isinstance(spec["flatten"], bool):
            raise SpecError(f"{where}: flatten must be true or false, and only applies to functions that fill a struct")
        if spec["flatten"]:
            model = structs.models[out.struct]
            flatten = tuple(p for f in model.fields for p in (((snake(f.variant.tag), "enum"), (f.key, "variant")) if f.variant else ((f.key, f.type),)))
    if key and kind not in ("copy", "fill", "get", "buffer", "handle"):
        raise SpecError(f"{where}: key only applies to functions with an out parameter")
    if extra_args and owner.is_handle:
        raise SpecError(f"{where}: parameters after the Options struct are not supported in handle methods")
    if spec["platform"] is not None and (kind != "notify" or owner.is_handle or not isinstance(spec["platform"], bool)):
        raise SpecError(f"{where}: platform must be true or false, and only applies to AddNotify functions of an interface")
    if spec["callback_skip"] is not None and kind not in ("async", "notify", "transfer"):
        raise SpecError(f"{where}: callback_skip only applies to functions with a callback")
    snapshot = None
    if spec["snapshot"] is not None:
        if kind != "async" or owner.is_handle:
            raise SpecError(f"{where}: snapshot only applies to async functions of an interface")
        snapshot = _snapshot(sdk, owner, spec["snapshot"], structs, f"{where}.snapshot")
    if kind == "notify" and (owner.is_handle or not name.startswith("AddNotify")):
        raise SpecError(f"{eos_name}: expected a notification function to be named AddNotify* and to belong to an interface")
    options = _options(sdk, iface_name, options_struct, tuple(spec["local_user_defaults"] or ()), spec["defaults"] or {},
                       tuple(spec["optional"] or ()), spec["docs"] or {}, constants, enums, where,
                       (*(spec["skip"] or ()), *(c.field for c in chunks), *((string_buffer.sized_by,) if string_buffer else ())), spec["classes"], tuple(spec["nullable"] or ()), owner.is_handle,
                       _native(spec["native"], where))
    if any(c.complete for c in chunks):
        if any(o.name == "data" for o in options):
            raise SpecError(f"{where}: {options_struct} already has a data field, which would hide the bytes to upload")
        options = (*options, OptionField("Data", "upload", "data", None, None, None, doc=UPLOAD_DOC))
    if spec["platform"] and options:
        raise SpecError(f"{where}: platform only applies to notifications whose Options struct has no fields to fill")
    options = _shaped(options, owner.is_handle)
    if owner.is_handle:
        options = _param_options(options, where)
    paths = set(spec["paths"] or ())
    unknown = sorted(paths - {o.field for o in options if o.type == "string"})
    if unknown:
        raise SpecError(f"{where}: paths {unknown} are not string options of {options_struct}")
    options = tuple(replace(o, path=o.field in paths) for o in options)
    released = None
    if spec["release_handle"] is not None:
        released = next((o for o in options if o.field == spec["release_handle"] and o.type == "anticheat_handle"), None)
        if released is None:
            raise SpecError(f"{where}: release_handle {spec['release_handle']!r} is not an anti-cheat handle field of {options_struct}")
        if kind != "result":
            raise SpecError(f"{where}: release_handle only applies to functions that return an EOS_EResult")
    callback_fields = {f.name for f in sdk.struct(callback_info).fields} if callback_info else set()
    short_name = spec["rename"] or snake(name)
    godot_name = owner.godot_name(short_name)
    signal = f"{owner.godot_prefix}_{snake(name.removeprefix('AddNotify'))}" if kind == "notify" else None
    function = Function(
        name=name,
        kind=kind,
        options_struct=options_struct,
        api_version=api_version,
        short_name=short_name,
        godot_name=godot_name,
        options=options,
        callback=callback,
        callback_info=callback_info,
        out=out,
        return_enum=return_enum,
        options_class=spec["options_class"] or f"{owner.wrapper.removeprefix('EOSG') if owner.is_handle else ''}{name}Options",
        async_result=kind == "async" and declaration.result == "EOS_EResult",
        signal=signal,
        callback_result=kind in ("async", "transfer") or "ResultCode" in callback_fields,
        off_thread=kind == "notify" and off_thread(declaration),
        release_handle=released.name if released else None,
        outs=tuple(outs),
        eos_function=eos_name,
        extra_args=tuple(extra_args),
        platform=bool(spec["platform"]),
        chunks=chunks,
        snapshot=snapshot,
        note=_note(spec["note"], owner, where),
        string_buffer=string_buffer,
        flatten=flatten,
    )
    if owner.is_handle:
        names = [p.name for p in function.params]
        duplicates = sorted({n for n in names if names.count(n) > 1})
        if duplicates:
            raise SpecError(f"{where}: parameters {duplicates} appear more than once once nested structs are flattened")
    return function


def _options_fields(sdk, declaration, where):
    params = declaration.params
    if len(params) < 2 or not OPTIONS_PARAM.fullmatch(params[1].type):
        raise SpecError(f"{where}: {declaration.name} takes no Options struct")
    struct_name = params[1].type[len("const "):-1]
    return struct_name, [f for f in sdk.struct(struct_name).fields if f.name not in SKIPPED_OPTION_FIELDS]


def _snapshot(sdk, owner, table, structs, where):
    count_name, copy_name = _take(table, where, ("count", "copy"))
    match = SNAPSHOT_COUNT.fullmatch(str(count_name))
    if not match:
        raise SpecError(f"{where}: count must name a Get<Items>Count function, whose <Items> names the result key")
    iface_name = owner.eos_prefix.removeprefix("EOS_")
    count = sdk.function(f"{owner.eos_prefix}_{count_name}")
    count_options, count_fields = _options_fields(sdk, count, where)
    if count.result not in COUNT_RESULTS or len(count.params) != 2 or count_fields:
        raise SpecError(f"{where}: {count.name} must return a count and take an Options struct with no fields")
    copy = sdk.function(f"{owner.eos_prefix}_{copy_name}")
    copy_options, copy_fields = _options_fields(sdk, copy, where)
    out = copy.params[-1].type
    if (copy.result != "EOS_EResult" or len(copy.params) != 3 or not out.endswith("**") or out[:-2] not in sdk.structs
            or len(copy_fields) != 1 or copy_fields[0].type != "uint32_t"):
        raise SpecError(f"{where}: {copy.name} must copy one struct by a uint32_t index, its Options struct's only field")
    return Snapshot(snake(match.group(1)), count.name, snake(count_name), count.result, count_options,
                    _api_version(sdk, iface_name, count_options, "Options"), copy.name, snake(copy_name), copy_options,
                    _api_version(sdk, iface_name, copy_options, "Options"), copy_fields[0].name, out[:-2], structs.use(out[:-2], release=True))


def _items_key(name):
    return singular(snake(COPY_ALL_VERSION.sub("", name)))


def _items_name(name):
    version = COPY_ALL_VERSION.search(name)
    items = snake(name[:version.start()] if version else name)
    if not items.endswith(UNCOUNTABLE_ITEMS) and singular(items) == items:
        items = plural(items)
    return f"{items}_{version.group(0).lower()}" if version else items


def _is_count(function):
    if function.args is not None or not SNAPSHOT_COUNT.fullmatch(function.name):
        return False
    if function.kind == "count":
        return function.return_enum is None
    return function.kind == "get" and len(function.outs) == 1 and function.out.c_type in COUNT_TYPES


def _copy_alls(sdk, owner, iface_name, snake_name, tables, parsed, where, structs, enums, constants):
    by_name = {f.name: f for f in parsed}
    snapshots = {n for f in parsed if f.snapshot for n in (f.snapshot.count, f.snapshot.copy)}
    taken = {f.short_name for f in parsed}
    result = []
    for item in parsed:
        table = dict(tables.get(item.name) or {})
        spec = table.pop("copy_all", None)
        spec_where = f"{where}.functions.{item.name}.copy_all"
        match = COPY_ALL_ITEM.fullmatch(item.name)
        if spec is False:
            continue
        shaped = (match and item.args is None and item.kind in COPY_ALL_ITEM_KINDS and not item.extra_args
                  and not (item.out and item.out.retry) and item.eos_function not in snapshots)
        if not shaped:
            if spec is not None:
                raise SpecError(f"{spec_where}: copy_all only applies to Copy<Item>ByIndex, Get<Item>ByIndex and *AtIndex functions with an Options struct "
                                "that copy a struct or handle or return a user id or string, and not to a snapshot's copy function")
            continue
        count_name, field_map = _take(spec if spec is not None else {}, spec_where, optional=("count", "fields"))
        if count_name is None:
            counts = [f for f in parsed if _is_count(f) and _items_key(SNAPSHOT_COUNT.fullmatch(f.name).group(1)) == _items_key(match.group(2))]
            if len(counts) != 1:
                if spec is not None:
                    raise SpecError(f"{spec_where}: no Get<Items>Count function matches {item.name}, name it with count")
                continue
            count = counts[0]
        else:
            count = by_name.get(count_name)
            if count is None or not _is_count(count):
                raise SpecError(f"{spec_where}: count {count_name!r} is not a bound Get<Items>Count function of {owner.eos_prefix} that returns a count")
        if count.eos_function in snapshots:
            continue
        indexes = [o.field for o in item.options if o.type in ("int32", "uint32") and o.field.endswith("Index")]
        if len(indexes) != 1:
            raise SpecError(f"{spec_where}: expected one integer *Index field in {item.options_struct}, found {indexes}")
        index = indexes[0]
        field_map = field_map or {}
        if not isinstance(field_map, dict):
            raise SpecError(f"{spec_where}: fields must map {count.options_struct} fields to {item.options_struct} fields")
        unknown = sorted(set(field_map) - {o.field for o in count.options})
        if unknown:
            raise SpecError(f"{spec_where}: fields {unknown} are not fields of {count.options_struct}")
        count_struct, item_struct = sdk.struct(count.options_struct), sdk.struct(item.options_struct)
        fields = []
        for option in count.options:
            target = field_map.get(option.field, option.field)
            source = item_struct.field(target) if target != index else None
            if option.type not in COPY_ALL_COUNT_KINDS or source is None or source.type != count_struct.field(option.field).type:
                raise SpecError(f"{spec_where}: {count.options_struct}.{option.field} needs a field of the same type in {item.options_struct}, "
                                "map it with fields")
            fields.append((option.field, target))
        table["skip"] = [*(table.get("skip") or ()), index]
        base = _function(sdk, owner, iface_name, snake_name, item.name, table, f"{where}.functions.{item.name}", structs, enums, constants)
        verb, items = match.group(1), _items_name(match.group(2))
        name = f"{verb}All{''.join(p[:1].upper() + p[1:] for p in items.split('_'))}"
        short_name = f"{verb.lower()}_all_{items}"
        if short_name in taken:
            raise SpecError(f"{spec_where}: {short_name} is already the name of a binding")
        taken.add(short_name)
        result.append(replace(
            base, name=name, kind="copy_all", short_name=short_name, godot_name=owner.godot_name(short_name), note=None,
            options_class=f"{owner.wrapper.removeprefix('EOSG') if owner.is_handle else ''}{name}Options",
            copy_all=CopyAll(count.eos_function, count.short_name, item.short_name, count.options_struct, count.api_version,
                             count.out.c_type if count.kind == "get" else sdk.function(count.eos_function).result,
                             count.kind == "get", tuple(fields), index, item.kind)))
    return result


def _param_options(options, where):
    result = []
    for option in options:
        if option.type not in PARAM_KINDS:
            raise SpecError(f"{where}.{option.field}: {option.type} fields are not supported in handle method Options")
        if option.type == "struct" and option.optional:
            raise SpecError(f"{where}.{option.field}: an optional struct cannot be flattened into handle method Options")
        if option.type == "struct":
            unsupported = [f.field for f in option.element.fields if f.type not in PARAM_KINDS]
            if unsupported:
                raise SpecError(f"{where}.{option.field}: fields {unsupported} are not supported in handle method Options")
        result.append(option)
    return tuple(result)


def _shaped(options, plain):
    result = []
    for option in options:
        if option.type == "struct_array":
            fields = option.element.fields
            if plain and sorted(f.field for f in fields) == ["Key", "Value"] and all(f.type == "string" for f in fields):
                option = replace(option, shape="map")
            elif len(fields) == 1 and (plain or fields[0].type == "variant"):
                option = replace(option, shape="list")
        result.append(option)
    return tuple(result)


def _args_function(sdk, owner, declaration, name, table, where, enums):
    spec = _spec(table, where, ARGS_FUNCTION_KEYS)
    key, buffer_length, null_result, unwrap = spec["key"], spec["buffer_length"], spec["null_result"], spec["unwrap"]
    free = owner.handle_type is None
    params = list(declaration.params[0 if free else 1:])
    out_id = params[-1] if params and params[-1].type[:-1] in USER_ID_TYPES and params[-1].type.endswith("*") else None
    if out_id:
        params.pop()
    buffer = _is_buffer(params[-2:]) and params[-2]
    length_type = params[-1].type[:-1] if buffer else None
    if buffer:
        del params[-2:]
    args = []
    for param in params:
        if param.type == "const char*":
            args.append(Arg(snake(param.name), "string"))
            continue
        type_ = param.type.removeprefix("const ")
        if type_ in enums:
            args.append(Arg(snake(param.name), "enum", enum=enums[type_]))
            continue
        if SCALARS.get(type_) not in ARG_KINDS:
            raise SpecError(f"{where}.{param.name}: unsupported parameter type {param.type!r}")
        args.append(Arg(snake(param.name), SCALARS[type_], "local_user" if param.name == LOCAL_USER else None))
    args = [a if all(b.default for b in args[i:]) else Arg(a.name, a.type, enum=a.enum) for i, a in enumerate(args)]
    return_enum = enums.get(declaration.result)
    if (key or buffer_length or unwrap) and not buffer:
        raise SpecError(f"{where}: key, buffer_length and unwrap only apply to functions that fill a string buffer")
    if unwrap is not None and not isinstance(unwrap, bool):
        raise SpecError(f"{where}: unwrap must be true or false")
    if unwrap and key:
        raise SpecError(f"{where}: an unwrapped string buffer returns the string itself and takes no key")
    if null_result is not None and (return_enum is None or null_result not in return_enum.c_names):
        raise SpecError(f"{where}: null_result must name a member of the enum the function returns")
    if buffer and declaration.result == "EOS_EResult":
        key = key or (None if unwrap else _buffer_key(name, buffer))
        buffer_length = _buffer_length(sdk, owner.eos_prefix, declaration, name, buffer_length, where)
        kind, out = "buffer", _buffer_output(lower_first(buffer.name), key or "", buffer_length, length_type)
    elif buffer:
        raise SpecError(f"{where}: a string buffer needs an EOS_EResult return")
    elif out_id and declaration.result == "EOS_EResult":
        kind = "id_result"
        out = Output(None, lower_first(out_id.name), _out_key(out_id.name), None, USER_ID_TYPES[out_id.type[:-1]])
    elif out_id:
        raise SpecError(f"{where}: an out user id needs an EOS_EResult return")
    elif declaration.result in COUNT_RESULTS or return_enum:
        kind, out = "count", None
    elif declaration.result in USER_ID_TYPES:
        kind, out = "id", Output(None, "", "", None, USER_ID_TYPES[declaration.result])
    elif declaration.result == "EOS_Bool":
        kind, out = "bool", None
    elif declaration.result == "EOS_EResult":
        kind, out = "result", None
    elif declaration.result == "const char*":
        kind, out = "string", None
    else:
        raise SpecError(f"{where}: unsupported return type {declaration.result} for a function without an Options struct")
    if free and null_result is not None:
        raise SpecError(f"{where}: null_result only applies to functions that take an interface handle")
    if owner.is_handle:
        args = [Arg(a.name, a.type, enum=a.enum) for a in args]
    short_name = spec["rename"] or snake(name)
    return Function(name=name, kind=kind, options_struct="", api_version="", short_name=short_name,
                    godot_name=owner.godot_name(short_name), options=(), callback=(), callback_info=None, out=out,
                    return_enum=return_enum, args=tuple(args), null_result=null_result, eos_function=declaration.name,
                    unwrap=bool(unwrap), free=free, note=_note(spec["note"], owner, where))


def _release(sdk, c_type, where):
    releases = [f for n, f in sdk.functions.items() if n.endswith("_Release") and len(f.params) == 1 and f.params[0].type == c_type]
    if len(releases) != 1:
        raise SpecError(f"{where}: expected exactly one *_Release function that takes {c_type}, found {len(releases)}")
    return releases[0]


def _members(sdk, prefix, c_type, exclude=()):
    return {n[len(prefix) + 1:] for n, f in sdk.functions.items()
            if n.startswith(f"{prefix}_") and f.params and f.params[0].type == c_type and n not in exclude}


def _getter(sdk, name):
    found = [f for f in sdk.functions.values() if f.result == f"EOS_H{name}" and len(f.params) == 1 and HANDLE_TYPE.fullmatch(f.params[0].type)]
    if len(found) > 1:
        raise SpecError(f"{name}: several functions return EOS_H{name}: {sorted(f.name for f in found)}")
    return found[0] if found else None


def _check_coverage(sdk, prefix, c_type, members, functions, skip, where, manual=None, hand_written="", wired=()):
    manual = {} if manual is None else manual
    if not isinstance(skip, dict) or not all(isinstance(v, str) and v for v in skip.values()):
        raise SpecError(f"{where}: skip must map each function name to the reason it is not bound")
    if not isinstance(manual, dict) or not all(isinstance(v, str) and v for v in manual.values()):
        raise SpecError(f"{where}: manual must map each function name to where the hand-written code exposes it")
    listed, skipped, manual = set(functions), set(skip), set(manual)
    getter_results = {f"EOS_H{n}" for n in wired}
    misplaced = sorted(m for m in manual | listed if sdk.function(f"{prefix}_{m}").result in getter_results)
    if misplaced:
        raise SpecError(f"{where}: {misplaced} get the handle of a wrapped interface, which the generated wiring does, so the spec must not list them")
    deprecated = {m for m in members if DEPRECATED.search(" ".join(sdk.function(f"{prefix}_{m}").doc))}
    for problem, names in (("not functions of", (listed | skipped | manual) - members),
                           ("listed more than once across functions, manual and skip in", (listed & skipped) | (listed & manual) | (skipped & manual)),
                           ("deprecated by the SDK, so skip needs no entry for them, in", skipped & deprecated)):
        if names:
            raise SpecError(f"{where}: {sorted(names)} are {problem} {c_type}")
    unused = sorted(m for m in manual if not re.search(rf"\b{prefix}_{m}\(", hand_written))
    if unused:
        raise SpecError(f"{where}: manual {unused} are not called from the hand-written code in src/")
    getters = {m for m in members if sdk.function(f"{prefix}_{m}").result in {f"EOS_H{n}" for n in wired}}
    covered = listed | skipped | manual | deprecated | getters
    covered |= {f"RemoveNotify{n.removeprefix('AddNotify')}" for n in covered - listed if n.startswith("AddNotify")}
    missing = sorted(members - covered)
    if missing:
        raise SpecError(f"{where}: {missing} of {c_type} are neither generated, nor in manual, nor in skip with a reason")


def _handle(sdk, iface_name, snake_name, c_type, table, where, structs, enums, constants):
    functions, skip = _take(table, where, ("functions",), ("skip",))
    if not wrapper_class(sdk, c_type):
        raise SpecError(f"{where}: {c_type} is not a handle type with its own _Release function")
    release = _release(sdk, c_type, where)
    prefix = release.name.removesuffix("_Release")
    _check_coverage(sdk, prefix, c_type, _members(sdk, prefix, c_type, (release.name,)), functions, skip or {}, where)
    owner = Owner(prefix, c_type, wrapper=wrapper_class(sdk, c_type))
    parsed = [_function(sdk, owner, iface_name, snake_name, f, t, f"{where}.functions.{f}", structs, enums, constants) for f, t in functions.items()]
    parsed += _copy_alls(sdk, owner, iface_name, snake_name, functions, parsed, where, structs, enums, constants)
    return Handle(c_type, prefix, owner.wrapper, release.header, release.name, tuple(sorted(parsed, key=lambda f: f.short_name)))


def _constant(sdk, name, define, where):
    member = next((m for members in sdk.enums.values() for m in members if m.name == define), None)
    if member is not None:
        return Constant(name, "int", member.value)
    value = sdk.define(define)
    if INTEGER.fullmatch(value):
        return Constant(name, "int", value)
    if STRING_LITERAL.fullmatch(value):
        return Constant(name, "String", value)
    raise SpecError(f"{where}.{name}: {define} is {value!r}, only integer and plain string constants are supported")


def _enum_value(text, previous, where):
    if text is None:
        return previous + 1
    match = ENUM_VALUE.fullmatch(text)
    if not match:
        raise SpecError(f"{where}: unsupported enum value {text!r}")
    if match.group(1):
        return 1 << int(match.group(1))
    return int(text, 0)


def _member_names(c_names):
    prefix = os.path.commonprefix(c_names)
    prefix = prefix[:prefix.rfind("_") + 1]
    names = [n[len(prefix):] for n in c_names]
    if all(n == n.upper() for n in names):
        names = ["".join(word.capitalize() for word in n.split("_")) for n in names]
    return names


def _joined(name):
    return re.sub(r"_DEPRECATED$", "Deprecated", name).replace("_", "")


def _enum(sdk, name, c_type, where, join=False, rename=None):
    members = sdk.enum(c_type)
    c_names = [m.name for m in members]
    names = _member_names(c_names)
    names = [_joined(n) if join else re.sub(r"_DEPRECATED$", "Deprecated", n) for n in names]
    rename = rename or {}
    unknown = sorted(set(rename) - set(c_names))
    if unknown:
        raise SpecError(f"{where}.{name}.rename: {unknown} are not members of {c_type}")
    names = [rename.get(c, n) for c, n in zip(c_names, names)]
    result, value = [], -1
    for member, member_name in zip(members, names):
        value = _enum_value(member.value, value, f"{where}.{name}.{member.name}")
        result.append((member_name, value))
    return Enum(name, c_type, tuple(result), tuple(m.name for m in members))


def _define_enum(sdk, name, c_type, prefix, where):
    if sdk.typedefs.get(c_type) not in SHARED_ENUM_BASES:
        raise SpecError(f"{where}.{name}: {c_type} is not an integer typedef")
    c_names = [d for d in sdk.defines if d.startswith(prefix)]
    if not c_names:
        raise SpecError(f"{where}.{name}: no defines start with {prefix}")
    values = [_enum_value(sdk.defines[d], 0, f"{where}.{name}.{d}") for d in c_names]
    return Enum(name, c_type, tuple(zip(_member_names(c_names), values)), tuple(c_names), defines=prefix)


def _flag_enum(sdk, name, prefix, rename, where):
    if not isinstance(name, str) or not re.fullmatch(r"[A-Z][A-Za-z0-9]*", name):
        raise SpecError(f"{where}: name must be the PascalCase name of the enum, since bit-flag defines have no SDK type")
    where = f"{where}.{name}"
    c_names = [d for d in sdk.defines if d.startswith(prefix)]
    if not c_names:
        raise SpecError(f"{where}: no defines start with {prefix}")
    rename = rename or {}
    unknown = sorted(set(rename) - set(c_names))
    if unknown:
        raise SpecError(f"{where}.rename: {unknown} are not defines starting with {prefix}")
    members = []
    for c_name in c_names:
        value = _enum_value(sdk.defines[c_name], 0, f"{where}.{c_name}")
        if value <= 0 or value & (value - 1):
            raise SpecError(f"{where}.{c_name}: {sdk.defines[c_name]} is not a single bit")
        member = rename.get(c_name) or "".join(w.capitalize() for w in c_name[len(prefix):].split("_"))
        members.append((member, value))
    return Enum(name, None, (("None", 0), *members), tuple(c_names), defines=prefix, flags=True)


@dataclass(frozen=True)
class SharedEnums:
    enums: tuple


def _enum_list(sdk, entries, where):
    if not isinstance(entries, list):
        raise SpecError(f"{where}: expected a list of SDK enums")
    result = []
    for value in entries:
        if isinstance(value, dict) and "flags" in value:
            name, prefix, rename = _take(value, where, ("name", "flags"), ("rename",))
            enum = _flag_enum(sdk, name, prefix, rename, where)
            if any(e.name == enum.name for e in result):
                raise SpecError(f"{where}.{enum.name}: another enum is already named {enum.name}")
            result.append(enum)
            continue
        if isinstance(value, str):
            c_type, prefix, join, rename = value, None, None, None
        elif isinstance(value, dict):
            c_type, prefix, join, rename = _take(value, f"{where}.{value.get('type')}", ("type",), ("defines", "join", "rename"))
        else:
            raise SpecError(f"{where}: {value!r} is neither an SDK enum name nor a table")
        name = enum_name(c_type)
        if not re.fullmatch(r"[A-Z][A-Za-z0-9]*", name):
            raise SpecError(f"{where}.{c_type}: cannot name an enum after {c_type}")
        if any(e.name == name for e in result):
            raise SpecError(f"{where}.{c_type}: another enum is already named {name}")
        if prefix is None:
            result.append(_enum(sdk, name, c_type, where, bool(join), rename))
        elif join or rename:
            raise SpecError(f"{where}.{name}: join and rename only apply to SDK enums")
        else:
            result.append(_define_enum(sdk, name, c_type, prefix, where))
    return tuple(result)


def load_shared(path, sdk):
    with open(path, "rb") as f:
        table = tomllib.load(f)
    where = path.name
    (enums,) = _take(table, where, (), ("enums",))
    return SharedEnums(_enum_list(sdk, enums or [], f"{where}.enums"))


def _shared_enum(sdk, name, c_type, where):
    if sdk.resolve(c_type) not in sdk.enums and c_type not in sdk.macro_enums and sdk.typedefs.get(c_type) not in SHARED_ENUM_BASES:
        raise SpecError(f"{where}.{name}: {c_type} is neither an SDK enum nor an integer typedef")
    return Enum(name, c_type, (), (), shared=True)


def spec_name(path):
    with open(path, "rb") as f:
        return tomllib.load(f).get("name")


def load(path, sdk, hand_written="", wired=()):
    with open(path, "rb") as f:
        table = tomllib.load(f)
    where = path.name
    name, functions, handle, prefix, constants, enums, shared_enums, handles, manual, skip, header = _take(
        table, where, ("name", "functions"), ("handle", "prefix", "constants", "enums", "shared_enums", "handles", "manual", "skip", "header"))
    handles = handles or {}
    if header is not None and (handle is not None or handles):
        raise SpecError(f"{where}: header binds functions without an interface handle, so handle and handles do not apply")
    if header is None:
        eos_prefix, handle_type = f"EOS_{name}", f"EOS_H{name}"
        members = _members(sdk, eos_prefix, handle_type)
    else:
        eos_prefix, members = _free_functions(sdk, name, header, where)
        handle_type = None
    _check_coverage(sdk, eos_prefix, handle_type or header, members, functions, skip or {}, where, manual or {}, hand_written, wired)
    snake_name = prefix or snake(name)
    godot_prefix = f"{snake_name}_interface"
    parsed_enums = _enum_list(sdk, enums or [], f"{where}.enums")
    shared = tuple(_shared_enum(sdk, n, c, f"{where}.shared_enums") for n, c in (shared_enums or {}).items())
    by_type = {e.c_type: e for e in (*parsed_enums, *shared)}
    structs = _Structs(sdk, name, snake_name, by_type, [_release(sdk, c, f"{where}.handles.{c}").name.removesuffix("_Release") for c in handles])
    owner = Owner(eos_prefix, handle_type, godot_prefix)
    parsed = [_function(sdk, owner, name, snake_name, f, t, f"{where}.functions.{f}", structs, by_type, set(constants or {}))
              for f, t in functions.items()]
    parsed += _copy_alls(sdk, owner, name, snake_name, functions, parsed, where, structs, by_type, set(constants or {}))
    parsed_handles = tuple(_handle(sdk, name, snake_name, c, t, f"{where}.handles.{c}", structs, by_type, set(constants or {}))
                           for c, t in sorted(handles.items()))
    handle_functions = [f for h in parsed_handles for f in h.functions]
    _check_classes([*parsed, *handle_functions], where)
    manual_members, manual_functions = _manual(path.with_suffix(".gd"), name, parsed, handle_functions)
    getter = _getter(sdk, name)
    return Interface(
        name=name,
        handle=handle or f"s_{lower_first(name)}Interface",
        godot_prefix=godot_prefix,
        constants=tuple(_constant(sdk, n, d, f"{where}.constants") for n, d in (constants or {}).items()),
        enums=parsed_enums,
        structs=structs.done(),
        functions=tuple(sorted(parsed, key=lambda f: f.godot_name)),
        manual_members=manual_members,
        manual_functions=manual_functions,
        manual=tuple(sorted((manual or {}).items())),
        handles=parsed_handles,
        transfers=_transfers(sdk, name, parsed, header or _header(sdk, name, functions)),
        getter=getter.name if getter else None,
        parent=getter.params[0].type if getter else None,
        header=header or _header(sdk, name, functions),
        shared_enums=shared,
    )


TRANSFER_FUNCTIONS = ("GetFileRequestState", "GetFilename", "CancelRequest", "Release")


def _transfers(sdk, name, functions, header):
    transfers = {}
    for function in functions:
        if function.kind != "transfer" or function.out.c_type in transfers:
            continue
        prefix = function.out.c_type.replace("_H", "_", 1)
        for suffix in TRANSFER_FUNCTIONS:
            sdk.function(f"{prefix}_{suffix}")
        length = f"EOS_{name.upper()}_FILENAME_MAX_LENGTH_BYTES"
        sdk.define(length)
        transfers[function.out.c_type] = Transfer(function.out.c_type, function.out.wrapper, prefix, length, header)
    return tuple(sorted(transfers.values(), key=lambda t: t.wrapper))


def _free_functions(sdk, name, header, where):
    names = sorted(n for n, f in sdk.functions.items() if f.header == header)
    if not names:
        raise SpecError(f"{where}: header {header!r} declares no EOS functions")
    prefixed = [n for n in names if n.startswith(f"EOS_{name}_")]
    if prefixed and len(prefixed) != len(names):
        raise SpecError(f"{where}: {header} mixes EOS_{name}_* functions with {sorted(set(names) - set(prefixed))}")
    prefix = f"EOS_{name}" if prefixed else "EOS"
    return prefix, {n[len(prefix) + 1:] for n in names}


def check_handles(sdk, ifaces):
    used = {f.params[0].type for f in sdk.functions.values() if f.params and HANDLE_TYPE.fullmatch(f.params[0].type)}
    bound = {f"EOS_H{i.name}" for i in ifaces} | {h.c_type for i in ifaces for h in i.handles} | {t.c_type for i in ifaces for t in i.transfers}
    for problem, names in (("neither bound by a spec nor listed in UNBOUND_HANDLES", used - bound - set(UNBOUND_HANDLES)),
                           ("listed in UNBOUND_HANDLES but bound by a spec or unused by the SDK", set(UNBOUND_HANDLES) - (used - bound))):
        if names:
            raise SpecError(f"SDK handle types {sorted(names)} are {problem}")


def check_bindings(ifaces, hand_written):
    generated = {f.godot_name for i in ifaces for f in i.functions} | {n for i in ifaces for n in i.signal_names}
    bound = re.findall(r'IEOS_BIND_SIGNAL\((\w+)\)|D_METHOD\("(\w+)"', hand_written)
    twice = sorted({signal or method for signal, method in bound} & generated)
    if twice:
        raise SpecError(f"{twice} are bound by hand-written code in src/ and by the generated code, delete the hand-written bindings")


def _header(sdk, name, functions):
    headers = {sdk.function(f"EOS_{name}_{f}").header for f in functions}
    if len(headers) != 1:
        raise SpecError(f"{name}: its functions come from several SDK headers {sorted(headers)}, expected one")
    return headers.pop()


def _check_classes(functions, where):
    structs = {}
    options_classes = [f.options_class for f in functions if f.args is None]
    twice = sorted({c for c in options_classes if options_classes.count(c) > 1})
    if twice:
        raise SpecError(f"{where}: several functions use the Options classes {twice}")
    for function in functions:
        for option in function.options:
            if not option.struct_class:
                continue
            if option.struct_class in options_classes:
                raise SpecError(f"{where}: class {option.struct_class} is also an Options class")
            if structs.setdefault(option.struct_class, option.element) != option.element:
                raise SpecError(f"{where}: class {option.struct_class} names two different structs")


def _trim(lines):
    while lines and not lines[0].strip():
        lines = lines[1:]
    while lines and not lines[-1].strip():
        lines = lines[:-1]
    return lines


def _manual(path, iface_name, functions, handle_functions=()):
    if not path.exists():
        return (), ()
    where = path.name
    lines = path.read_text(encoding="utf-8").splitlines()
    header = f"class {iface_name}Interface:"
    starts = [i for i, line in enumerate(lines) if line == header]
    if len(starts) != 1:
        raise SpecError(f"{where}: expected exactly one {header!r} line")
    members = _trim(lines[:starts[0]])
    generated_classes = {f.options_class for f in (*functions, *handle_functions)}
    generated_classes |= {o.struct_class for f in functions for o in f.options if o.struct_class}
    for line in members:
        match = MANUAL_CLASS.match(line)
        if match and match.group(1) in generated_classes:
            raise SpecError(f"{where}: class {match.group(1)} is also generated from the spec")
    chunks, docs = [], []
    for line in _trim(lines[starts[0] + 1:]):
        match = MANUAL_FUNCTION.match(line)
        if match:
            chunks.append((match.group(1), [*docs, line]))
            docs = []
        elif MANUAL_DOC.match(line):
            docs.append(line)
        elif not chunks:
            raise SpecError(f"{where}: expected a static func after {header!r}, found {line.strip()!r}")
        else:
            chunks[-1][1].append(line)
    if docs:
        raise SpecError(f"{where}: doc comment {docs[0].strip()!r} is not followed by a static func")
    generated_functions = {f.short_name for f in functions}
    for name, _ in chunks:
        if name in generated_functions:
            raise SpecError(f"{where}: {name} is also generated from the spec")
    return tuple(members), tuple((name, tuple(_trim(body))) for name, body in chunks)
