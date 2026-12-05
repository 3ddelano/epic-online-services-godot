from cpp import (ARRAY_ITEMS, INDENT, MARKER, USER_ID_C_TYPES, Ctx, _fail_null, _id_value, _indent, _to_variant, copy_all_type, explicit_tags,
                 registers_handle)
from kinds import kind as option_kind
from naming import singular, snake


ANTICHEAT_PEER_HANDLES = "anticheat_client_handles"


def snake_var(wrapper):
    return snake(wrapper.removeprefix("EOSG"))


RETURN_TYPES = {"copy": "Dictionary", "fill": "Dictionary", "get": "Dictionary", "count": "int", "result": "int", "id": "String", "async": "Ref<EOSGRequest>",
                "notify": "int64_t", "remove_notify": "void", "bool": "bool", "buffer": "Dictionary", "handle": "Dictionary", "id_result": "Dictionary",
                "bytes_out": "Dictionary", "string": "String"}


def _return_type(function):
    if function.kind == "transfer":
        return f"Ref<{function.out.wrapper}>"
    if function.kind == "copy_all":
        return copy_all_type(function)
    return RETURN_TYPES[function.return_kind]


def _file(lines):
    return "\n".join([MARKER, *lines]) + "\n"


def _guard(ctx, function):
    if ctx.cls == "IEOS":
        return _fail_null(function, ctx.handle, missing_interface_message(ctx.interface), state=True)
    return _fail_null(function, "get_internal()", stale_handle_message(ctx.cls), state=True)


def missing_interface_message(name):
    return f'The {name} interface is not available: create the platform first, or check HPlatform.is_interface_available(\\"{name}\\").'


def stale_handle_message(cls):
    return f"{cls} has no EOS handle, or the platform it came from was released."


def _union_assignments(option):
    lines = []
    for i, (tag_value, member, kind) in enumerate(option.union):
        lines.append(f"{'} else ' if i else ''}if (options.{option.tag} == {tag_value}) {{")
        lines.append(f"{INDENT}options.{option.field}.{member} = {_id_value(kind, option.name)};")
    return [*lines, "}"]


def _callback_lines(field):
    if field.type == "handle":
        return [f'ret["{field.name}"] = {field.handle.converter}(data->{field.field});']
    if field.type == "echo":
        return [f'ret["{field.name}"] = pending.options->get("{field.name}");']
    if field.type == "anticheat_handle" and field.handle_map == ANTICHEAT_PEER_HANDLES:
        return [f'ret["{field.name}"] = IEOS::get_singleton()->_anticheat_peer_handle_to_id(data->{field.field});']
    if field.type == "anticheat_handle":
        return [f'ret["{field.name}"] = IEOS::get_singleton()->_anticheat_handle_to_id(IEOS::get_singleton()->{field.handle_map}, data->{field.field});']
    if field.type == "struct":
        n, item = field.name, f"{field.name}_dict"
        item_lines = _item_lines(item, field.fields, f"data->{field.field}->", "i")
        return [
            "",
            f"if (data->{field.field} != nullptr) {{",
            *_indent([f"Dictionary {item};", *item_lines, f'ret["{n}"] = {item};']),
            "} else {",
            f'{INDENT}ret["{n}"] = Variant();',
            "}",
        ]
    if field.type == "bytes":
        n = f"{field.name}_bytes"
        return [
            "",
            f"PackedByteArray {n};",
            f"{n}.resize(data->{field.count});",
            f"if (data->{field.count} > 0) {{",
            f"{INDENT}memcpy({n}.ptrw(), data->{field.field}, data->{field.count});",
            "}",
            f'ret["{field.name}"] = {n};',
        ]
    if field.type == "struct_array":
        return _struct_array_lines("ret", field.name, f"{singular(field.name)}_dict", f"data->{field.count}", f"data->{field.field}", field.fields)
    if field.type in ARRAY_ITEMS:
        return _array_lines("ret", field.name, f"data->{field.count}", f"data->{field.field}", "i", ARRAY_ITEMS[field.type])
    return [f'ret["{field.name}"] = {_to_variant(field.type, f"data->{field.field}")};']


def _notify_body(function):
    return [
        "Dictionary ret;",
        *(['ret["result_code"] = static_cast<int>(data->ResultCode);'] if function.callback_result else []),
        *(line for f in function.callback for line in _callback_lines(f)),
        f'IEOS::get_singleton()->{"emit_signal_deferred" if function.off_thread else "emit_signal"}("{function.signal}", ret);',
    ]


def _register_notifications(iface, functions):
    lines = [f"void IEOS::{iface.godot_prefix}_register_notifications() {{", f"{INDENT}if ({iface.handle} == nullptr) {{",
             f"{INDENT * 2}return;", f"{INDENT}}}", ""]
    lines += [f'{INDENT}_keep_platform_notification("{f.signal}", {f.godot_name}(Ref<RefCounted>()));' for f in functions]
    return [*lines, "}"]


def _call_and_return(ctx, function):
    eos_function = function.eos_function
    if function.release_handle:
        return [
            "",
            f"EOS_EResult res = {eos_function}({ctx.handle}, &options);",
            "if (res == EOS_EResult::EOS_Success) {",
            f"{INDENT}_anticheat_release_handle({ctx.anticheat_handles}, {function.release_handle});",
            "}",
            "return static_cast<int>(res);",
        ]
    registered = [o.name for o in function.options if o.type == "anticheat_handle"] if registers_handle(function) else []
    if registered:
        return [
            "",
            f"EOS_EResult res = {eos_function}({ctx.handle}, &options);",
            "if (res == EOS_EResult::EOS_Success) {",
            *(f"{INDENT}_anticheat_bind_handle({ctx.anticheat_handles}, {n}, {n}_handle);" for n in registered),
            "}",
            "return static_cast<int>(res);",
        ]
    if function.kind in ("count", "result"):
        return ["", f"return static_cast<int>({eos_function}({ctx.handle}, &options));"]
    if function.kind == "copy_all":
        return ["", *_copy_all_lines(ctx, function)]
    if function.kind == "id":
        return ["", f"return eosg_{function.out.c_type}_to_string({eos_function}({ctx.handle}, &options));"]
    if function.kind == "bool":
        return ["", f"return EOSG_GET_BOOL({eos_function}({ctx.handle}, &options));"]
    if function.kind == "buffer":
        return ["", *_buffer_returns(function, [ctx.handle, "&options"])]
    if function.kind == "handle":
        out = function.out
        return [
            "",
            f"{out.c_type} {out.var} = nullptr;",
            f"EOS_EResult res = {eos_function}({ctx.handle}, &options, &{out.var});",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
            f'ret["{out.key}"] = {out.converter}({out.var});',
            "return ret;",
        ]
    if function.kind == "copy":
        out = function.out
        return [
            "",
            f"{out.struct} *{out.var} = nullptr;",
            f"EOS_EResult res = {eos_function}({', '.join([ctx.handle, '&options', *map(_arg_value, function.extra_args), '&' + out.var])});",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
            f'ret["{out.key}"] = {out.converter}({out.var});',
            "return ret;",
        ]
    if function.kind == "fill":
        out = function.out
        lines = [
            "",
            f"{out.struct} {out.var};",
            f"memset(&{out.var}, 0, sizeof({out.var}));",
            *([f"{out.var}.ApiVersion = {out.api_version};"] if out.api_version else []),
            *_string_buffer_lines(function),
            f"EOS_EResult res = {eos_function}({', '.join([ctx.handle, '&options', '&' + out.var, *_string_buffer_args(function)])});",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
        ]
        if not function.flatten:
            return [*lines, f'ret["{out.key}"] = res == EOS_EResult::EOS_Success ? {out.converter}(&{out.var}) : Variant();', "return ret;"]
        return [
            *lines,
            "if (res == EOS_EResult::EOS_Success) {",
            f"{INDENT}ret.merge({out.converter}(&{out.var}));",
            "} else {",
            *(f'{INDENT}ret["{key}"] = Variant();' for key, _ in function.flatten),
            "}",
            "return ret;",
        ]
    if function.kind == "bytes_out":
        buffer, written = function.outs
        return [
            "",
            f"PackedByteArray {buffer.var};",
            f"{buffer.var}.resize(options.{buffer.c_type});",
            f"uint32_t {written.var} = 0;",
            f"EOS_EResult res = {eos_function}({ctx.handle}, &options, {buffer.var}.ptrw(), &{written.var});",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
            f'ret["{buffer.key}"] = Variant();',
            f'ret["{written.key}"] = 0;',
            "if (res == EOS_EResult::EOS_Success) {",
            f"{INDENT}{buffer.var}.resize(MIN({written.var}, options.{buffer.c_type}));",
            f'{INDENT}ret["{buffer.key}"] = {buffer.var};',
            f'{INDENT}ret["{written.key}"] = {written.var};',
            "}",
            "return ret;",
        ]
    if function.kind == "get":
        values = [out for out in function.outs if not out.sized_by]
        lines = ["", *(f"{out.c_type} {out.var} = {{}};" for out in values), *_string_buffer_lines(function)]
        lines += [
            f"EOS_EResult res = {eos_function}({', '.join([ctx.handle, '&options', *('&' + out.var for out in values), *_string_buffer_args(function)])});",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
        ]
        for out in function.outs:
            if out.sized_by:
                lines.append(f'ret["{out.key}"] = res == EOS_EResult::EOS_Success ? eosg_get_string({out.var}) : String();')
                continue
            result = f"static_cast<int>({out.var})" if out.enum else f"EOSG_GET_BOOL({out.var})" if out.c_type == "EOS_Bool" else out.var
            lines.append(f'ret["{out.key}"] = res == EOS_EResult::EOS_Success ? Variant({result}) : Variant();')
        return [*lines, "return ret;"]
    callback_info = function.callback_info
    fields = [line for f in function.callback for line in _callback_lines(f)]
    if function.kind == "notify":
        call = f"return static_cast<int64_t>({eos_function}({ctx.handle}, &options, nullptr, [](const {callback_info} *data) {{"
        return ["", call, *_indent(_notify_body(function)), "}));"]
    body = [
        "Dictionary ret;",
        'ret["result_code"] = static_cast<int>(data->ResultCode);',
        "IEOS::PendingRequest pending = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);",
        "ERR_FAIL_NULL(pending.request);",
        *fields,
        *(_snapshot_lines(ctx, function.snapshot) if function.snapshot else []),
        "pending.request->complete(ret);",
    ]
    if function.kind == "transfer":
        return _transfer(ctx, function, body)
    request_object = "Ref<RefCounted>(this)" if ctx.ieos else "p_options"
    start = ["", "Ref<EOSGRequest> request;", "request.instantiate();"]
    if not function.async_result:
        call = f"{eos_function}({ctx.handle}, &options, {ctx.ieos}begin_request({request_object}, request), [](const {callback_info} *data) {{"
        return [*start, call, *_indent(body), "});", "", "return request;"]
    call = f"EOS_EResult res = {eos_function}({ctx.handle}, &options, request_id, [](const {callback_info} *data) {{"
    return [
        *start,
        f"void *request_id = {ctx.ieos}begin_request({request_object}, request);",
        call,
        *_indent(body),
        "});",
        "if (res != EOS_EResult::EOS_Success) {",
        f"{INDENT}{ctx.ieos}finish_request(request_id, res);",
        f"{INDENT}Dictionary ret;",
        f'{INDENT}ret["result_code"] = static_cast<int>(res);',
        f"{INDENT}request->complete(ret);",
        "}",
        "",
        "return request;",
    ]


def _copy_all_item(ctx, function):
    out, item = function.out, function.copy_all.item
    skipped = f'WARN_PRINT(vformat("{function.eos_function} skipped index %d: %s", i, EOS_EResult_ToString(res)));'
    if item == "id":
        return [f"ret.append(eosg_{out.c_type}_to_string({function.eos_function}({ctx.handle}, &options)));"]
    if item == "buffer":
        lines = [f"char item[{out.c_type} + 1] = {{}};", f"{out.length_type} itemLength = sizeof(item);",
                 f"EOS_EResult res = {function.eos_function}({ctx.handle}, &options, item, &itemLength);"]
        value = "eosg_get_string(item)"
    else:
        c_type = f"{out.struct} *" if item == "copy" else f"{out.c_type} "
        lines = [f"{c_type}item = nullptr;", f"EOS_EResult res = {function.eos_function}({ctx.handle}, &options, &item);"]
        value = f"{out.converter}(item)"
    return [*lines, "if (res == EOS_EResult::EOS_Success) {", f"{INDENT}ret.append({value});", "} else {", f"{INDENT}{skipped}", "}"]


def _copy_all_lines(ctx, function):
    copy_all = function.copy_all
    lines = [
        f"{copy_all.count_options} count_options;",
        "memset(&count_options, 0, sizeof(count_options));",
        f"count_options.ApiVersion = {copy_all.count_api_version};",
        *(f"count_options.{count} = options.{item};" for count, item in copy_all.fields),
    ]
    if copy_all.count_out:
        lines += [
            f"{copy_all.count_type} count = 0;",
            f"if ({copy_all.count}({ctx.handle}, &count_options, &count) != EOS_EResult::EOS_Success) {{",
            f"{INDENT}count = 0;",
            "}",
        ]
    else:
        lines.append(f"{copy_all.count_type} count = {copy_all.count}({ctx.handle}, &count_options);")
    return [
        *lines,
        "",
        f"{copy_all_type(function)} ret;",
        f"for ({copy_all.count_type} i = 0; i < count; i++) {{",
        f"{INDENT}options.{copy_all.index} = i;",
        *_indent(_copy_all_item(ctx, function)),
        "}",
        "return ret;",
    ]


def _snapshot_lines(ctx, snapshot):
    handle, key = f"IEOS::get_singleton()->{ctx.handle}", snapshot.key
    copy = [
        f"{snapshot.copy_options} copy_options;",
        "memset(&copy_options, 0, sizeof(copy_options));",
        f"copy_options.ApiVersion = {snapshot.copy_api_version};",
        f"copy_options.{snapshot.index} = i;",
        f"{snapshot.struct} *item = nullptr;",
        f"if ({snapshot.copy}({handle}, &copy_options, &item) == EOS_EResult::EOS_Success) {{",
        f"{INDENT}{key}.append({snapshot.converter}(item));",
        "}",
    ]
    read = [
        f"{snapshot.count_options} count_options;",
        "memset(&count_options, 0, sizeof(count_options));",
        f"count_options.ApiVersion = {snapshot.count_api_version};",
        f"{snapshot.count_type} count = {snapshot.count}({handle}, &count_options);",
        f"for ({snapshot.count_type} i = 0; i < count; i++) {{",
        *_indent(copy),
        "}",
    ]
    return ["", f"Array {key};", "if (data->ResultCode == EOS_EResult::EOS_Success) {", *_indent(read), "}", f'ret["{key}"] = {key};']


def _chunk(chunk):
    params = [f"const {chunk.info} *data", *(f"{type_.removesuffix('*')} *{name}" for type_, name in chunk.params)]
    stop = f"{chunk.result}::{chunk.stop}" if chunk.result else None
    body = [
        "IEOS::PendingRequest pending = IEOS::get_singleton()->get_request(data->ClientData);",
        f"ERR_FAIL_NULL_V(pending.request, {stop});" if stop else "ERR_FAIL_NULL(pending.request);",
        "Dictionary ret;",
        *(line for f in chunk.fields for line in _callback_lines(f)),
        f'pending.request->emit_signal_deferred("{chunk.signal}", ret);',
    ]
    if chunk.complete:
        buffer, written = (name for _, name in chunk.params)
        more = f"IEOS::get_singleton()->next_upload_chunk(data->ClientData, {buffer}, data->{chunk.capacity}, {written})"
        body.append(f"return {more} ? {chunk.result}::{chunk.proceed} : {chunk.result}::{chunk.complete};")
    elif chunk.result:
        body.append(f"return {chunk.result}::{chunk.proceed};")
    return [f"options.{chunk.field} = []({', '.join(params)}) {{", *_indent(body), "};"]


def _transfer(ctx, function, body):
    out = function.out
    upload = "".join(f", {o.name}" for o in function.options if o.type == "upload")
    call = f"{out.c_type} {out.var} = {function.eos_function}({ctx.handle}, &options, begin_request(p_options, request{upload}), [](const {function.callback_info} *data) {{"
    return [
        *(line for chunk in function.chunks for line in _chunk(chunk)),
        "",
        f"Ref<{out.wrapper}> request;",
        "request.instantiate();",
        call,
        *_indent(body),
        "});",
        f"request->set_internal({out.var});",
        "",
        "return request;",
    ]


def _remove_notify(ctx, function):
    return [
        f"void IEOS::{function.godot_name}(int64_t p_notification_id) {{",
        f"{INDENT}{_guard(ctx, function)}",
        f"{INDENT}{function.eos_function}({ctx.handle}, static_cast<EOS_NotificationId>(p_notification_id));",
        "}",
    ]
ARG_DECLARATIONS = {"int32": "int {}", "uint32": "int {}", "enum": "int {}", "string": "const String &{}", "product_user_id": "const String &{}", "epic_account_id": "const String &{}"}


def _param_names(function):
    if function.kind == "remove_notify":
        return ["notification_id"]
    if function.args is not None:
        return [a.name for a in function.args]
    return ["options", *(a.name for a in function.extra_args)]


def _params(function, prefix=""):
    if function.kind == "remove_notify":
        return f"int64_t {prefix}notification_id"
    if function.args is not None:
        return ", ".join(ARG_DECLARATIONS[a.type].format(prefix + a.name) for a in function.args)
    return ", ".join([f"Ref<RefCounted> {prefix}options", *(ARG_DECLARATIONS[a.type].format(prefix + a.name) for a in function.extra_args)])


def _string_buffer_lines(function):
    buffer = function.string_buffer
    if buffer is None:
        return []
    return [f"char {buffer.var}[{buffer.c_type} + 1] = {{}};", f"options.{buffer.sized_by} = sizeof({buffer.var});"]


def _string_buffer_args(function):
    return [function.string_buffer.var] if function.string_buffer else []


def _declaration(function):
    return f"{_return_type(function)} {function.godot_name}({_params(function)});"


def _buffer_returns(function, leading):
    out = function.out
    buffer = f"{out.var}.ptr()" if out.retry else out.var
    call = f"{function.eos_function}({', '.join([*leading, buffer, '&' + out.var + 'Length'])})"
    if out.retry:
        lines = [
            f"{out.length_type} {out.var}Length = {out.c_type};",
            f"LocalVector<char> {out.var};",
            f"{out.var}.resize({out.var}Length);",
            f"EOS_EResult res = {call};",
            "if (res == EOS_EResult::EOS_LimitExceeded) {",
            f"{INDENT}{out.var}.resize({out.var}Length);",
            f"{INDENT}res = {call};",
            "}",
        ]
        value = f"res == EOS_EResult::EOS_Success ? eosg_get_string({buffer}) : String()"
    else:
        lines = [
            f"char {out.var}[{out.c_type} + 1] = {{}};",
            f"{out.length_type} {out.var}Length = sizeof({out.var});",
            f"EOS_EResult res = {call};",
        ]
        value = f"eosg_get_string({out.var})"
    if function.unwrap:
        return [*lines, "", f"return res == EOS_EResult::EOS_Success ? eosg_get_string({buffer}) : String();"]
    return [
        *lines,
        "",
        "Dictionary ret;",
        'ret["result_code"] = static_cast<int>(res);',
        f'ret["{out.key}"] = {value};',
        "return ret;",
    ]


def _arg_value(arg):
    if arg.type == "enum":
        return f"static_cast<{arg.enum.c_type}>(p_{arg.name})"
    if arg.type in ("int32", "uint32"):
        return f"p_{arg.name}"
    if arg.type == "string":
        return f"{arg.name}.get_data()"
    if arg.type in USER_ID_C_TYPES:
        return f"eosg_string_to_{arg.type}({arg.name}.get_data())"
    raise ValueError(f"no argument conversion for {arg.type!r}")


def _args_function(ctx, function):
    locals_ = [f"CharString {a.name} = p_{a.name}.utf8();" for a in function.args if a.type in (*USER_ID_C_TYPES, "string")]
    leading = [] if function.free else [ctx.handle]
    values = [_arg_value(a) for a in function.args]
    if function.kind == "buffer":
        returns = _buffer_returns(function, [*leading, *values])
    elif function.kind == "id_result":
        out = function.out
        call = f"{function.eos_function}({', '.join([*leading, *values, '&' + out.var])})"
        returns = [
            f"{USER_ID_C_TYPES[out.c_type]} {out.var} = nullptr;",
            f"EOS_EResult res = {call};",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
            f'ret["{out.key}"] = eosg_{out.c_type}_to_string({out.var});',
            "return ret;",
        ]
    else:
        call = f"{function.eos_function}({', '.join([*leading, *values])})"
        if function.kind == "id":
            result = f"eosg_{function.out.c_type}_to_string({call})"
        elif function.kind == "string":
            result = f"eosg_get_string({call})"
        elif function.kind == "bool":
            result = f"EOSG_GET_BOOL({call})"
        else:
            result = f"static_cast<int>({call})"
        returns = [f"return {result};"]
    guard = [] if function.free else [_guard(ctx, function)]
    body = [*guard, *locals_, *([""] if locals_ else []), *returns]
    signature = f"{_return_type(function)} {ctx.cls}::{function.godot_name}({_params(function, 'p_')}) {{"
    return [signature, *_indent(body), "}"]


def _function(ctx, function):
    if function.kind == "remove_notify":
        return _remove_notify(ctx, function)
    if function.args is not None:
        return _args_function(ctx, function)
    locals_ = [line for option in function.options for line in option_kind(option.type).locals(ctx, option, function)]
    locals_ += [f"CharString {a.name} = p_{a.name}.utf8();" for a in function.extra_args if a.type in (*USER_ID_C_TYPES, "string")]
    setups = [setup for option in function.options if (setup := option_kind(option.type).setup(ctx, option, function))]
    body = [_fail_null(function, "p_options", "options is null.")] if function.options else []
    body += [_guard(ctx, function), *locals_]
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
        *_call_and_return(ctx, function),
    ]
    signature = f"{_return_type(function)} {ctx.cls}::{function.godot_name}({_params(function, 'p_')}) {{"
    return [signature, *_indent(body), "}"]


def _struct_value(field, source):
    if field.type == "struct":
        return f"{field.converter}({source})"
    return _to_variant(field.type, source)


def _array_lines(target, key, count, source, index, item):
    return [
        "",
        f"Array {key} = Array();",
        f"for (int {index} = 0; {index} < {count}; {index}++) {{",
        f"{INDENT}{key}.append({item.format(f'{source}[{index}]')});",
        "}",
        f'{target}["{key}"] = {key};',
    ]


def _samples_lines(target, key, count, source, index):
    return [
        "",
        f"PackedInt32Array {key};",
        f"{key}.resize({count});",
        f"int32_t *{key}_ptr = {key}.ptrw();",
        f"for (uint32_t {index} = 0; {index} < {count}; {index}++) {{",
        f"{INDENT}{key}_ptr[{index}] = {source}[{index}];",
        "}",
        f'{target}["{key}"] = {key};',
    ]


def _variant_lines(target, field, base):
    union = field.variant
    lines = [f'{target}["{snake(union.tag)}"] = static_cast<int>({base}{union.tag});', f"switch ({base}{union.tag}) {{"]
    for member, kind, tag in union.members:
        lines += [f"{INDENT}case {union.tag_type}::{tag}:",
                  f'{INDENT * 2}{target}["{field.key}"] = {_to_variant(kind, f"{base}{field.field}.{member}")};',
                  f"{INDENT * 2}break;"]
    lines += [f"{INDENT}default:", f'{INDENT * 2}{target}["{field.key}"] = Variant();', f"{INDENT * 2}break;", "}"]
    return lines


def _struct_array_lines(target, key, item, count, source, fields):
    return [
        "",
        f"Array {key} = Array();",
        f"for (int i = 0; i < {count}; i++) {{",
        *_indent([f"Dictionary {item};", *_item_lines(item, fields, f"{source}[i].", "j"), f"{key}.append({item});"]),
        "}",
        f'{target}["{key}"] = {key};',
    ]


def _item_lines(target, fields, base, index):
    lines = []
    for f in fields:
        if f.type == "samples":
            lines += _samples_lines(target, f.key, f"{base}{f.count} * {base}{f.channels}", f"{base}{f.field}", index)
        elif f.type in ARRAY_ITEMS:
            lines += _array_lines(target, f.key, f"{base}{f.count}", f"{base}{f.field}", index, ARRAY_ITEMS[f.type])
        elif f.type == "variant":
            lines += _variant_lines(target, f, base)
        else:
            lines.append(f'{target}["{f.key}"] = {_struct_value(f, f"{base}{f.field}")};')
    return lines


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
    wrappers = sorted({f'#include "gen/eosg_{snake_var(f.out.wrapper)}.h"' for f in handle.functions if f.kind == "copy_all" and f.copy_all.item == "handle"})
    request = ['#include "eosg_request.h"'] if any(f.kind == "async" for f in handle.functions) else []
    return _file([
        "#pragma once",
        f'#include "{handle.header}"',
        '#include "eosg_platform_generation.h"',
        *request,
        *wrappers,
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
        names = ", ".join(f'"{n}"' for n in [f.godot_name, *_param_names(f)])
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
    names = ", ".join(f'"{n}"' for n in [function.godot_name, *_param_names(function)])
    return f"ClassDB::bind_method(D_METHOD({names}), &IEOS::{function.godot_name});"


def render(iface, out_dir):
    prefix = iface.godot_prefix
    ctx = Ctx(iface.handle, anticheat_handles=iface.anticheat_handles, interface=iface.name)
    lifetime = [f for f in iface.functions if f.platform]
    blocks = [_function(ctx, f) for f in iface.functions] + ([_register_notifications(iface, lifetime)] if lifetime else [])
    paths = any(o.type == "string" and o.path for f in iface.functions for o in f.options or ())
    includes = ['#include "godot_cpp/classes/project_settings.hpp"'] if paths else []
    source = [*includes, '#include "ieos.h"', "", "using namespace godot;", "", *_blocks(blocks)]
    declarations = [_declaration(f) for f in iface.functions] + ([f"void {prefix}_register_notifications();"] if lifetime else [])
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
    return {
        out_dir / "interface_sdk_includes.h": _file(["#pragma once", *sorted({f'#include "{i.header}"' for i in ifaces})]),
        out_dir / "interface_members.h": _file([
            *[f"EOS_H{i.name} {i.handle} = nullptr;" for i in sorted(wired, key=lambda i: i.handle)],
            "",
            "void _acquire_interfaces();",
            "void _release_interfaces();",
            "Dictionary _interface_availability() const;",
        ]),
        out_dir / "interface_methods.h": _file([f'#include "gen/{i.godot_prefix}_methods.h"' for i in by_prefix]),
        out_dir / "interface_bind_methods.h": _file([f'#include "gen/{i.godot_prefix}_bind_methods.h"' for i in by_prefix]),
        out_dir / "interface_bind_signals.h": _file([f'#include "gen/{i.godot_prefix}_bind_signals.h"' for i in by_prefix]),
        out_dir / "interface_utils.h": _file([f'#include "gen/{i.godot_prefix}_utils.h"' for i in by_prefix]),
        out_dir / "interface_wiring.cpp": _file(['#include "ieos.h"', "", "using namespace godot;", "",
                                           "void IEOS::_acquire_interfaces() {", *acquire, "}", "",
                                           "void IEOS::_release_interfaces() {", *release, "}", "",
                                           "Dictionary IEOS::_interface_availability() const {",
                                           f"{INDENT}Dictionary availability;", *availability,
                                           f"{INDENT}return availability;", "}"]),
    }


UNITY_FILES = 4


def render_unity(files, out_dir, count=UNITY_FILES):
    sources = sorted((path.name, len(text)) for path, text in files.items() if path.suffix == ".cpp")
    total = sum(size for _, size in sources)
    groups, done = [[]], 0
    for name, size in sources:
        if groups[-1] and len(groups) < count and done + size / 2 > total * len(groups) / count:
            groups.append([])
        groups[-1].append(name)
        done += size
    return {out_dir / f"unity_{i}.cpp": _file([f'#include "gen/{name}"' for name in names]) for i, names in enumerate(groups, 1) if names}


def emit(sdk, ifaces, repo, shared):
    out_dir = repo / "src" / "gen"
    files = {}
    for iface in ifaces:
        files.update(render(iface, out_dir))
    files.update(render_handles(ifaces, out_dir))
    files.update(render_wiring(ifaces, out_dir))
    files.update(render_unity(files, out_dir))
    return files
