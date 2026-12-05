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
| [EOS](./api/eos.md) | The low-level API, see [`Result`](./api/enums.md#result). |
| [EOSGWidgetPeer](./api/eosgwidgetpeer.md) | Connects widgets over [`HWidgets`](./heos/hwidgets.md). |
| [EOSGRuntime](./api/eosgruntime.md) | Ticks EOS every frame. See [`EOS.is_success()`](./api/eos.md#is_success). |

## Interfaces

| Interface | High-level API | Guide |
| --- | --- | --- |
| [Widgets](./api/widgets.md) | [HWidgets](./heos/hwidgets.md) | [Widgets](./topics/widgets.md), [Advanced use](./topics/widgets.md#advanced-use) |
| [Gadgets](./api/gadgets.md) |  |  |
| [Guards](./api/guards.md) |  |  |

Enums used by several interfaces, such as `EOS.Result`, are on the [Shared enums](./api/enums.md) page.
