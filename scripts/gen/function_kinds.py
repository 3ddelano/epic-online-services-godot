import re

from cpp import INDENT, USER_ID_C_TYPES, _callback_lines, _indent, missing_interface_message, registers_handle, snake_var, stale_handle_message
from naming import wrapper_name

ARG_DECLARATIONS = {"int32": "int {}", "uint32": "int {}", "enum": "int {}", "string": "const String &{}", "product_user_id": "const String &{}",
                    "epic_account_id": "const String &{}", "notification_id": "int64_t {}"}
STATE = "EOS_EResult::EOS_InvalidState"
PARAMETERS = "EOS_EResult::EOS_InvalidParameters"


class FunctionKind:
    cpp_type = "void"
    gd_type = "void"
    cs_type = "void"
    free_type = None
    result_dict = False
    callback = False
    request = False
    result_lead = None
    cs_linq = False

    def cpp_return_type(self, function):
        return self.cpp_type

    def cpp_failure(self, function):
        return None

    def cpp_invalid_parameters(self, function):
        return self.cpp_failure(function)

    def cpp_params(self, function, prefix=""):
        if function.args is not None:
            return ", ".join(ARG_DECLARATIONS[a.type].format(prefix + a.name) for a in function.args)
        return ", ".join([f"Ref<RefCounted> {prefix}options", *(ARG_DECLARATIONS[a.type].format(prefix + a.name) for a in function.extra_args)])

    def cpp_param_names(self, function):
        if function.args is not None:
            return [a.name for a in function.args]
        return ["options", *(a.name for a in function.extra_args)]

    def cpp_returns(self, ctx, function):
        raise ValueError(f"{function.eos_function}: {type(self).__name__} functions take no Options struct")

    def cpp_args_returns(self, ctx, function, leading, values):
        raise ValueError(f"{function.eos_function}: {type(self).__name__} functions take an Options struct")

    def cpp_args_body(self, ctx, function):
        locals_ = [f"CharString {a.name} = p_{a.name}.utf8();" for a in function.args if a.type in (*USER_ID_C_TYPES, "string")]
        leading = [] if function.free else [ctx.handle]
        returns = self.cpp_args_returns(ctx, function, leading, [_arg_value(a) for a in function.args])
        guard = [] if function.free else [cpp_guard(ctx, function)]
        return [*guard, *locals_, *([""] if locals_ else []), *returns]

    def cpp_includes(self, function):
        return []

    def cpp_helpers(self, function):
        return []

    def cpp_helper_declarations(self, function):
        return []

    def gd_return_type(self, function):
        return function.return_enum.name if function.return_enum else self.gd_type

    def out_kind(self, function, out):
        return None

    def cs_return(self, names, function, result_cls, call):
        return "void", call

    def cs_doc_type(self, names, function, result_cls):
        return self.cs_type

    def docs_returns(self, function, types):
        return None

    def doc(self, iface, function, signal, method, code, event=False):
        return []

    def expected(self, function):
        if function.free:
            return {"type": self.free_type}
        return self.failure_case(function)

    def failure_case(self, function):
        return {"void": None}

    def invalid_parameters_case(self, function):
        return self.expected(function)


def _call(function, args):
    return f"{function.eos_function}({', '.join(args)})"


def _cs_long(names, function, call):
    enum = names.enum(function.return_enum) if function.return_enum else None
    return (enum, f"({enum}){call}.AsInt64()") if enum else ("long", f"{call}.AsInt64()")


class Count(FunctionKind):
    cpp_type = "int"
    gd_type = "int"
    cs_type = "long"
    free_type = "int"

    def cpp_failure(self, function):
        if function.null_result:
            return f"static_cast<int>({function.return_enum.c_type}::{function.null_result})"
        return "0"

    def cpp_returns(self, ctx, function):
        return ["", f"return static_cast<int>({_call(function, [ctx.handle, '&options'])});"]

    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"return static_cast<int>({_call(function, [*leading, *values])});"]

    def cs_return(self, names, function, result_cls, call):
        return _cs_long(names, function, call)

    def failure_case(self, function):
        if function.null_result:
            names = dict(zip(function.return_enum.c_names, (value for _, value in function.return_enum.members)))
            return {"int": names[function.null_result]}
        return {"int": 0}


class Result(FunctionKind):
    cpp_type = "int"
    gd_type = "Result"
    cs_type = "Result"
    free_type = "int"

    def cpp_failure(self, function):
        return f"static_cast<int>({STATE})"

    def cpp_invalid_parameters(self, function):
        return f"static_cast<int>({PARAMETERS})"

    def cpp_returns(self, ctx, function):
        call = _call(function, [ctx.handle, "&options"])
        if function.release_handle:
            return [
                "",
                f"EOS_EResult res = {call};",
                "if (res == EOS_EResult::EOS_Success) {",
                f"{INDENT}_anticheat_release_handle({ctx.anticheat_handles}, {function.release_handle});",
                "}",
                "return static_cast<int>(res);",
            ]
        registered = [o.name for o in function.options if o.type == "anticheat_handle"] if registers_handle(function) else []
        if registered:
            return [
                "",
                f"EOS_EResult res = {call};",
                "if (res == EOS_EResult::EOS_Success) {",
                *(f"{INDENT}_anticheat_bind_handle({ctx.anticheat_handles}, {n}, {n}_handle);" for n in registered),
                "}",
                "return static_cast<int>(res);",
            ]
        return ["", f"return static_cast<int>({call});"]

    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"return static_cast<int>({_call(function, [*leading, *values])});"]

    def cs_return(self, names, function, result_cls, call):
        return "Result", f"(Result){call}.AsInt64()"

    def failure_case(self, function):
        return {"result": "InvalidState"}

    def invalid_parameters_case(self, function):
        return {"result": "InvalidParameters"}


class Bool(FunctionKind):
    cpp_type = "bool"
    gd_type = "bool"
    cs_type = "bool"
    free_type = "bool"

    def cpp_failure(self, function):
        return "false"

    def cpp_returns(self, ctx, function):
        return ["", f"return EOSG_GET_BOOL({_call(function, [ctx.handle, '&options'])});"]

    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"return EOSG_GET_BOOL({_call(function, [*leading, *values])});"]

    def cs_return(self, names, function, result_cls, call):
        return "bool", f"{call}.AsBool()"

    def failure_case(self, function):
        return {"bool": False}


class Text(FunctionKind):
    cpp_type = "String"
    gd_type = "String"
    cs_type = "string"
    free_type = "String"

    def cpp_failure(self, function):
        return '""'

    def cs_return(self, names, function, result_cls, call):
        return "string", f"{call}.AsString()"

    def failure_case(self, function):
        return {"string": ""}


class Id(Text):
    def cpp_returns(self, ctx, function):
        return ["", f"return eosg_{function.out.c_type}_to_string({_call(function, [ctx.handle, '&options'])});"]

    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"return eosg_{function.out.c_type}_to_string({_call(function, [*leading, *values])});"]


class String(Text):
    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"return eosg_get_string({_call(function, [*leading, *values])});"]


class ResultDict(FunctionKind):
    cpp_type = "Dictionary"
    gd_type = "Dictionary"
    free_type = "Dictionary"
    result_dict = True
    result_lead = "Returns a Dictionary with"

    def cpp_failure(self, function):
        return "eosg_invalid_state_result()"

    def cpp_invalid_parameters(self, function):
        return "eosg_invalid_parameters_result()"

    def cs_return(self, names, function, result_cls, call):
        return result_cls, f"new {result_cls}({call}.AsGodotDictionary())"

    def cs_doc_type(self, names, function, result_cls):
        return result_cls

    def docs_returns(self, function, types):
        return "Returns:"

    def failure_case(self, function):
        return {"dict": "InvalidState"}

    def invalid_parameters_case(self, function):
        return {"dict": "InvalidParameters"}


def _dict_returns(declaration, out, call):
    return [
        "",
        f"{declaration} = nullptr;",
        f"EOS_EResult res = {call};",
        "",
        "Dictionary ret;",
        'ret["result_code"] = static_cast<int>(res);',
        f'ret["{out.key}"] = {out.converter}({out.var});',
        "return ret;",
    ]


class Handle(ResultDict):
    def cpp_returns(self, ctx, function):
        out = function.out
        return _dict_returns(f"{out.c_type} {out.var}", out, _call(function, [ctx.handle, "&options", f"&{out.var}"]))


class Copy(ResultDict):
    def cpp_returns(self, ctx, function):
        out = function.out
        call = _call(function, [ctx.handle, "&options", *map(_arg_value, function.extra_args), f"&{out.var}"])
        return _dict_returns(f"{out.struct} *{out.var}", out, call)


class Fill(ResultDict):
    def cpp_returns(self, ctx, function):
        out = function.out
        lines = [
            "",
            f"{out.struct} {out.var};",
            f"memset(&{out.var}, 0, sizeof({out.var}));",
            *([f"{out.var}.ApiVersion = {out.api_version};"] if out.api_version else []),
            *_string_buffer_lines(function),
            f"EOS_EResult res = {_call(function, [ctx.handle, '&options', '&' + out.var, *_string_buffer_args(function)])};",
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


class Get(ResultDict):
    def cpp_returns(self, ctx, function):
        values = [out for out in function.outs if not out.sized_by]
        lines = ["", *(f"{out.c_type} {out.var} = {{}};" for out in values), *_string_buffer_lines(function)]
        lines += [
            f"EOS_EResult res = {_call(function, [ctx.handle, '&options', *('&' + out.var for out in values), *_string_buffer_args(function)])};",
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


class BytesOut(ResultDict):
    def cpp_returns(self, ctx, function):
        buffer, written = function.outs
        return [
            "",
            f"PackedByteArray {buffer.var};",
            f"{buffer.var}.resize(options.{buffer.c_type});",
            f"uint32_t {written.var} = 0;",
            f"EOS_EResult res = {_call(function, [ctx.handle, '&options', f'{buffer.var}.ptrw()', f'&{written.var}'])};",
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

    def out_kind(self, function, out):
        return "bytes" if out.key == function.outs[0].key else "uint32"


class IdResult(ResultDict):
    def cpp_args_returns(self, ctx, function, leading, values):
        out = function.out
        return [
            f"{USER_ID_C_TYPES[out.c_type]} {out.var} = nullptr;",
            f"EOS_EResult res = {_call(function, [*leading, *values, '&' + out.var])};",
            "",
            "Dictionary ret;",
            'ret["result_code"] = static_cast<int>(res);',
            f'ret["{out.key}"] = eosg_{out.c_type}_to_string({out.var});',
            "return ret;",
        ]

    def out_kind(self, function, out):
        return "string"


class Buffer(ResultDict):
    def cpp_returns(self, ctx, function):
        return ["", *_buffer_returns(function, [ctx.handle, "&options"])]

    def cpp_args_returns(self, ctx, function, leading, values):
        return _buffer_returns(function, [*leading, *values])

    def out_kind(self, function, out):
        return "string"


class UnwrappedBuffer(Text):
    def cpp_args_returns(self, ctx, function, leading, values):
        return _buffer_returns(function, [*leading, *values])


class Notify(FunctionKind):
    cpp_type = "int64_t"
    gd_type = "int"
    cs_type = "long"
    callback = True
    result_lead = "Each event's Dictionary has"

    def cpp_failure(self, function):
        return "static_cast<int64_t>(EOS_INVALID_NOTIFICATIONID)"

    def cpp_returns(self, ctx, function):
        call = f"return static_cast<int64_t>({function.eos_function}({ctx.handle}, &options, nullptr, [](const {function.callback_info} *data) {{"
        emit = "emit_signal_deferred" if function.off_thread else "emit_signal"
        return ["", call, f'{INDENT}IEOS::get_singleton()->{emit}("{function.signal}", {payload_name(function)}(data));', "}));"]

    def cpp_helpers(self, function):
        body = [
            "Dictionary ret;",
            *(['ret["result_code"] = static_cast<int>(data->ResultCode);'] if function.callback_result else []),
            *(line for f in function.callback for line in _callback_lines(f)),
            "return ret;",
        ]
        return [[f"Dictionary IEOS::{payload_name(function)}(const {function.callback_info} *data) {{", *_indent(body), "}"]]

    def cpp_helper_declarations(self, function):
        return [f"static Dictionary {payload_name(function)}(const {function.callback_info} *data);"]

    def cs_return(self, names, function, result_cls, call):
        return _cs_long(names, function, call)

    def doc(self, iface, function, signal, method, code, event=False):
        remove = remove_notify(iface, function)
        until = f" until the returned id is passed to {method(remove)}" if remove else ""
        lines = [f"{'Raises' if event else 'Emits'} {signal(function.signal)} on each event{until}."]
        if function.platform:
            ids, key = method("EOS.Platform.PlatformInterface.get_notification_ids"), code(f'"{function.signal}"')
            noun, listeners = ("subscribe to the event", "no handler of the event") if event else ("connect to the signal", "nothing connected to the signal")
            twice = "raises the event" if event else "makes the signal fire"
            lines.append(f"The platform already subscribes this notification when it is created, so {noun} instead of calling this: "
                         f"a second subscription {twice} twice per event. To manage it yourself, first pass the default id, "
                         f"which {ids} holds under {key}, to {method(remove)}. While no subscription exists, {listeners} "
                         f"gets these events, the {code('H*')} autoloads included.")
        return lines

    def failure_case(self, function):
        return {"int": 0}


class RemoveNotify(FunctionKind):
    def cpp_args_returns(self, ctx, function, leading, values):
        return [f"{_call(function, [*leading, *values])};"]


class Requested(FunctionKind):
    callback = True
    request = True
    result_lead = "Completes with"

    def failure_case(self, function):
        return {"request": "InvalidState"}

    def invalid_parameters_case(self, function):
        return {"request": "InvalidParameters"}


class Async(Requested):
    cpp_type = "Ref<EOSGRequest>"
    gd_type = "EOSGRequest"

    def cpp_failure(self, function):
        return f"EOSGRequest::failed({STATE})"

    def cpp_invalid_parameters(self, function):
        return f"EOSGRequest::failed({PARAMETERS})"

    def cpp_returns(self, ctx, function):
        body = request_body(ctx, function)
        request_object = "Ref<RefCounted>(this)" if ctx.ieos else "p_options"
        start = ["", "Ref<EOSGRequest> request;", "request.instantiate();"]
        if not function.async_result:
            call = f"{function.eos_function}({ctx.handle}, &options, {ctx.ieos}begin_request({request_object}, request), [](const {function.callback_info} *data) {{"
            return [*start, call, *_indent(body), "});", "", "return request;"]
        call = f"EOS_EResult res = {function.eos_function}({ctx.handle}, &options, request_id, [](const {function.callback_info} *data) {{"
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

    def cpp_includes(self, function):
        return ['#include "eosg_request.h"']

    def cs_return(self, names, function, result_cls, call):
        return f"Request<{result_cls}>", f"new Request<{result_cls}>({call}, d => new {result_cls}(d))"

    def cs_doc_type(self, names, function, result_cls):
        return f"Request<{result_cls}>"

    def docs_returns(self, function, types):
        return f"Returns {types.name('EOSGRequest')}, which completes with:"


class Transfer(Requested):
    def cpp_return_type(self, function):
        return f"Ref<{function.out.wrapper}>"

    def cpp_failure(self, function):
        return f"EOSGRequest::failed<{function.out.wrapper}>({STATE})"

    def cpp_invalid_parameters(self, function):
        return f"EOSGRequest::failed<{function.out.wrapper}>({PARAMETERS})"

    def cpp_returns(self, ctx, function):
        out = function.out
        upload = "".join(f", {o.name}" for o in function.options if o.type == "upload")
        call = (f"{out.c_type} {out.var} = {function.eos_function}({ctx.handle}, &options, begin_request(p_options, request{upload}), "
                f"[](const {function.callback_info} *data) {{")
        return [
            *(line for chunk in function.chunks for line in _chunk(chunk)),
            "",
            f"Ref<{out.wrapper}> request;",
            "request.instantiate();",
            call,
            *_indent(request_body(ctx, function)),
            "});",
            f"request->set_internal({out.var});",
            "",
            "return request;",
        ]

    def gd_return_type(self, function):
        return function.out.wrapper

    def cs_return(self, names, function, result_cls, call):
        return f"FileTransferRequest<{result_cls}>", f"new FileTransferRequest<{result_cls}>({call}, d => new {result_cls}(d))"

    def cs_doc_type(self, names, function, result_cls):
        return f"FileTransferRequest<{result_cls}>"

    def docs_returns(self, function, types):
        return f"Returns {types.name(function.out.wrapper)}, which completes with:"


class CopyAll(FunctionKind):
    cs_linq = True

    def cpp_return_type(self, function):
        if function.copy_all.item == "copy":
            return "TypedArray<Dictionary>"
        if function.copy_all.item == "handle":
            return f"TypedArray<{function.out.wrapper}>"
        return "PackedStringArray"

    def cpp_failure(self, function):
        return f"{self.cpp_return_type(function)}()"

    def cpp_returns(self, ctx, function):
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
            "",
            *lines,
            "",
            f"{self.cpp_return_type(function)} ret;",
            f"for ({copy_all.count_type} i = 0; i < count; i++) {{",
            f"{INDENT}options.{copy_all.index} = i;",
            *_indent(self._item(ctx, function)),
            "}",
            "return ret;",
        ]

    def _item(self, ctx, function):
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

    def cpp_includes(self, function):
        return [f'#include "gen/eosg_{snake_var(function.out.wrapper)}.h"'] if function.copy_all.item == "handle" else []

    def gd_return_type(self, function):
        if function.copy_all.item == "copy":
            return "Array[Dictionary]"
        if function.copy_all.item == "handle":
            return f"Array[{function.out.wrapper}]"
        return "PackedStringArray"

    def cs_return(self, names, function, result_cls, call):
        item = function.copy_all.item
        if item == "copy":
            cls = names.struct_class(names.structs[function.out.struct])
            return f"{cls}[]", f"{call}.AsGodotArray().Select(v => new {cls}(v.AsGodotDictionary())).ToArray()"
        if item == "handle":
            cls = wrapper_name(function.out.wrapper)
            return f"{cls}[]", f"EOSG.Native.Handles({call}, o => new {cls}(o))"
        return "string[]", f"{call}.AsStringArray()"

    def cs_doc_type(self, names, function, result_cls):
        return self.cs_return(names, function, result_cls, "")[0]

    def failure_case(self, function):
        return {"empty": "PackedStringArray" if function.copy_all.item in ("id", "buffer") else "Array"}


KINDS = {"count": Count(), "result": Result(), "bool": Bool(), "id": Id(), "string": String(), "handle": Handle(), "copy": Copy(), "fill": Fill(),
         "get": Get(), "bytes_out": BytesOut(), "id_result": IdResult(), "buffer": Buffer(), "notify": Notify(), "remove_notify": RemoveNotify(),
         "async": Async(), "transfer": Transfer(), "copy_all": CopyAll()}
UNWRAPPED_BUFFER = UnwrappedBuffer()


def of(function):
    if function.unwrap:
        return UNWRAPPED_BUFFER
    return KINDS[function.kind]


def fail_null(function, value, message=None, state=False):
    kind = of(function)
    failure = kind.cpp_failure(function) if message is None or state else kind.cpp_invalid_parameters(function)
    if message is None:
        return f"ERR_FAIL_NULL({value});" if failure is None else f"ERR_FAIL_NULL_V({value}, {failure});"
    return f'ERR_FAIL_NULL_MSG({value}, "{message}");' if failure is None else f'ERR_FAIL_NULL_V_MSG({value}, {failure}, "{message}");'


def fail_msg(function, message):
    failure = of(function).cpp_invalid_parameters(function)
    return f'ERR_FAIL_MSG("{message}");' if failure is None else f'ERR_FAIL_V_MSG({failure}, "{message}");'


def cpp_guard(ctx, function):
    if ctx.cls == "IEOS":
        return fail_null(function, ctx.handle, missing_interface_message(ctx.interface), state=True)
    return fail_null(function, "get_internal()", stale_handle_message(ctx.cls), state=True)


def remove_notify(iface, function):
    names = {f.name: f.short_name for f in iface.functions if f.kind == "remove_notify"}
    base = function.name.removeprefix("AddNotify")
    return names.get(f"RemoveNotify{base}") or names.get(f"RemoveNotify{re.sub(r'V[0-9]+$', '', base)}")


def payload_name(function):
    return f"_{function.signal}_payload"


def request_body(ctx, function):
    return [
        "Dictionary ret;",
        'ret["result_code"] = static_cast<int>(data->ResultCode);',
        "IEOS::PendingRequest pending = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);",
        "ERR_FAIL_NULL(pending.request);",
        *(line for f in function.callback for line in _callback_lines(f)),
        *(_snapshot_lines(ctx, function.snapshot) if function.snapshot else []),
        "pending.request->complete(ret);",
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


def _string_buffer_lines(function):
    buffer = function.string_buffer
    if buffer is None:
        return []
    return [f"char {buffer.var}[{buffer.c_type} + 1] = {{}};", f"options.{buffer.sized_by} = sizeof({buffer.var});"]


def _string_buffer_args(function):
    return [function.string_buffer.var] if function.string_buffer else []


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
    if arg.type == "notification_id":
        return f"static_cast<EOS_NotificationId>(p_{arg.name})"
    if arg.type == "string":
        return f"{arg.name}.get_data()"
    if arg.type in USER_ID_C_TYPES:
        return f"eosg_string_to_{arg.type}({arg.name}.get_data())"
    raise ValueError(f"no argument conversion for {arg.type!r}")
