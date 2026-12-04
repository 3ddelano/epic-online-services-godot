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
- Optional parameters keep their GDScript defaults when C# can write them (literals, enum values, `null`). `[]` and `{}` defaults become `null` and are replaced with an empty collection. Any other default, such as `HAuth.product_user_id`, becomes a trailing `null` parameter that is not passed, so GDScript evaluates its own default.
- Typed arrays are built by `HUtil._typed_array`. Godot 4.2's C# `Array<T>` is not typed on the native side, and GDScript rejects an untyped array for an `Array[String]` parameter.
- Typed array properties (`HLobby.Members`) are read-only in C#. The others have setters, like the GDScript vars.
- `tests/gen/fixture/heos/` has fixture scripts whose C# output is a golden file, and `tests/csharp/` compiles both the fixture output and the real wrappers with warnings as errors.

## Consequences

- C# games use the high-level API with typed calls, events and `await`, and `gen --check` fails when a heos change is not regenerated.
- Each call goes through `GodotObject.Call` and `Get`, so property reads cost a call each. Code that reads a property in a hot loop should keep the value.
- A wrapper object is a view: two wrappers over the same GDScript object are equal, and events subscribe on the GDScript object.
