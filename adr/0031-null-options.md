# 31. Bindings check for null options

Status: Accepted

## Context

Every binding that takes an Options object read its fields with `p_options->get(...)` right after the interface handle check. Passing `null` as the options read through a null pointer: before the platform exists the null-handle check returned first, so the conformance test (ADR 0017), which runs without a platform, never reached it, but once a platform existed the call crashed Godot (#589). The generated handle classes already checked for null options, after their handle check.

## Decision

- The generator writes `ERR_FAIL_NULL_V_MSG(p_options, <failure>, "options is null.")` as the first line of every binding whose Options class has fields, before the interface or handle check, so a null options object fails the same way with or without a platform. The failure is the binding's `InvalidParameters` value: `{result_code = InvalidParameters}` for a Dictionary result, an `EOSGRequest` completed with `InvalidParameters` for an async call, `InvalidParameters` for an `EOS.Result`, and otherwise the value the binding returns on any failure (`0`, `""`, `false`, an empty Array). The hand-written `EOS.Platform.PlatformInterface.initialize` and `create` check the same way.
- Options classes without fields still accept `null`: the binding never reads them, and `null` is the default of those arguments on handle classes.
- `scripts/gen` writes a `<binding>(null)` conformance case next to each case with Options. `tests/conformance/run.gd` runs every case first, then sets up a platform with dummy credentials through `HPlatform.setup_eos_async` (it needs no network or login) and runs the null cases of bindings with fields again. It doesn't rerun the other cases with a platform: with one, they would reach the SDK and have side effects. The `options is null` error, and godot-cpp's `Parameter "p_ptr" is null` line, are allowed only for the `(null)` cases. `run.gd` prints its case lines to stderr so they stay in order with the engine errors.

## Consequences

- A binding called with `null` options prints `options is null` with the binding's name and returns its failure value. With godot-cpp 4.2, which the desktop builds use, a call from GDScript also prints godot-cpp's `Parameter "p_ptr" is null` first, from its argument conversion; godot-cpp 4.3 and later (the Android build) no longer print it.
- The handle class methods that return a Dictionary and already checked for null options (`EOSGLobbyDetails.copy_attribute_by_key`, ...) now report `InvalidParameters` instead of `InvalidState` for it.
- The platform phase only proves that the null check runs before the SDK is called. Calls against a working platform still need the sample and the `verify-eosg` skill.
