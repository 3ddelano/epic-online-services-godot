# 35. Editor help for the native classes

Status: Accepted

## Context

The editor's help showed "There is currently no description for this class" for `IEOS` and every `EOSG*` class, while the `EOS` and `H*` scripts had descriptions from their `##` comments.

Godot 4.3 added `editor_help_load_xml_from_utf8_chars_and_len` to the GDExtension interface: an extension hands the editor class reference XML, and the editor shows its descriptions. godot-cpp 4.3 and newer compile a project's `doc_classes/*.xml` into the library and call it. The plugin builds against godot-cpp 4.2 (Android against 4.5), which has neither, so a build-time switch to godot-cpp's doc support would only reach the Android libraries, which no desktop editor loads. Godot 4.2 editors have no way to load extension docs at all.

The editor takes only descriptions from this XML. Method signatures come from the bindings, so an Options argument still shows as `options: RefCounted`; naming the eos.gd Options class there would change the binding's argument type, which GDScript checks.

## Decision

`scripts/gen` writes the XML into `src/gen/editor_help.cpp` as a list of raw string literals of at most 12000 bytes each (MSVC rejects longer ones). At the editor initialization level the library asks for `editor_help_load_xml_from_utf8_chars_and_len` through godot-cpp's `get_proc_address` when the running Godot is 4.3 or newer, and passes it the joined XML. On 4.2 it does nothing, so no "non-existent interface function" error is printed.

The text is ours, never copied from the SDK headers:

- Each generated `IEOS` method names the `EOS.*` method that calls it and the Options class that method takes, and links to Epic's reference page for the function. Each notification signal names its subscribe method and lists the Dictionary keys, as `eos.gd` does.
- Each generated handle method has the same description as the matching function in `eos.gd` and names its Options class.
- The hand-written classes (`EOSGRequest`, `EOSGMultiplayerPeer`, ...) and the hand-written `IEOS` members use `scripts/gen/classes.toml`, which also feeds the docs site. An entry can set `editor` when the site's wording doesn't fit the editor. References to autoloads (`[HAuth]`) become code, because autoload scripts have no help page to link to.

## Consequences

- Godot 4.3 and newer editors show descriptions for `IEOS` and every `EOSG*` class. Godot 4.2 shows the classes without descriptions, as before.
- The library grows by the size of the XML, about 285 KB.
- A new interface, handle or `classes.toml` entry gets its editor help from `python3 scripts/gen` with no extra step.
