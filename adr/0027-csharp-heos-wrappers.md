# 27. Generated C# wrappers for the heos autoloads

Status: Accepted

## Context

ADR 0019 gave C# typed wrappers for the low-level `EOS.*` API only. The high-level `H*` autoloads and the objects they return (`HLobby`, `HSession`, `HStat`, ...) were reachable from C# only through `GodotObject.Call` with method names and property names as strings. The heos API changes often, so hand-written wrappers would drift.

## Decision

`scripts/gen` writes one `csharp/heos/<Name>.g.cs` per heos script with public members, from the same parsed scripts that produce the high-level docs (`scripts/gen/render_cs_heos.py`). `csharp/EOSG.cs` holds the runtime they use (`Heos`, `HObject`).

- An autoload becomes a static class (`EOSG.HAuth`) that finds its node at `/root/<Name>` on every access, so it works as soon as the autoload exists and never holds a freed node. A `class_name` script becomes a class over the GDScript object, kept as `Native`, with `new HCredentials()` when its `_init` takes no required argument. A script with only static members becomes a static class (`EOSG.HLog`).
- Vars become properties, signals become C# events, enums become `long` enums, literal constants become `const`. Names follow C#: `login_anonymous_async` becomes `LoginAnonymousAsync`, `EPIC_ACCOUNT` becomes `EpicAccount`. An enum named like a property gets the `Enum` suffix, as in Godot's own C# API (`HAuth.AutoLoginModeEnum`). Deprecated members are left out.
- Types map from the GDScript declarations: `String` to `string`, `int` to `long`, `float` to `double`, `Dictionary` and `Variant` stay Godot types, `Array[T]` returns `IReadOnlyList<T>` and is passed as `IEnumerable<T>`, `EOS.*` enums, Options and handles use the low-level wrappers, and heos classes use their wrappers. A type the generator cannot map fails the run.
- Methods ending in `_async` return `Task<T>`. Calling a GDScript coroutine from C# returns a `GDScriptFunctionState` at its first `await`, and `Heos.Await` awaits its `completed` signal, which carries the return value. A call that never suspends returns its value directly. This works the same from Godot 4.2 to 4.7.
- When the object a coroutine runs on is freed, Godot drops the coroutine and `completed` is never emitted. `Heos.Await` gets the object the call was made on and checks it on every `process_frame` while it waits. Once it is freed, the task completes with a nil result, which the wrapper turns into its failure value (`false`, `null` or an empty list). The frame check is needed because the function state cannot be asked: after the coroutine resumes and awaits again, its first state already reports itself invalid while the call is still running.
- Optional parameters keep their GDScript defaults when C# can write them (literals, enum values, `null`). `[]` and `{}` defaults become `null` and are replaced with an empty collection. Any other default, such as `HAuth.product_user_id`, becomes a trailing `null` parameter that is not passed, so GDScript evaluates its own default.
- Typed arrays are built by `HUtil._typed_array`. Godot 4.2's C# `Array<T>` is not typed on the native side, and GDScript rejects an untyped array for an `Array[String]` parameter.
- heos takes lists of ids and names as `PackedStringArray`, not `Array[String]`, so GDScript callers can pass an untyped `Array` (#485). In C# such a parameter is an `IEnumerable<string>`, passed as a `string[]`.
- Typed array properties (`HLobby.Members`) are read-only in C#. A var whose `##` doc starts with `Read-only.` gets only a getter, so assigning it does not compile. The others have setters, like the GDScript vars.
- Read-only is a doc marker because GDScript has no read-only vars. A setter that refuses writes would also refuse heos's own writes, which go through the same property (`HUtil._report_result` sets `last_result`, `HUtil._check_diff_and_set` sets lobby fields), so every such var would need a private backing var and a getter. Inferring it from usage is not possible either, since every GDScript var can be set from outside. The marker is read by people in Godot's editor help and on the docs site, and by the generator, the same way a doc starting with `Deprecated` leaves a member out. Vars are marked when heos owns their value and a write would only make the object disagree with EOS: every `last_result`, the logged in user's ids and names in `HAuth`, `HMultiplayer.lobby`, and the fields of `HLobby`, `HLobbyMember` and `HSession` that `update_async` does not send. Settings that a call reads, and the result objects games receive (`HStat`, `HUserInfo`, ...), keep their setters.
- Signals become events through a `Callable` around the handler, because the handler's arguments are converted from `Variant`. Godot disconnects a `Callable` when the object it belongs to is freed, but this one belongs to the wrapper's lambda, not to the subscriber. So the lambda first checks the handler's target: when it is a `GodotObject` that was freed, the handler is not called and the connection is removed. A handler whose target is not a `GodotObject`, such as a lambda that captures locals, is called until it is removed with `-=`.
- `tests/gen/fixture/heos/` has fixture scripts whose C# output is a golden file, and `tests/csharp/` compiles both the fixture output and the real wrappers with warnings as errors.

## Consequences

- C# games use the high-level API with typed calls, events and `await`, and `gen --check` fails when a heos change is not regenerated.
- Each call goes through `GodotObject.Call` and `Get`, so property reads cost a call each. Code that reads a property in a hot loop should keep the value.
- A wrapper object is a view: two wrappers over the same GDScript object are equal with `Equals` and `==`, and events subscribe on the GDScript object.
