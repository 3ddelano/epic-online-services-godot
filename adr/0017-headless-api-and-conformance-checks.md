# 17. Headless API manifest and conformance checks

Status: Accepted

## Context

The plugin has no unit tests. Its public API is spread over native classes (`IEOS`, the `EOSG*` classes), the generated and hand-written parts of `eos.gd`, and the `heos/` autoloads, and nothing recorded what that API was. Generator refactors were checked for API compatibility by dumping `ClassDB` from two builds and diffing them by hand. Bugs that only appear at runtime slipped through review: signals bound twice (Godot rejects the second at startup), bindings that returned `{}` instead of a `result_code` while their interface handle was null, and a GDScript wrapper that read a key the error result does not have.

Most bindings can be exercised without credentials: before `EOS.Platform.PlatformInterface.create`, every interface handle is null, so every binding takes its null-handle path, which the generator defines (`_failure` in `scripts/gen/render_cpp.py`).

## Decision

Two checks run headless in Godot against the built plugin, locally after `scons dev_build=yes` and in CI after the Linux debug build.

- `scripts/api_check.py` runs `tests/api/dump_api.gd`, which lists every public method, signal, property, constant, enum member and class of `IEOS`, the `EOSG*` classes and every script in the addon, one sorted line per member. The result must equal the committed `tests/api/eosg_api.txt`, so every API change shows up in review as a diff of that file. With `--base-ref`, it compares against the base branch's manifest and fails on breaking changes (a removed member, a changed type or return, a new required argument, a removed default, changed signal arguments, a changed enum or constant value) unless the PR title marks the change with `!`. Added members, new optional arguments and renamed positional arguments are compatible.
- `scripts/conformance.py` runs `tests/conformance/run.gd` without creating a platform. It calls every generated binding the way users do, through its `eos.gd` function with a new Options object, and every generated handle class method on an instance without a handle, and compares each result with the value `scripts/gen` writes to `tests/conformance/cases.json`. Hand-written bindings are listed in `tests/conformance/manual_cases.json`, with a reason when they are skipped (platform lifecycle calls). Any `IEOS` method or generated handle class method without a case fails the run, and so does any engine or script error other than the expected `Parameter "<handle>" is null` lines. The leak summaries Godot prints at exit after `CONFORMANCE DONE` (`resources still in use`, `RID allocations ... leaked`) are also allowed: Godot 4.7 frees scripts that reference each other in an order-dependent loop at exit, so the sample's own scripts can show up there after unrelated `eos.gd` changes, and they say nothing about the bindings.

## Consequences

- An API change needs `python3 scripts/api_check.py --update` and a committed manifest, and a breaking one needs a `!` in the PR title.
- Godot reflection reports arguments typed with an inner class (`options: CreateLobbyOptions`) as `RefCounted`, so those types are not compared. The classes themselves and their fields are.
- The conformance test covers the null-handle path, and null options before and after a platform setup with dummy credentials (ADR 0031). Behaviour against the EOS backend still needs the sample and the `verify-eosg` skill.
