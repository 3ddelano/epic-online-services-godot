# 19. Generated C# wrappers over the GDScript API

Status: Accepted

## Context

Godot's .NET build does not generate C# bindings for GDExtension classes. C# code could only reach the plugin through `GodotObject.Call` with method names, Options objects and result keys as strings. PR #286 proposed turning the plugin into an engine module to get C# bindings, which would mean a custom engine build for every user.

## Decision

`scripts/gen` writes one `csharp/<Interface>.g.cs` per spec into the shipped addon, plus `Enums.g.cs` with the shared top-level enums of `eos.gd`. The hand-written `csharp/EOSG.cs` holds the runtime they use, and `csharp/Manual.cs` wraps the hand-written bindings.

- The wrappers call the GDScript API in `eos.gd` (`EOS.Lobby.LobbyInterface.create_lobby`), not `IEOS`, and their Options classes are views over the GDScript Options objects. Defaults such as the local user ids, default constants and result conversions are therefore the GDScript ones, with no second copy to keep in sync.
- Options, results, struct outputs, notification payloads, handle classes and enums are typed. A result reads its values from the result Dictionary on access and keeps it as `Raw`, so a key the SDK did not fill reads as the type's default.
- Async calls return `Request<T>`, awaitable directly and also after it completed (`adr/0018-async-calls-return-requests.md`). Notifications are C# events, connected to the `IEOS` signals the same way as the heos events (`adr/0027-csharp-heos-wrappers.md`).
- Nested Options structs without a spec class and callback structs stay `Godot.Collections.Dictionary`.
- `tests/csharp/` compiles the generated files, the hand-written runtime and the fixture's `Widgets.g.cs` with warnings as errors, in the lint workflow. The .NET SDK is all it needs, not the EOS SDK.

## Consequences

- C# users get the full API with autocompletion and no custom engine build.
- Every call goes through GDScript, which costs one more call per binding. That is small next to the SDK call, and it keeps one source of truth.
- A new binding kind needs a case in `render_cs.py` as well as the C++ and GDScript renderers, and the C# compile job catches a missing one.
