import json

import function_kinds
from function_kinds import remove_notify
from render_gd import result_rows


def expected(function):
    return function_kinds.of(function).expected(function)


def _null_options(case, function):
    null_case = {**case, "binding": f"{case['binding']}(null)", "null_options": True}
    if function.options:
        null_case.update(expected=function_kinds.of(function).invalid_parameters_case(function), platform=True)
    return null_case


def _arg_kind(arg):
    return "int" if arg.type in ("int32", "uint32", "enum", "notification_id") else "String"


def render(ifaces):
    cases = []
    for iface in ifaces:
        for function in iface.functions:
            case = {"binding": function.godot_name, "path": [iface.name, iface.gd_interface_class, function.short_name],
                    "expected": expected(function)}
            if function.args is not None:
                case["args"] = [_arg_kind(a) for a in function.args]
            else:
                case["options"] = [iface.name, function.options_class]
                case["args"] = [_arg_kind(a) for a in function.extra_args]
                cases.append(_null_options(case, function))
            remove = remove_notify(iface, function) if function.signal else None
            if remove:
                case["remove"] = remove
            if function.signal:
                case["signal"] = function.signal
                case["payload"] = dict(result_rows(function))
            cases.append(case)
        for handle in iface.handles:
            for function in handle.functions:
                case = {"binding": f"{handle.wrapper}.{function.godot_name}", "handle": handle.wrapper, "method": function.godot_name}
                if function.args is not None:
                    case["args"] = [_arg_kind(a) for a in function.args]
                else:
                    case["options"] = [iface.name, function.options_class]
                    case["args"] = []
                    cases.append(_null_options({**case, "expected": expected(function)}, function))
                cases.append({**case, "expected": expected(function)})
    return json.dumps({"cases": sorted(cases, key=lambda c: c["binding"])}, indent=1) + "\n"


def emit(sdk, ifaces, repo, shared):
    return {repo / "tests" / "conformance" / "cases.json": render(ifaces)}
