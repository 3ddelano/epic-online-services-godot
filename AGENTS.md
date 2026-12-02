# EOSG (Epic Online Services Godot)

GDExtension wrapping the EOS C SDK (`src/`), shipped as a Godot plugin with a sample project (`sample/`).

## Task completion

- `scons dev_build=yes` passes (run from repo root). Output goes to `sample/addons/epic-online-services-godot/bin/<platform>/`.
- iOS builds use `./build-ios.sh` instead.
- CI builds macOS and iOS only for release tags and manual runs of the Builds workflow, since GitHub's hosted macOS runners are often unavailable. For Apple-specific C++ changes, start a manual run before merging.
- `python3 scripts/check_comments.py` passes.
- `python3 scripts/gen --check` passes. The generator and its unit tests need libclang: `python3 -m pip install -r scripts/gen/requirements.txt` (the pre-commit hook installs it on its own).
- `python3 -m unittest discover -s tests -t .` passes. It needs no EOS SDK: the generator tests use the synthetic headers in `tests/gen/fixture/` and compare with `tests/gen/expected/` (refresh with `EOSG_UPDATE_GOLDEN=1` after an intended change).
- `python3 scripts/api_check.py` passes after `scons dev_build=yes`. It compares the public API of the built plugin (`IEOS`, `EOSG*` classes, `eos.gd` and `heos/`) with `tests/api/eosg_api.txt`. When the API changes on purpose, run it with `--update` and commit the manifest. CI fails a breaking change (removed or retyped member, new required argument) unless the PR title marks it with `!` (`feat!: ...`).

## Godot versions

- Minimum is Godot 4.2 (`compatibility_minimum` in `eosg.gdextension`), except Android, which needs 4.5. The `godot-cpp` submodule stays on `godot-4.2-stable`; CI builds Android against `godot-4.5-stable` with NDK r28b for 16 KB page support.
- Version-specific C++ goes behind `GODOT_CPP_VERSION_MAJOR`/`MINOR` (defined by `SConstruct`); both godot-cpp versions must compile.
- To build Android locally like CI, temporarily switch the submodule, then restore it:
  ```
  git -C godot-cpp fetch --depth 1 origin tag godot-4.5-stable
  git -C godot-cpp checkout godot-4.5-stable
  scons platform=android arch=arm64 target=template_debug dev_build=yes   # needs NDK r28b under $ANDROID_HOME/ndk/
  git submodule update godot-cpp
  ```

## Layout

- `src/`: one `*_interface.cpp` per EOS interface, the `IEOS` singleton (`ieos.*`, registered in `register_types.cpp`), and P2P (`EOSGMultiplayerPeer`, `EOSGPacketPeerMediator`).
- `src/gen/`: interfaces and their `EOSG*` handle classes (`EOSGLobbyDetails`, ...) generated from the SDK headers (`adr/0009-generated-bindings.md`). Never edit by hand: change `scripts/gen/specs/<interface>.toml` or the generator, then run `python3 scripts/gen` (needs the extracted SDK). This also rewrites the interface's `#region ... (GENERATED ...)` block in `eos.gd`.
- `sample/addons/epic-online-services-godot/`: the shipped plugin.
  - `eos.gd`: low-level `EOS.*` API, close to 1:1 with the C SDK. Typed Options classes (Dataclass pattern in `dataclass.gd`/`base_class.gd`); results are Dictionaries with a `result_code`. Async calls return an `EOSGRequest` (`await request.completed`, `adr/0018-async-calls-return-requests.md`).
  - `heos/`: high-level `H*` autoloads (`HAuth`, `HLobbies`, ...) with async methods and signals.
  - `runtime.gd`: `EOSGRuntime` autoload, ticks `IEOS` every frame.
- `docs/`: Docusaurus site.
- `adr/`: architecture decision records.

Adding an EOS interface is one new spec in `scripts/gen/specs/` and a run of `python3 scripts/gen`: the generator writes its bindings, its `eos.gd` region, its handle member and `Get*Interface` acquisition in `IEOS`, its notification registrations and its include lines. Optionally add a `heos/` wrapper. Only code the generator cannot produce yet goes in `src/<interface>_interface.cpp` and the spec's `manual` list.

## Testing

No unit tests. The sample project is the integration test: use the `verify-eosg` skill (`.agents/skills/verify-eosg/`) to launch it, drive the UI, and capture evidence.

`python3 scripts/conformance.py` (after `scons dev_build=yes`) runs headless without a platform or login: it calls every binding through `eos.gd` and every `EOSG*` handle method, checks each returns its documented failure value, and fails on any engine error other than the expected null-handle ones. Generated bindings' cases come from `scripts/gen` (`tests/conformance/cases.json`); hand-written ones are listed in `tests/conformance/manual_cases.json`, and a binding with no case fails the run. CI runs it with `scripts/api_check.py`.

## Pull requests

- Title: conventional commit style, optional scope (`fix(p2p): validate packet length before parsing`).
- Description: one line on what changed, then `## Verification` with short bullets on how it was checked: what was run live in the sample and which checks passed.
- Show anything visible with real screenshots of the sample, as a Before/After table when behavior changes. Attach them with `gh pr create --attach './shot.png#alt'` and reference them in the body as `![alt](./shot.png)`.
- Screenshots must not leak private data. Hide the EOS logs panel first (`LogsBtn` in the top bar). Look at every image for client, product, sandbox or deployment ids, user ids and display names before attaching it.
- Draft the title and description and get them approved before pushing and opening the PR.
- One concern per PR. Unrelated fixes found along the way go in their own branch and PR.

## Style

- C++: `.clang-format` (clang-format 16 via pre-commit), 4 spaces.
- GDScript: tabs, `#region`/`#endregion` sections (see `script_template.gd`).
- Everything else: 2 spaces (`.editorconfig`).
- No comments in any language (`adr/0001-no-code-comments.md`). Put non-obvious decisions in a new `adr/NNNN-*.md` and known shortcuts in an issue. GDScript `##` API docs in the shipped addon, `#region`, and tool directives are allowed. Existing comments are baselined in `scripts/comment-baseline.json`. After deleting some, run `python3 scripts/check_comments.py --update` and commit the shrunk baseline. Never grow it.

## Gotchas

- The EOS SDK must be extracted manually into `thirdparty/eos-sdk/SDK/`. The submodule is an empty mirror used only by CI.
- `sample/.env` holds dev credentials. Never commit it.
- Attaching a native debugger on macOS needs Godot re-signed: `codesign --entitlements debug-entitlements.plist -f -s - <Godot.app>/Contents/MacOS/Godot`.
