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

## Calls without a typed wrapper

A few hand-written bindings take generic `EOSG.Options`, indexed by the GDScript field names: `EOSG.Platform.PlatformInterface.Create`, the file transfers of `PlayerDataStorage` and `TitleStorage`, and `Lobby.LobbyInterface.GetRtcRoomName`. File transfers return a `FileTransferRequest` with `OnReadFileData`, `OnWriteFileData` and `OnFileTransferProgress`.

```csharp
var read = PlayerDataStorage.NewReadFileOptions();
read["filename"] = "save.json";
var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(read);
request.OnReadFileData(chunk => GD.Print(chunk["data_chunk"].AsByteArray().Length));
var result = await request;
```
