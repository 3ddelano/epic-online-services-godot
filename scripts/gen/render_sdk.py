import re

import model

INTEGER = re.compile(r"^\(?-?\d+\)?$")


def render(sdk):
    lines = []
    for name, function in sorted(sdk.functions.items()):
        params = ", ".join(f"{p.type} {p.name}" for p in function.params)
        deprecated = " deprecated" if model.DEPRECATED.search(" ".join(function.doc)) else ""
        off_thread = " off-thread" if model.off_thread(function) else ""
        lines.append(f"func {name}({params}) -> {function.result}{deprecated}{off_thread}")
    for name, struct in sorted(sdk.structs.items()):
        lines.append(f"struct {name}")
        for field in struct.fields:
            if field.type == "union":
                lines += [f"field {name}.{field.name}.{m.name}: {m.type}" for m in field.members]
            else:
                lines.append(f"field {name}.{field.name}: {field.type}")
    for name, members in sorted(sdk.enums.items()):
        lines += [f"enum {name}.{m.name} = {m.value}" for m in members]
    for name, info in sorted(sdk.callbacks.items()):
        lines.append(f"callback {name}({info})")
    for name, value in sorted(sdk.defines.items()):
        if INTEGER.match(value):
            lines.append(f"define {name} = {value}")
    return "\n".join(lines) + "\n"


def emit(sdk, ifaces, repo, shared):
    return {repo / "scripts" / "gen" / "sdk_manifest.txt": render(sdk)}
