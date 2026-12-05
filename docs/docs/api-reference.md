---
title: Low-level API reference
---

# Low-level API reference

Every binding under `EOS.*`, by interface, and the classes the plugin adds. For what each call does in the SDK, follow the links to Epic's API reference. For the `H*` autoloads and classes, see the [high-level API reference](./heos-reference.md).

## How to read an entry

Each interface page lists the interface's enums, constants, functions and notifications, then its handle classes (such as `EOSGLobbySearch`), the classes its Options fields take, and the keys of the Dictionaries it takes and returns. Types link to their entry. A function entry has:

- The GDScript signature under `EOS.<Interface>.<Interface>Interface`, and the C# method with its return type.
- A link to the SDK function in Epic's API reference, which says what the call does.
- **Options**: the fields of the Options object it takes. Fields that default to the local user are filled in for you.
- **Returns**: the keys of the Dictionary it returns, or that its [`EOSGRequest`](./api/eosgrequest.md) completes with. `result_code` is an [`EOS.Result`](./api/enums.md#result). On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

For example, [`create_lobby_search`](./api/lobby.md#create_lobby_search) takes `CreateLobbySearchOptions` with a `max_results` field, and returns a Dictionary with `result_code` and `lobby_search`, an [`EOSGLobbySearch`](./api/lobby.md#eosglobbysearch):

```gdscript
var options := EOS.Lobby.CreateLobbySearchOptions.new()
options.max_results = 10
var result: Dictionary = EOS.Lobby.LobbyInterface.create_lobby_search(options)
if EOS.is_success(result):
	var search: EOSGLobbySearch = result.lobby_search
```

An async call such as [`create_lobby`](./api/lobby.md#create_lobby) returns an `EOSGRequest`; await its `completed` signal for the Dictionary:

```gdscript
var result: Dictionary = await EOS.Lobby.LobbyInterface.create_lobby(options).completed
```

## Classes

| Name | Description |
| --- | --- |
| [EOS](./api/eos.md) | The low-level API: one inner class per EOS interface, such as `EOS.Lobby`, the enums the interfaces share, such as [`Result`](./api/enums.md#result), and helpers for results and the local user. |
| [EOSGRuntime](./api/eosgruntime.md) | Runtime controller for Epic Online Services. This is available as the EOSGRuntime autoload. It ticks EOS every frame, also while the scene tree is paused. |
| [IEOS](./api/ieos.md) | The engine singleton that holds the EOS platform and that `eos.gd` calls. |
| [EOSGRequest](./api/eosgrequest.md) | An EOS call that completes later, returned by each async binding such as [`EOS.Lobby.LobbyInterface.create_lobby()`](./api/lobby.md#create_lobby). |
| [EOSGContinuanceToken](./api/eosgcontinuancetoken.md) | A token that finishes a login whose external credentials have no account yet. |
| [EOSGMultiplayerPeer](./api/eosgmultiplayerpeer.md) | A [MultiplayerPeer](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeer.html) that runs Godot's high-level multiplayer over EOS P2P. |
| [EOSGPacketPeerMediator](./api/eosgpacketpeermediator.md) | An engine singleton that receives the P2P packets of every [`EOSGMultiplayerPeer`](./api/eosgmultiplayerpeer.md) and sorts them into a queue per socket. |
| [EOSGFileTransferRequest](./api/eosgfiletransferrequest.md) | A file read or write in progress, an [`EOSGRequest`](./api/eosgrequest.md) with the progress of the transfer. |

## Interfaces

| Interface | High-level API | Guide |
| --- | --- | --- |
| [Platform](./api/platform.md) | [HPlatform](./heos/hplatform.md) | [Initialization](./topics/initialization.md), [Logging](./topics/logging.md), [Error handling](./topics/error-handling.md) |
| [Logging](./api/logging.md) | [HPlatform](./heos/hplatform.md) | [Initialization](./topics/initialization.md), [Logging](./topics/logging.md), [Error handling](./topics/error-handling.md) |
| [Version](./api/version.md) | [HPlatform](./heos/hplatform.md) | [Initialization](./topics/initialization.md), [Logging](./topics/logging.md), [Error handling](./topics/error-handling.md) |
| [Auth](./api/auth.md) | [HAuth](./heos/hauth.md) | [Authentication](./topics/authentication.md), [External logins](./topics/external-logins.md) |
| [Connect](./api/connect.md) | [HAuth](./heos/hauth.md) | [Authentication](./topics/authentication.md), [External logins](./topics/external-logins.md) |
| [UserInfo](./api/userinfo.md) | [HAuth](./heos/hauth.md) | [Authentication](./topics/authentication.md), [External logins](./topics/external-logins.md) |
| [Friends](./api/friends.md) | [HFriends](./heos/hfriends.md), [HPresence](./heos/hpresence.md) | [Friends](./topics/friends.md), [Presence](./topics/presence.md) |
| [Presence](./api/presence.md) | [HFriends](./heos/hfriends.md), [HPresence](./heos/hpresence.md) | [Friends](./topics/friends.md), [Presence](./topics/presence.md) |
| [Lobby](./api/lobby.md) | [HLobbies](./heos/hlobbies.md) | [Lobbies](./topics/lobbies.md) |
| [RTC](./api/rtc.md) | [HLobbies](./heos/hlobbies.md) | [Lobbies](./topics/lobbies.md) |
| [RTCAudio](./api/rtcaudio.md) | [HLobbies](./heos/hlobbies.md) | [Lobbies](./topics/lobbies.md) |
| [RTCData](./api/rtcdata.md) | [HLobbies](./heos/hlobbies.md) | [Lobbies](./topics/lobbies.md) |
| [RTCAdmin](./api/rtcadmin.md) | [HLobbies](./heos/hlobbies.md) | [Lobbies](./topics/lobbies.md) |
| [P2P](./api/p2p.md) | [HMultiplayer](./heos/hmultiplayer.md), [HP2P](./heos/hp2p.md) | [Multiplayer](./topics/multiplayer.md) |
| [Sessions](./api/sessions.md) | [HSessions](./heos/hsessions.md) | [Sessions](./topics/sessions.md), [Dedicated servers](./topics/dedicated-servers.md) |
| [PlayerDataStorage](./api/playerdatastorage.md) | [HStorage](./heos/hstorage.md) | [Cloud saves](./topics/cloud-saves.md) |
| [TitleStorage](./api/titlestorage.md) | [HStorage](./heos/hstorage.md) | [Cloud saves](./topics/cloud-saves.md) |
| [Achievements](./api/achievements.md) | [HAchievements](./heos/hachievements.md) | [Achievements](./topics/achievements.md) |
| [Stats](./api/stats.md) | [HStats](./heos/hstats.md), [HLeaderboards](./heos/hleaderboards.md) | [Stats and leaderboards](./topics/stats-and-leaderboards.md) |
| [Leaderboards](./api/leaderboards.md) | [HStats](./heos/hstats.md), [HLeaderboards](./heos/hleaderboards.md) | [Stats and leaderboards](./topics/stats-and-leaderboards.md) |
| [Ecom](./api/ecom.md) | [HEcom](./heos/hecom.md) | [Store and ownership](./topics/store.md) |
| [UI](./api/ui.md) | [HUI](./heos/hui.md) | [Social overlay](./topics/overlay.md) |
| [AntiCheatClient](./api/anticheatclient.md) |  | [Anti-cheat](./topics/low-level-features.md#anti-cheat) |
| [AntiCheatServer](./api/anticheatserver.md) |  | [Anti-cheat](./topics/low-level-features.md#anti-cheat) |
| [Mods](./api/mods.md) |  | [Mods](./topics/low-level-features.md#mods) |
| [Reports](./api/reports.md) |  | [Reports and sanctions](./topics/low-level-features.md#reports-and-sanctions) |
| [Sanctions](./api/sanctions.md) |  | [Reports and sanctions](./topics/low-level-features.md#reports-and-sanctions) |
| [ProgressionSnapshot](./api/progressionsnapshot.md) |  | [Progression snapshots](./topics/low-level-features.md#progression-snapshots) |
| [CustomInvites](./api/custominvites.md) |  | [Custom invites](./topics/low-level-features.md#custom-invites) |
| [KWS](./api/kws.md) |  | [Other interfaces](./topics/low-level-features.md#other-interfaces) |
| [Metrics](./api/metrics.md) |  | [Other interfaces](./topics/low-level-features.md#other-interfaces) |

Enums used by several interfaces, such as `EOS.Result`, are on the [Shared enums](./api/enums.md) page.
