---
title: "C#"
---

The plugin ships typed C# wrappers in `addons/epic-online-services-godot/csharp/`. They are generated from the same specs and scripts as the GDScript API, so every `EOS.*` call and every high-level `H*` autoload has a C# counterpart. They need the .NET build of Godot and a C# project. A project with a `.csproj` compiles the `.cs` files in the addon automatically, and GDScript-only projects ignore them.

The wrappers call the GDScript API under the hood, so enable the plugin: it registers the autoloads they use (`EOSGRuntime` and the `H*` autoloads).

## High-level API

Each `H*` autoload is a static class in the `EOSG` namespace with the same members in C# style: `HAuth.login_anonymous_async` becomes `EOSG.HAuth.LoginAnonymousAsync`, signals are C# events and vars are properties. Methods ending in `_async` return a `Task<T>`. See the [high-level API reference](../heos-reference.md) for what each call does.

```csharp
using EOSG;
using Godot;
using GDictionary = Godot.Collections.Dictionary;

public partial class Game : Node
{
    public override async void _Ready()
    {
        HPlatform.OperationFailed += (operation, result) => GD.PushWarning($"{operation} failed: {result}");

        var credentials = new HCredentials
        {
            ProductName = "My Game",
            ProductVersion = "1.0",
            ProductId = "...",
            SandboxId = "...",
            DeploymentId = "...",
            ClientId = "...",
            ClientSecret = "...",
            EncryptionKey = "...",
        };
        if (!await HPlatform.SetupEosAsync(credentials) || !await HAuth.LoginAnonymousAsync("Player"))
        {
            return;
        }

        var lobby = await HLobbies.CreateLobbyAsync(new GDictionary
        {
            { "max_players", 4 },
            { "bucket_id", "deathmatch" },
            { "attributes", new GDictionary { { "map", "desert" } } },
        });
        if (lobby is null)
        {
            GD.Print(HLobbies.LastResult);
            return;
        }
        lobby.LobbyUpdated += () => GD.Print("map: ", lobby.GetAttributeValue("map"));
        lobby.Left += reason => GD.Print("left: ", reason);
        foreach (var member in lobby.Members)
        {
            GD.Print(member.DisplayName, member.IsOwner() ? " (owner)" : "");
        }

        lobby.SetAttribute("map", "forest");
        await lobby.UpdateAsync();
    }
}
```

`HCredentials.FromProjectSettings()` reads the credentials from the Project Settings instead.

Objects such as `HLobby`, `HLobbyMember`, `HSession`, `HStat` and `HStorageFile` are typed classes over the GDScript object, which stays available as `Native`. Two wrappers of the same object are equal, with `==` as well as `Equals`. Properties that heos keeps up to date, such as `LastResult`, `HAuth.ProductUserId` and `HLobby.LobbyId`, have no setter; their docs start with "Read-only.". Queries return the typed object or `null`, and lists return an empty `IReadOnlyList<T>` on failure, with the reason in the autoload's or object's `LastResult`:

```csharp
using EOSG;
using Godot;

foreach (var stat in await HStats.GetStatsAsync())
{
    GD.Print(stat.Name, " = ", stat.Value);
}

var lobbies = await HLobbies.SearchByBucketIdAsync("deathmatch");
var joined = lobbies.Count > 0 ? await HLobbies.JoinAsync(lobbies[0]) : null;
```

Enums keep their GDScript values: `EOS.*` enums use the low-level wrappers (`EOSG.Lobby.LobbyPermissionLevel`), and heos enums are nested in their class with C# names (`HLobby.LeaveReason.Kicked`). An enum named like a property gets the `Enum` suffix, as in Godot's own C# API:

```csharp
using EOSG;
using Godot;

HMultiplayer.Transport = HMultiplayer.TransportEnum.Enet;
HMultiplayer.PeerJoined += peerId => GD.Print(HMultiplayer.GetPeerDisplayName(peerId), " joined");
if (!await HMultiplayer.HostAsync())
{
    GD.Print(HMultiplayer.LastResult);
}
```

An event with arguments has a delegate type named after it and nested in its class, as in Godot's own C# API, so the argument names show in your editor: `HLobbies.LobbyInviteReceived` is a `HLobbies.LobbyInviteReceivedEventHandler(string inviteId, string senderProductUserId)`. An event without arguments is an `Action`.

```csharp
using EOSG;
using Godot;

public partial class Invites : Node
{
    public override void _Ready()
    {
        HLobbies.LobbyInviteReceived += OnLobbyInviteReceived;
    }

    private void OnLobbyInviteReceived(string inviteId, string senderProductUserId)
    {
        GD.Print("invite from ", senderProductUserId);
    }
}
```

Events behave like other C# events: a handler added twice is called twice, and each `-=` removes one. An event handler that is a method of a `GodotObject`, such as a `Node`, stops being called when that object is freed, for the high-level events and the low-level notifications alike. Remove other handlers, such as lambdas, with `-=`. An `...Async` call whose autoload or object is freed while it waits completes with its failure value (`false`, `null` or an empty list).

Optional parameters keep their GDScript defaults. A player id that defaults to `""`, such as `productUserId` in `HLobby.IsOwner(productUserId)` or `HStats.GetStatAsync(statName, productUserId)`, means the local player.

## Low-level API

### Calls and results

Interfaces are static classes under the `EOSG` namespace, named like the GDScript ones: `EOS.Lobby.LobbyInterface.create_lobby` becomes `EOSG.Lobby.LobbyInterface.CreateLobby`. Options are typed classes with properties, and results are typed classes over the result Dictionary, which stays available as `Raw`. The result of a call (a `...Result` class) is a `CallResult`, with `ResultCode` and `IsSuccess`. Structs inside a result, such as `Lobby.LobbyDetailsInfo`, and notification payloads are plain `Data` with only their fields. `ToString()` on Options and results prints them the way GDScript prints an Options object, with the C# type name: `Lobby.CreateLobbyResult(result_code=Success, lobby_id="...")`. Enum values print their name, also in the structs and notifications a result holds: `Lobby.LobbyDetailsInfo(lobby_id="...", permission_level=JoinViaPresence, ...)`.

```csharp
using EOSG;
using Godot;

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

Async calls return a `Request<T>` that you can await directly, also after it completed. Its `Progressed` event reports results that are not final, such as a pending login; remove a handler with `-=`. Options that default to the local user in GDScript do the same in C#.

### Names

C# names follow Godot's C# API, which writes `HTTPRequest` as `HttpRequest` and keeps `OS`:

- GDScript snake_case names become PascalCase word by word: `join_rtc_room` is `JoinRtcRoom`, `ui_event_id` is `UiEventId`.
- Constants in SCREAMING_CASE become PascalCase: `EOS.Lobby.SEARCH_BUCKET_ID` is `Lobby.SearchBucketId`.
- Class, enum, event and enum member names that come from the SDK keep their words, and an acronym of three or more letters is written as a word: `EOS.RTC.RTCInterface` is `Rtc.RtcInterface`, `EOS.Lobby.JoinRTCRoomOptions` is `Lobby.JoinRtcRoomOptions`, `EOS.P2P.NATType` is `P2P.NatType` and `EOS.Result.RTCRoomNotFound` is `Result.RtcRoomNotFound`. Two-letter acronyms stay upper case, as in `EOS.UI`, which is `UI`.

### Handles and notifications

Handle classes such as `EOSGLobbyDetails` have typed wrappers too (`EOSG.Lobby.LobbyDetails`), and results that return a handle return the wrapper:

```csharp
using EOSG;
using Godot;

var details = Lobby.LobbyInterface.CopyLobbyDetailsHandle(new Lobby.CopyLobbyDetailsHandleOptions { LobbyId = lobbyId }).LobbyDetails;
var info = details?.CopyInfo().LobbyDetailsInfo;
GD.Print(info?.MaxMembers);
details?.Dispose();
```

Handles implement `IDisposable`. The SDK releases a handle when nothing references it anymore, which for a C# wrapper is when .NET collects it. `Dispose()`, as above, or a `using` declaration releases it right away; a disposed handle throws `ObjectDisposedException`. A result returns the same wrapper every time you read its handle, and disposing that wrapper also drops the result's reference.

Notifications are C# events with a typed payload:

```csharp
using EOSG;
using Godot;

Lobby.LobbyInterface.LobbyUpdateReceived += info => GD.Print(info.LobbyId);
```

### File transfers

`PlayerDataStorage` and `TitleStorage` file transfers take typed Options like the other calls and return a `FileTransferRequest<T>`, a `Request<T>` with the `ReadFileData`, `WriteFileData` and `FileTransferProgress` events, whose payloads are `ReadFileDataInfo`, `WriteFileDataInfo` and `FileTransferProgressInfo`.

```csharp
using EOSG;
using Godot;

var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(new PlayerDataStorage.ReadFileOptions { Filename = "save.json" });
request.ReadFileData += chunk => GD.Print(chunk.DataChunk.Length, chunk.IsLastChunk ? " (last)" : "");
request.FileTransferProgress += progress => GD.Print(progress.BytesTransferred, " / ", progress.TotalFileSizeBytes);
var result = await request;
```

### Platform

`Platform.PlatformInterface.Create` and `Initialize` are hand-written and take the typed `Platform.CreateOptions` and `Platform.InitializeOptions`. `HPlatform.SetupEosAsync` does both for you; to set options it doesn't cover, pass them to `HPlatform.InitializeAsync` and `HPlatform.CreatePlatformAsync` instead:

```csharp
using EOSG;
using Godot;

var initialize = new Platform.InitializeOptions { ProductName = "My Game", ProductVersion = "1.0" };
var create = new Platform.CreateOptions
{
    ProductId = "...",
    SandboxId = "...",
    DeploymentId = "...",
    ClientId = "...",
    ClientSecret = "...",
    EncryptionKey = "...",
    Flags = Platform.PlatformFlags.DisableSocialOverlay,
    TaskNetworkTimeoutSeconds = 30,
};
if (await HPlatform.InitializeAsync(initialize) && await HPlatform.CreatePlatformAsync(create))
{
    GD.Print("platform ready");
}
```
