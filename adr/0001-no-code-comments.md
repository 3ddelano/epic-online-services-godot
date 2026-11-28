# 1. No code comments

Status: Accepted

## Context

An audit of the comments in this repository found four kinds:

- Tautologies that restate the code (`// Initialization.`, `# Clear existing achievements`, section banners).
- Stale comments that no longer match the code. For example: `isEOSValid` was documented as "true if EOS Platform is initialized" while a separate `isEOSInitialized` flag existed. A doc header for `EOSGSocket::close` was copy-pasted onto `clear_packets_from_peer`. A Godot 3 `# warning-ignore` directive had no effect in Godot 4.
- Excuses that justify a shortcut instead of fixing it ("this timer is just for the sample", "assuming the frames are 16-bit", "uncomment to run").
- Decision records that explain a non-obvious choice.

Only the last kind has lasting value, and a comment is a poor place for it. Nothing checks it against the code, and it is invisible to anyone not reading that exact line.

## Decision

Tracked files contain no comments.

- Intent is carried by names, types and small functions.
- Non-obvious decisions are recorded in `adr/`.
- Known shortcuts are tracked as issues, not explained in place.

Allowed, because they are instructions to tools or user-facing documentation rather than comments:

- GDScript `#region` / `#endregion` (required by the GDScript style in `AGENTS.md`).
- GDScript `##` doc comments inside `sample/addons/epic-online-services-godot/`. They are the Godot editor help for the plugin's public API.
- Tool directives: `clang-format off/on`, `NOLINT`, `eslint-disable`, `@ts-expect-error`, `@ts-ignore`, `prettier-ignore`, `noqa`, `type:`, `pragma:`, `shellcheck`, and a shebang on line 1.

`scripts/check_comments.py` enforces this in pre-commit (`.pre-commit-config.yaml`) and CI (`.github/workflows/lint.yml`). It covers C/C++/Objective-C, Windows `.rc`/`.rc.in`, GDScript, Python (including `SConstruct`), shell, YAML, XML, TypeScript/JavaScript/JSX/JSON, CSS, and `.gitignore`/`.gitattributes`/`.editorconfig`/`.gitmodules`/`.clang-format`. `thirdparty/`, `godot-cpp/`, Markdown, and Godot resource/config files (`.tscn`, `.tres`, `.godot`, `.cfg`, `.gdextension`) are out of scope.

### Ratchet

Not every existing comment is removed at once. `scripts/comment-baseline.json` lists the comments that remain, per file, as normalized text (a multiset, independent of line numbers).

- A comment not in the baseline fails the check. This includes an edit to a baselined comment, which counts as a new comment.
- Deleting a baselined comment also fails the check until the baseline is ratcheted down with `python3 scripts/check_comments.py --update`, so the baseline always matches reality and a deleted comment cannot quietly come back.
- `--update` refuses to add comments. `--init` rewrites the baseline from scratch; a PR that grows the baseline needs an explicit reason in review.

License and attribution notices (for example the MIT header of the vendored `touch_screen_joystick.gd`) stay in the baseline. Do not delete them.

`.clang-format` sets `FixNamespaceComments: false`, otherwise clang-format re-adds `} // namespace godot`.

## Consequences

- The baseline only shrinks. Removing its remaining entries is ordinary cleanup.
- Contributors must write an ADR or an issue where they would have written a comment.
- The tokenizers are heuristic for shell, YAML and JSX text. A false positive is fixed in the checker, not by baselining it.
