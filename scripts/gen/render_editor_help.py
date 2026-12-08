import re
import tomllib
from xml.sax.saxutils import escape

import render_docs
import render_gd
import render_heos
import render_reference
from cpp import MARKER
from links import slug
from model import SpecError
from naming import epic_slug

OUT = ("src", "gen", "editor_help.cpp")
SITE = "https://3ddelano.github.io/epic-online-services-godot/docs/"
EPIC = "https://dev.epicgames.com/docs/api-ref"
CHUNK_BYTES = 12000
DELIMITER = "EOSGXML"
AUTOLOAD_REF = re.compile(r"\[(method|signal|member|constant|enum) ({names})\.([\w.]+)\]|\[({names})\]")
HEADER = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>"


class ClassHelp:
    def __init__(self, name, inherits, brief, description=""):
        self.name = name
        self.inherits = inherits
        self.brief = brief
        self.description = description
        self.methods = {}
        self.signals = {}
        self.constants = {}
        self.merge = ()


def _epic(c_name, kind="functions"):
    return f"[url={EPIC}/{kind}/{epic_slug(c_name)}]{c_name}[/url]"


def _page(iface, anchor=None):
    return f"{SITE}{render_docs.page_path(iface)[:-3]}" + (f"#{anchor}" if anchor else "")


def _article(name):
    return "an" if name[:1] in "AEIOU" else "a"


def _manifest_kinds(manifest):
    kinds = {}
    for line in manifest:
        match = render_reference.MANIFEST_LINE.match(line)
        if not match:
            continue
        kind, owner, member, rest = match.groups()
        if kind == "enum":
            name, _, value = rest.lstrip(".").partition(" = ")
            kinds[(owner, name)] = ("constant", {"value": value, "enum": member})
        else:
            kinds[(owner, member)] = ({"static func": "method", "func": "method"}.get(kind, kind), {})
    return kinds


def _classes(text, manifest_lines):
    kinds = _manifest_kinds(manifest_lines)
    extends = dict(m.groups() for m in map(render_reference.CLASS_LINE.match, manifest_lines) if m)
    classes = {}
    for name, entry in tomllib.loads(text).items():
        paragraphs = entry.get("editor", entry["description"]).strip().split("\n\n")
        help = ClassHelp(name, extends.get(name, "Object"), paragraphs[0], "\n".join(paragraphs[1:]))
        for member, doc in entry.get("members", {}).items():
            owner = next((o for o in (name, *entry.get("merge", [])) if (o, member) in kinds), name)
            kind, attributes = kinds.get((owner, member), (None, {}))
            if kind == "constant":
                help.constants[member] = (doc, attributes)
            elif kind in ("method", "signal"):
                getattr(help, f"{kind}s")[member] = doc
        help.merge = tuple(entry.get("merge", ()))
        classes[name] = help
    return classes


def _ieos(help, ifaces):
    for iface in ifaces:
        for function in iface.functions:
            binding = f"EOS.{iface.name}.{iface.gd_interface_class}.{function.short_name}"
            takes = f", which takes {_article(function.options_class)} [EOS.{iface.name}.{function.options_class}]" if function.args is None else ""
            help.methods[function.godot_name] = (f"Called by [method {binding}]{takes}. Call that method instead: its description lists what this returns. "
                                                 f"See {_epic(function.eos_function)}.")
            if function.signal:
                lines = [f"Emitted on each event of {_epic(function.eos_function)}, subscribed with [method {binding}]."]
                lines += render_gd.result_doc(function)
                help.signals[function.signal] = " ".join(lines)


def _gd_doc(iface, function):
    lines = []
    for line in render_gd._interface_function(iface, function):
        if line.startswith("\t\t## "):
            text = line[len("\t\t## "):]
            lines.append("" if text == "[br]" else text)
    return lines


def _handle(iface, handle):
    release = _epic(handle.release)
    help = ClassHelp(handle.wrapper, "RefCounted", f"Wraps an [code]{handle.c_type}[/code] handle of the {iface.name} interface.",
                     f"Released with {release} when no reference to it is left. It only works with the platform it came from: "
                     f"after [method EOS.Platform.PlatformInterface.release] its methods fail.\n"
                     f"See [url={_page(iface, slug(handle.wrapper))}]{handle.wrapper}[/url] in the {iface.name} API reference.")
    for function in handle.functions:
        lines = _gd_doc(iface, function)
        if function.args is None:
            lines.append(f"[param options] is {_article(function.options_class)} [EOS.{iface.name}.{function.options_class}].")
        help.methods[function.godot_name] = "\n".join(lines)
    return help


def _transfer(iface, transfer, base):
    help = ClassHelp(transfer.wrapper, base.name, f"A file transfer of the {iface.name} interface, wrapping an [code]{transfer.c_type}[/code] handle.",
                     f"See [EOSGFileTransferRequest] and the [url={_page(iface)}]{iface.name} API reference[/url].")
    help.methods.update(base.methods)
    help.signals.update(base.signals)
    for name in ("cancel_request", "get_file_request_state", "get_filename"):
        c_name = f"{transfer.eos_prefix}_{''.join(part.title() for part in name.split('_'))}"
        help.methods[name] = f"{help.methods.get(name, '')} See {_epic(c_name)}.".strip()
    return help


def _plain_autoloads(text, names):
    pattern = re.compile(AUTOLOAD_REF.pattern.format(names="|".join(sorted(names, key=len, reverse=True))))

    def plain(match):
        kind, owner, member, alone = match.groups()
        if alone:
            return f"[code]{alone}[/code]"
        return f"[code]{owner}.{member}{'()' if kind == 'method' else ''}[/code]"

    return pattern.sub(plain, text)


def _xml(help, autoloads):
    def text(value):
        return escape(_plain_autoloads(value, autoloads))

    lines = [f'<class name="{help.name}" inherits="{help.inherits}">',
             f"\t<brief_description>{text(help.brief)}</brief_description>",
             f"\t<description>{text(help.description)}</description>"]
    for tag, item, members in (("methods", "method", help.methods), ("signals", "signal", help.signals), ("constants", "constant", help.constants)):
        if not members:
            continue
        lines.append(f"\t<{tag}>")
        for name in sorted(members):
            doc, attributes = members[name] if item == "constant" else (members[name], {})
            extra = "".join(f' {key}="{escape(value)}"' for key, value in attributes.items())
            if item == "constant":
                lines.append(f'\t\t<constant name="{name}"{extra}>{text(doc)}</constant>')
                continue
            lines.append(f'\t\t<{item} name="{name}">')
            lines.append(f"\t\t\t<description>{text(doc)}</description>")
            lines.append(f"\t\t</{item}>")
        lines.append(f"\t</{tag}>")
    lines.append("</class>")
    return lines


def _chunks(lines):
    chunks, current, size = [], [], 0
    for line in lines:
        length = len(line.encode("utf-8")) + 1
        if current and size + length > CHUNK_BYTES:
            chunks.append(current)
            current, size = [], 0
        current.append(line)
        size += length
    return [*chunks, current] if current else chunks


def render(ifaces, classes_text, manifest_lines, autoloads):
    classes = _classes(classes_text, manifest_lines)
    classes.setdefault("IEOS", ClassHelp("IEOS", "Object", ""))
    _ieos(classes["IEOS"], ifaces)
    helps = dict(classes)
    base = classes.get("EOSGFileTransferRequest", ClassHelp("EOSGFileTransferRequest", "EOSGRequest", ""))
    for iface in ifaces:
        for handle in iface.handles:
            helps[handle.wrapper] = _handle(iface, handle)
        for transfer in iface.transfers:
            helps[transfer.wrapper] = _transfer(iface, transfer, base)
    for help in classes.values():
        for child in help.merge:
            if child not in helps:
                helps[child] = ClassHelp(child, help.name, f"See [{help.name}].")
                helps[child].methods.update(help.methods)
    names = set(autoloads) | {"EOSGRuntime"}
    lines = [HEADER]
    for name in sorted(helps):
        lines += _xml(helps[name], names)
    xml = "\n".join(lines)
    if f'){DELIMITER}"' in xml:
        raise SpecError(f"the editor help contains ){DELIMITER}\", which ends its raw string literal")
    out = [MARKER, '#include "eosg_editor_help.h"', "", "const char *const eosg_editor_help_xml[] = {"]
    for chunk in _chunks(lines):
        body = "\n".join(chunk)
        out.append(f'    R"{DELIMITER}({body}\n){DELIMITER}",')
    out += ["    nullptr,", "};", ""]
    return "\n".join(out)


def emit(sdk, ifaces, repo, shared):
    addon = repo.joinpath(*render_heos.ADDON)
    autoloads = render_heos.read_autoloads((addon / "plugin.gd").read_text(encoding="utf-8")).values()
    manifest = repo.joinpath(*render_reference.MANIFEST).read_text(encoding="utf-8").splitlines()
    text = render(ifaces, render_reference.CLASSES.read_text(encoding="utf-8"), manifest, autoloads)
    return {repo.joinpath(*OUT): text}
