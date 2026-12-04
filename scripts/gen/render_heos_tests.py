import json

import render_heos
from gdscript import _split_top
from render_cs_heos import FUNC, PARAM, _deprecated

OUT = ("tests", "heos_smoke", "cases.json")


def _required(params):
    args = []
    for part in _split_top(params):
        param = PARAM.match(part)
        if param.group(3) is None:
            args.append((param.group(2) or "").strip() or "Variant")
    return args


def _case(page, member):
    static, name, params, returns = FUNC.match(member.declaration).groups()
    case = {"case": f"{page.name}.{name}", "class": page.name, "method": name, "args": _required(params),
            "returns": (returns or "Variant").strip()}
    if page.autoload:
        case["autoload"] = True
    else:
        case["script"] = f"res://addons/epic-online-services-godot/heos/{page.file}"
        if page.script.owner:
            case["inner"] = page.name
        init = next((m for m in page.script.members if m.kind == "func" and m.name == "_init"), None)
        if init and not static and _required(FUNC.match(init.declaration).group(3)):
            case["init"] = _required(FUNC.match(init.declaration).group(3))
    if static:
        case["static"] = True
    if _deprecated(member):
        case["deprecated"] = True
    return case


def render(sources, autoloads):
    pages = render_heos.load(sources, autoloads)
    cases = [_case(page, member) for page in pages.values() for member in page.script.public("func")]
    return json.dumps({"cases": sorted(cases, key=lambda c: c["case"])}, indent=1) + "\n"


def emit(sdk, ifaces, repo, shared):
    addon = repo.joinpath(*render_heos.ADDON)
    sources = {p.name: p.read_text(encoding="utf-8") for p in sorted((addon / "heos").glob("*.gd"))}
    autoloads = render_heos.read_autoloads((addon / "plugin.gd").read_text(encoding="utf-8"))
    return {repo.joinpath(*OUT): render(sources, autoloads)}
