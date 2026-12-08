import json
import re
import tomllib
from dataclasses import dataclass
from pathlib import Path

import gdscript
import render_cs_heos
import render_docs
import render_heos
from gdscript import Doc, EnumValue, Member, Script
from links import Links, href, slug
from model import SpecError

HERE = Path(__file__).resolve().parent
FEATURES = HERE / "reference.toml"
CLASSES = HERE / "classes.toml"
MANIFEST = ("tests", "api", "eosg_api.txt")
SIDEBAR = ("docs", "reference-sidebar.json")
DOCS = ("docs", "docs")
API_INDEX = "api-reference.md"
API_DIR = render_docs.API_DIR
GUIDES_DIR = "topics"
REPO_URL = "https://github.com/3ddelano/epic-online-services-godot/blob/main/"
ADDON_URL = REPO_URL + "sample/addons/epic-online-services-godot/"
MANIFEST_LINE = re.compile(r"^(static func|func|signal|var|const|enum) (\w+)\.(\w+)(.*)$")
CLASS_LINE = re.compile(r"^class (\w+) extends (\w+)$")
HEADING = re.compile(r"^(#+)\s+(.*?)\s*(\{#[^}]*\})?\s*$")
FEATURE_KEYS = {"name", "guides", "heos", "api", "classes"}
CLASS_KEYS = {"source", "description", "editor", "members", "merge", "csharp"}
CSHARP = {"EOSGRuntime": "EOSG.Runtime"}
CLASS_DOCS = "`scripts/gen/classes.toml`"


@dataclass(frozen=True)
class Guide:
    path: str
    anchor: str
    title: str


@dataclass(frozen=True)
class Feature:
    name: str
    guides: tuple
    heos: tuple
    api: tuple
    classes: tuple


def _guide(docs, entry, where):
    name, _, anchor = entry.partition("#")
    path = f"{GUIDES_DIR}/{name}.md"
    file = docs / path
    if not file.exists():
        raise SpecError(f"{where}: guide {entry!r} has no page docs/docs/{path}")
    headings = [HEADING.match(line) for line in file.read_text(encoding="utf-8").splitlines() if line.startswith("#")]
    headings = [h for h in headings if h]
    if not anchor:
        title = next((h.group(2) for h in headings if len(h.group(1)) == 1), None)
        if title is None:
            raise SpecError(f"{where}: guide {entry!r} has no # title")
        return Guide(path, "", title)
    title = next((h.group(2) for h in headings if slug(h.group(2)) == anchor), None)
    if title is None:
        raise SpecError(f"{where}: guide {entry!r} has no heading with the anchor #{anchor}")
    return Guide(path, anchor, title)


def load_features(text, docs, heos_names, iface_names, class_names, where="reference.toml"):
    features = []
    for index, table in enumerate(tomllib.loads(text).get("feature", [])):
        at = f"{where}: feature {index + 1}"
        unknown = sorted(set(table) - FEATURE_KEYS)
        if unknown or "name" not in table:
            raise SpecError(f"{at}: needs a name and takes only {sorted(FEATURE_KEYS)}, got {unknown or 'no name'}")
        features.append(Feature(table["name"], tuple(_guide(docs, g, at) for g in table.get("guides", [])),
                                tuple(table.get("heos", [])), tuple(table.get("api", [])), tuple(table.get("classes", []))))
    for key, names, what in (("heos", heos_names, "high-level page"), ("api", iface_names, "interface"), ("classes", class_names, "class page")):
        listed = [n for f in features for n in getattr(f, key)]
        twice = sorted({n for n in listed if listed.count(n) > 1})
        unknown = sorted(set(listed) - set(names))
        missing = sorted(set(names) - set(listed))
        for problem, found in (("listed in more than one feature", twice), (f"not a {what}", unknown), ("in no feature, add it to the", missing)):
            if found:
                raise SpecError(f"{where}: {key} {found} {problem}" + (f" {key} of one" if problem.startswith("in no") else ""))
    return features


def _manifest_script(name, entry, manifest, exclude, where):
    names = [name, *entry.get("merge", [])]
    extends = next((m.group(2) for m in map(CLASS_LINE.match, manifest) if m and m.group(1) == name), None)
    if extends is None:
        raise SpecError(f"{where}: {name} is not a class in tests/api/eosg_api.txt")
    docs = dict(entry.get("members", {}))
    members, enums, seen = [], {}, set()
    for line in manifest:
        match = MANIFEST_LINE.match(line)
        if not match or match.group(2) not in names:
            continue
        kind, member, rest = match.group(1), match.group(3), match.group(4).replace("godot.", "")
        if member.startswith("_") or member in exclude or (kind, member, rest) in seen:
            continue
        seen.add((kind, member, rest))
        if "_unnamed_arg" in rest:
            raise SpecError(f"{where}: {name}.{member} has unnamed arguments, name them in its D_METHOD")
        if kind == "enum":
            value, _, number = rest.removeprefix(".").partition(" = ")
            enums.setdefault(member, []).append((int(number), value))
            continue
        text = docs.pop(member, None)
        if text is None:
            raise SpecError(f"{where}: add a description of {name}.{member}")
        declaration = f"{kind} {member}{rest}"
        params = gdscript._params(declaration)[0] if "(" in declaration else []
        member_kind = "func" if kind.endswith("func") else kind
        members.append(Member(member_kind, member, declaration, Doc(text.splitlines(), 0), 0, params))
    for enum, values in sorted(enums.items()):
        text = docs.pop(enum, None)
        if text is None:
            raise SpecError(f"{where}: add a description of {name}.{enum}")
        values = sorted(values)
        entries = [EnumValue(v, str(n), Doc(docs.pop(v, "").splitlines(), 0)) for n, v in values]
        declaration = f"enum {enum} {{ {', '.join(f'{v} = {n}' for n, v in values)} }}"
        members.append(Member("enum", enum, declaration, Doc(text.splitlines(), 0), 0, values=entries))
    if docs:
        raise SpecError(f"{where}: {name} has no members {sorted(docs)} in tests/api/eosg_api.txt")
    return Script(where, name, extends, Doc(entry["description"].strip().splitlines(), 0), sorted(members, key=lambda m: m.name))


def native_pages(text, manifest, generated, where="scripts/gen/classes.toml"):
    pages = {}
    for name, entry in tomllib.loads(text).items():
        unknown = sorted(set(entry) - CLASS_KEYS)
        if unknown or "source" not in entry or "description" not in entry:
            raise SpecError(f"{where}: {name} needs source and description and takes only {sorted(CLASS_KEYS)}, got {unknown}")
        exclude = generated if name == "IEOS" else set()
        script = _manifest_script(name, entry, manifest, exclude, where)
        pages[name] = render_heos.Page(name, "", script, False, dir=API_DIR, origin=entry["source"], docs_from=CLASS_DOCS,
                                       edit_url=REPO_URL + "scripts/gen/classes.toml", cs=entry.get("csharp", ""), aliases=tuple(entry.get("merge", [])))
    return pages


def script_pages(eos_text, runtime_text):
    eos = gdscript.parse(eos_text, "eos.gd")
    eos.members = [m for m in eos.members if m.kind == "func"]
    eos.inner = []
    runtime = gdscript.parse(runtime_text, "runtime.gd")
    eos_page = render_heos.Page("EOS", "eos.gd", eos, False, dir=API_DIR, origin="eos.gd", edit_url=ADDON_URL + "eos.gd")
    runtime_page = render_heos.Page("EOSGRuntime", "runtime.gd", runtime, True, dir=API_DIR, origin="runtime.gd",
                                    edit_url=ADDON_URL + "runtime.gd", cs=CSHARP["EOSGRuntime"], aliases=(runtime.class_name,))
    return {"EOS": eos_page, "EOSGRuntime": runtime_page}


def build_links(ifaces, shared, pages):
    links = Links()
    for page in pages.values():
        for name in (page.name, *page.aliases):
            links.add(name, page.path)
            for member in page.script.public():
                if member.kind == "const":
                    links.add_constant(name, member.name, page.path, member.name)
                else:
                    links.add(f"{name}.{member.name}", page.path, member.name)
                for value in member.values:
                    links.add_constant(name, value.name, page.path, member.name, member.name)
    for iface in ifaces:
        render_docs.add_links(links, iface)
    render_docs.add_shared_links(links, shared)
    return links


def _csharp(pages):
    top = {name: page for name, page in pages.items() if page.dir == render_heos.PAGES_DIR and not page.script.owner}
    names = render_cs_heos.Names(top, {})
    for name, page in top.items():
        page.cs = f"EOSG.{name}"
        page.cs_members = {key: f"{name}.{value}" for key, value in render_cs_heos.Page(names, page).cs_names.items()}


def _list(items, path):
    return ", ".join(f"[{text}]({href(path, target, anchor)})" for text, target, anchor in items)


def _related(features, pages, ifaces):
    by_name = {i.name: i for i in ifaces}
    related = {}
    for feature in features:
        guides = [(g.title, g.path, g.anchor) for g in feature.guides]
        autoloads = [pages[n] for n in feature.heos if pages[n].autoload] or [pages[n] for n in feature.heos]
        high = [(p.name, p.path, None) for p in autoloads]
        low = [(n, render_docs.page_path(by_name[n]), None) for n in feature.api]
        classes = [(n, pages[n].path, None) for n in feature.classes]
        for name in feature.heos:
            path = pages[name].path
            related[name] = [f"Guide: {_list(guides, path)}." if guides else "", f"Low-level API: {_list(low, path)}." if low else ""]
        for name in feature.classes:
            path = pages[name].path
            related[name] = [f"Guide: {_list(guides, path)}." if guides else "", f"High-level API: {_list(high, path)}." if high else ""]
        for name in feature.api:
            path = render_docs.page_path(by_name[name])
            related[name] = [f"High-level API: {_list(high, path)}." if high else "", f"Classes: {_list(classes, path)}." if classes else "",
                             f"Guide: {_list(guides, path)}." if guides else ""]
    return {name: [line for line in lines if line] for name, lines in related.items()}


def render_sidebar(features, pages, ifaces):
    heos = [{"type": "category", "label": f.name, "items": [pages[n].path.removesuffix(".md") for n in f.heos]} for f in features if f.heos]
    classes = [pages[n].path.removesuffix(".md") for f in features for n in f.classes]
    interfaces = [render_docs.page_path(i).removesuffix(".md") for i in sorted(ifaces, key=lambda i: i.name.lower())]
    api = [{"type": "category", "label": "Classes", "items": classes},
           {"type": "category", "label": "Interfaces", "items": [*interfaces, f"{API_DIR}/{render_docs.SHARED_PAGE.removesuffix('.md')}"]}]
    return json.dumps({"heos": heos, "api": api}, indent=2) + "\n"


HOW_TO_READ = """## How to read an entry

Each interface page lists the interface's enums, constants, functions and notifications, then its handle classes (such as `EOSGLobbySearch`), the classes its Options fields take, and the keys of the Dictionaries it takes and returns. Types link to their entry. A function entry has:

- The GDScript signature under `EOS.<Interface>.<Interface>Interface`, and the C# method with its return type.
- A link to the SDK function in Epic's API reference, which says what the call does.
- **Options**: the fields of the Options object it takes. Fields that default to the local user are filled in for you.
- **Returns**: the keys of the Dictionary it returns, or that its [`EOSGRequest`](./api/eosgrequest.md) completes with. `result_code` is an [`EOS.Result`](./api/enums.md#result). On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

For example, [`create_lobby_search`](./api/lobby.md#create_lobby_search) takes `CreateLobbySearchOptions` with a `max_results` field, and returns a Dictionary with `result_code` and `lobby_search`, an [`EOSGLobbySearch`](./api/lobby.md#eosglobbysearch):

```gdscript
var options := EOS.Lobby.CreateLobbySearchOptions.new()
options.max_results = 10
var result: Dictionary = EOS.Lobby.LobbyInterface.create_lobby_search(options)
if EOS.is_success(result):
\tvar search: EOSGLobbySearch = result.lobby_search
```

An async call such as [`create_lobby`](./api/lobby.md#create_lobby) returns an `EOSGRequest`; await its `completed` signal for the Dictionary:

```gdscript
var result: Dictionary = await EOS.Lobby.LobbyInterface.create_lobby(options).completed
```
"""


def render_index(features, pages, ifaces, links):
    lines = ["---", "title: Low-level API reference", "---", "", "# Low-level API reference", "",
             "Every binding under `EOS.*`, by interface, and the classes the plugin adds. For what each call does in the SDK, "
             "follow the links to Epic's API reference. For the `H*` autoloads and classes, see the [high-level API reference](./heos-reference.md).", "",
             HOW_TO_READ]
    rows = []
    for name in [n for f in features for n in f.classes]:
        page = pages[name]
        ctx = render_heos.Context(pages, page, API_INDEX, links=links)
        rows.append([f"[{name}]({href(API_INDEX, page.path)})", render_heos.brief(ctx, page.script.doc)])
    lines += ["## Classes", "", "| Name | Description |", "| --- | --- |", *(f"| {a} | {b} |" for a, b in rows), ""]
    by_name = {i.name: i for i in ifaces}
    lines += ["## Interfaces", "", "| Interface | High-level API | Guide |", "| --- | --- | --- |"]
    for feature in features:
        autoloads = [pages[n] for n in feature.heos if pages[n].autoload] or [pages[n] for n in feature.heos]
        high = _list([(p.name, p.path, None) for p in autoloads], API_INDEX)
        guides = _list([(g.title, g.path, g.anchor) for g in feature.guides], API_INDEX)
        for name in feature.api:
            lines.append(f"| [{name}]({href(API_INDEX, render_docs.page_path(by_name[name]))}) | {high} | {guides} |")
    lines += ["", f"Enums used by several interfaces, such as `EOS.Result`, are on the [Shared enums](./{API_DIR}/{render_docs.SHARED_PAGE}) page."]
    return "\n".join(lines).rstrip("\n") + "\n"


def render(heos_sources, autoloads, eos_text, runtime_text, classes_text, features_text, manifest, docs, ifaces, shared, strict=True):
    pages = render_heos.load(heos_sources, autoloads)
    generated = {f.godot_name for i in ifaces for f in i.functions} | {n for i in ifaces for n in i.signal_names}
    native = native_pages(classes_text, manifest, generated)
    native.update(script_pages(eos_text, runtime_text))
    for name in native:
        if name in pages:
            raise SpecError(f"{name} is both a heos page and a class page")
    pages.update(native)
    render_heos.check_documented({name: page for name, page in native.items() if page.file})
    features = load_features(features_text, docs, [n for n, p in pages.items() if p.dir == render_heos.PAGES_DIR],
                             [i.name for i in ifaces], list(native))
    links = build_links(ifaces, shared, pages)
    _csharp(pages)
    related = _related(features, pages, ifaces)
    for name, page in pages.items():
        page.related = related.get(name, [])
    files = render_heos.render(heos_sources, autoloads, strict=strict, pages=pages, links=links, features=features)
    structs = {s.c_type: s for i in ifaces for s in i.structs}
    for iface in ifaces:
        files[render_docs.page_path(iface)] = render_docs.render(iface, links, related.get(iface.name, []), structs)
    files[f"{API_DIR}/{render_docs.SHARED_PAGE}"] = render_docs.render_shared(shared)
    files[API_INDEX] = render_index(features, pages, ifaces, links)
    return files, render_sidebar(features, pages, ifaces)


def emit(sdk, ifaces, repo, shared):
    addon = repo.joinpath(*render_heos.ADDON)
    sources = {p.name: p.read_text(encoding="utf-8") for p in sorted((addon / "heos").glob("*.gd"))}
    autoloads = render_heos.read_autoloads((addon / "plugin.gd").read_text(encoding="utf-8"))
    docs = repo.joinpath(*DOCS)
    files, sidebar = render(sources, autoloads, (addon / "eos.gd").read_text(encoding="utf-8"), (addon / "runtime.gd").read_text(encoding="utf-8"),
                            CLASSES.read_text(encoding="utf-8"), FEATURES.read_text(encoding="utf-8"),
                            repo.joinpath(*MANIFEST).read_text(encoding="utf-8").splitlines(), docs, ifaces, shared)
    out = {docs / path: text for path, text in files.items()}
    out[repo.joinpath(*SIDEBAR)] = sidebar
    return out
