# 19. Generated C# wrappers over the GDScript API

Status: Accepted

## Context

Godot's .NET build does not generate C# bindings for GDExtension classes. C# code could only reach the plugin through `GodotObject.Call` with method names, Options objects and result keys as strings. PR #286 proposed turning the plugin into an engine module to get C# bindings, which would mean a custom engine build for every user.

## Decision

`scripts/gen` writes one `csharp/<Interface>.g.cs` per spec into the shipped addon, plus `Enums.g.cs` with the shared top-level enums of `eos.gd`. The hand-written `csharp/EOSG.cs` holds the runtime they use, and `csharp/Manual.cs` wraps the hand-written bindings.

- The wrappers call the GDScript API in `eos.gd` (`EOS.Lobby.LobbyInterface.create_lobby`), not `IEOS`, and their Options classes are views over the GDScript Options objects. Defaults such as the local user ids, default constants and result conversions are therefore the GDScript ones, with no second copy to keep in sync.
- Options, results, struct outputs, notification payloads, handle classes and enums are typed. A result reads its values from the result Dictionary on access and keeps it as `Raw`, so a key the SDK did not fill reads as the type's default. The result of a call derives from `CallResult`, which adds `ResultCode` and `IsSuccess`; struct outputs and notification payloads derive from `Data` and have only their fields.
- Names follow Godot's C# API, which writes `HTTPRequest` as `HttpRequest` and keeps `OS`: snake_case names become PascalCase word by word (`join_rtc_room` is `JoinRtcRoom`), SCREAMING_CASE constants become PascalCase (`SEARCH_BUCKET_ID` is `SearchBucketId`), and in class, enum, event and enum member names taken from the SDK an acronym of three or more letters is written as a word (`JoinRTCRoomOptions` is `JoinRtcRoomOptions`, `RTC` is `Rtc`) while two-letter acronyms stay upper case (`UI`). The strings the wrappers pass to `eos.gd` keep the GDScript names. The generator fails when two enum members differ only in acronym case.
- Handle wrappers implement `IDisposable`. The SDK handle is released when the `EOSG*` object is freed, which happens when nothing references it. A C# wrapper references it until .NET collects the wrapper, and so does every Godot `Variant` C# makes for it, until .NET finalizes that `Variant`. So `Dispose()` releases the wrapper's reference, the runtime disposes the `Variant`s it makes for a handle, a result returns the same wrapper on every read and removes the handle from `Raw` when that wrapper is disposed, and arrays of handles are cleared once wrapped. A disposed handle throws `ObjectDisposedException`.
- Async calls return `Request<T>`, awaitable directly and also after it completed (`adr/0018-async-calls-return-requests.md`). Notifications are C# events, connected to the `IEOS` signals the same way as the heos events (`adr/0027-csharp-heos-wrappers.md`).
- Nested Options structs without a spec class and callback structs stay `Godot.Collections.Dictionary`. The exceptions are hand-written: `Platform.CreateOptions`, `InitializeOptions` and `RtcOptions` in `Manual.cs`, whose GDScript classes are hand-written too, and the file transfer payloads `ReadFileDataInfo`, `WriteFileDataInfo` and `FileTransferProgressInfo` in `EOSG.cs`, which the two storage interfaces share. Request signals (`Progressed`, `ReadFileData`, ...) are C# events like the notifications.
- `tests/csharp/` compiles the generated files, the hand-written runtime and the fixture's `Widgets.g.cs` with warnings as errors, in the lint workflow. The .NET SDK is all it needs, not the EOS SDK.

## Consequences

- C# users get the full API with autocompletion and no custom engine build.
- Every call goes through GDScript, which costs one more call per binding. That is small next to the SDK call, and it keeps one source of truth.
- A new binding kind needs a case in `render_cs.py` as well as the C++ and GDScript renderers, and the C# compile job catches a missing one.
