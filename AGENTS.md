# EOSG (Epic Online Services Godot)

GDExtension wrapping the EOS C SDK (`src/`), shipped as a Godot plugin with a sample project (`sample/`).

## Task completion

- `scons dev_build=yes` passes (run from repo root). Output goes to `sample/addons/epic-online-services-godot/bin/<platform>/`.
- iOS builds use `./build-ios.sh` instead.

## Layout

- `src/`: one `*_interface.cpp` per EOS interface, the `IEOS` singleton (`ieos.*`, registered in `register_types.cpp`), and P2P (`EOSGMultiplayerPeer`, `EOSGPacketPeerMediator`).
- `sample/addons/epic-online-services-godot/`: the shipped plugin.
  - `eos.gd`: low-level `EOS.*` API, close to 1:1 with the C SDK. Typed Options classes (Dataclass pattern in `dataclass.gd`/`base_class.gd`); results are Dictionaries with a `result_code`.
  - `heos/`: high-level `H*` autoloads (`HAuth`, `HLobbies`, ...) with async methods and signals.
  - `runtime.gd`: `EOSGRuntime` autoload, ticks `IEOS` every frame.
- `docs/`: Docusaurus site.

Adding an EOS interface touches: the interface file in `src/`, `register_types.cpp`, Options classes in `eos.gd`, and optionally a `heos/` wrapper.

## Testing

No unit tests. The sample project is the integration test: use the `verify-eosg` skill (`.agents/skills/verify-eosg/`) to launch it, drive the UI, and capture evidence.

## Style

- C++: `.clang-format` (clang-format 16 via pre-commit), 4 spaces.
- GDScript: tabs, `#region`/`#endregion` sections (see `script_template.gd`).
- Everything else: 2 spaces (`.editorconfig`).

## Gotchas

- The EOS SDK must be extracted manually into `thirdparty/eos-sdk/SDK/`. The submodule is an empty mirror used only by CI.
- `sample/.env` holds dev credentials. Never commit it.
- Attaching a native debugger on macOS needs Godot re-signed: `codesign --entitlements debug-entitlements.plist -f -s - <Godot.app>/Contents/MacOS/Godot`.
