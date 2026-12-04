import json


FREE_TYPES = {"string": "String", "result": "int", "count": "int", "bool": "bool", "id": "String", "buffer": "Dictionary", "id_result": "Dictionary"}


def expected(function):
    kind = function.return_kind
    if function.free:
        return {"type": FREE_TYPES[kind]}
    if kind == "copy_all":
        return {"empty": "PackedStringArray" if function.copy_all.item in ("id", "buffer") else "Array"}
    if kind in ("copy", "fill", "get", "buffer", "handle", "id_result", "bytes_out"):
        return {"dict": "InvalidState"}
    if function.kind == "count" and function.null_result:
        names = dict(zip(function.return_enum.c_names, (value for _, value in function.return_enum.members)))
        return {"int": names[function.null_result]}
    if function.kind in ("count", "notify"):
        return {"int": 0}
    if kind == "result":
        return {"result": "InvalidState"}
    if kind in ("id", "string"):
        return {"string": ""}
    if function.kind == "bool":
        return {"bool": False}
    if function.kind in ("async", "transfer"):
        return {"request": "InvalidState"}
    return {"void": None}


def _arg_kind(arg):
    return "int" if arg.type in ("int32", "uint32", "enum") else "String"


def render(ifaces):
    cases = []
    for iface in ifaces:
        for function in iface.functions:
            case = {"binding": function.godot_name, "path": [iface.name, iface.gd_interface_class, function.short_name],
                    "expected": expected(function)}
            if function.kind == "remove_notify":
                case["args"] = ["int"]
            elif function.args is not None:
                case["args"] = [_arg_kind(a) for a in function.args]
            else:
                case["options"] = [iface.name, function.options_class]
                case["args"] = [_arg_kind(a) for a in function.extra_args]
            cases.append(case)
        for handle in iface.handles:
            for function in handle.functions:
                case = {"binding": f"{handle.wrapper}.{function.godot_name}", "handle": handle.wrapper, "method": function.godot_name}
                if function.args is not None:
                    case["args"] = [_arg_kind(a) for a in function.args]
                else:
                    case["options"] = [iface.name, function.options_class]
                    case["args"] = []
                cases.append({**case, "expected": expected(function)})
    return json.dumps({"cases": sorted(cases, key=lambda c: c["binding"])}, indent=1) + "\n"


def emit(sdk, ifaces, repo, shared):
    return {repo / "tests" / "conformance" / "cases.json": render(ifaces)}
