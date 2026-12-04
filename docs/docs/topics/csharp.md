---
title: "C#"
---

The plugin ships typed C# wrappers in `addons/epic-online-services-godot/csharp/`. They are generated from the same specs as the GDScript API, so every `EOS.*` call has a C# counterpart. They need the .NET build of Godot and a C# project. A project with a `.csproj` compiles the `.cs` files in the addon automatically, and GDScript-only projects ignore them.

The wrappers call the GDScript API under the hood, so the plugin's autoloads (`EOSGRuntime`, and `HPlatform`/`HAuth` if you use them) must still be enabled. Create the platform and log in as usual, with `HPlatform` and `HAuth` or with the `EOSG.Platform` and `EOSG.Auth` classes.

## Calls and results

Interfaces are static classes under the `EOSG` namespace, named like the GDScript ones: `EOS.Lobby.LobbyInterface.create_lobby` becomes `EOSG.Lobby.LobbyInterface.CreateLobby`. Options are typed classes with properties, and results are typed classes over the result Dictionary, which stays available as `Raw`.

```csharp
using EOSG;

var created = await Lobby.LobbyInterface.CreateLobby(new Lobby.CreateLobbyOptions
{
    MaxLobbyMembers = 4,
    PermissionLevel = Lobby.LobbyPermissionLevel.PublicAdvertised,
    BucketId = "my_bucket",
});
if (created.IsSuccess)
{
    GD.Print(created.LobbyId);
}
```

Async calls return a `Request<T>` that you can await directly, also after it completed. `OnProgressed` reports results that are not final, such as a pending login. Options that default to the local user in GDScript do the same in C#.

## Handles and notifications

Handle classes such as `EOSGLobbyDetails` have typed wrappers too (`EOSG.Lobby.LobbyDetails`), and results that return a handle return the wrapper:

```csharp
var details = Lobby.LobbyInterface.CopyLobbyDetailsHandle(new Lobby.CopyLobbyDetailsHandleOptions { LobbyId = id }).LobbyDetails;
var info = details?.CopyInfo().LobbyDetailsInfo;
GD.Print(info?.MaxMembers);
```

Notifications are C# events with a typed payload:

```csharp
Lobby.LobbyInterface.LobbyUpdateReceived += info => GD.Print(info.LobbyId);
```

## File transfers

`PlayerDataStorage` and `TitleStorage` file transfers take typed Options like the other calls and return a `FileTransferRequest<T>`, a `Request<T>` with `OnReadFileData`, `OnWriteFileData` and `OnFileTransferProgress` for the chunk and progress Dictionaries.

```csharp
var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(new PlayerDataStorage.ReadFileOptions { Filename = "save.json" });
request.OnReadFileData(chunk => GD.Print(chunk["data_chunk"].AsByteArray().Length));
var result = await request;
```

## Calls without a typed wrapper

`EOSG.Platform.PlatformInterface.Create` and `Initialize` are hand-written and take generic `EOSG.Options` (`Platform.NewCreateOptions()`, `Platform.NewInitializeOptions()`), indexed by the GDScript field names.
