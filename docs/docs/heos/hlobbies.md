---
title: HLobbies
sidebar_position: 7
description: "Autoload that creates, searches and joins lobbies, which it returns as HLobby objects, and handles lobby invites."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlobbies.gd
---

# HLobbies

Autoload, defined in `heos/hlobbies.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HLobbies`. Generated from the script's `##` comments.

Guide: [Lobbies](../topics/lobbies.md). Low-level API: [Lobby](../api/lobby.md), [RTC](../api/rtc.md), [RTCAudio](../api/rtcaudio.md), [RTCData](../api/rtcdata.md), [RTCAdmin](../api/rtcadmin.md).

Autoload that creates, searches and joins lobbies, which it returns as [`HLobby`](./hlobby.md) objects, and handles lobby invites.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `int` | [`max_search_results`](#max_search_results) | `25` |
| `bool` | [`presence_enabled`](#presence_enabled) | `true` |
| `Dictionary` | [`local_rtc_options`](#local_rtc_options) | `{` |

## Methods

| Returns | Method |
| --- | --- |
| [`HLobby`](./hlobby.md) | [`create_lobby_async`](#create_lobby_async)`(settings: Variant = {})` |
| [`Array[HLobby]`](./hlobby.md) | [`get_joined_lobbies`](#get_joined_lobbies)`()` |
| [`HLobby`](./hlobby.md) | [`get_lobby`](#get_lobby)`(lobby_id: String)` |
| [`HLobby`](./hlobby.md) | [`join_by_id_async`](#join_by_id_async)`(lobby_id: String)` |
| [`HLobby`](./hlobby.md) | [`join_async`](#join_async)`(lobby: HLobby)` |
| `Array[String]` | [`query_invites_async`](#query_invites_async)`()` |
| [`HLobby`](./hlobby.md) | [`get_lobby_by_invite_id`](#get_lobby_by_invite_id)`(invite_id: String)` |
| [`HLobby`](./hlobby.md) | [`join_by_invite_async`](#join_by_invite_async)`(invite_id: String)` |
| `bool` | [`reject_invite_async`](#reject_invite_async)`(invite_id: String)` |
| [`Array[HLobby]`](./hlobby.md) | [`search_by_product_user_id_async`](#search_by_product_user_id_async)`(product_user_id: String)` |
| [`Array[HLobby]`](./hlobby.md) | [`search_by_attribute_async`](#search_by_attribute_async)`(attributes: Variant)` |
| [`Array[HLobby]`](./hlobby.md) | [`search_by_lobby_id_async`](#search_by_lobby_id_async)`(lobby_id: String)` |
| [`Array[HLobby]`](./hlobby.md) | [`search_by_bucket_id_async`](#search_by_bucket_id_async)`(bucket_id: String)` |
| [`EOSGLobbySearch`](../api/lobby.md#eosglobbysearch) | [`create_search`](#create_search)`(opts: EOS.Lobby.CreateLobbySearchOptions)` |
| [`Array[HLobby]`](./hlobby.md) | [`search_async`](#search_async)`(lobby_search: EOSGLobbySearch)` |

## Signals

### lobby_invite_received {#lobby_invite_received}

```gdscript
signal lobby_invite_received(invite_id: String, sender_product_user_id: String)
```

C#: `HLobbies.LobbyInviteReceived`

Emitted when the local user receives a lobby invite.<br /> `invite_id` is passed to [`join_by_invite_async()`](#join_by_invite_async) or [`get_lobby_by_invite_id()`](#get_lobby_by_invite_id).<br /> `sender_product_user_id` is the product user id of the player who sent the invite.<br /> An invite sent within about a second of sign-in, before EOS has started delivering notifications to this player, is stored without emitting this signal, so also call [`query_invites_async()`](#query_invites_async) after sign-in.

### join_requested {#join_requested}

```gdscript
signal join_requested(lobby: HLobby, invite_id: String)
```

C#: `HLobbies.JoinRequested`

Emitted when the local player accepts a lobby invite in the Epic social overlay, or clicks Join on a friend who is in a lobby.<br /> `lobby` is the lobby to join, like a search result: pass it to [`join_async()`](#join_async). HLobbies doesn't join it on its own, so the game can first leave its current lobby or match, or ask the player.<br /> `invite_id` is the id of the accepted invite, or empty when the player clicked Join.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HLobbies.LastResult`

Read-only. Result of the last call on HLobbies that talked to EOS: `EOS.Result.Success` when it worked

### max_search_results {#max_search_results}

```gdscript
var max_search_results: int = 25
```

C#: `HLobbies.MaxSearchResults`

The maximum number of lobbies to return in search calls.<br /> Except for [`create_search()`](#create_search) and [`search_async()`](#search_async)

### presence_enabled {#presence_enabled}

```gdscript
var presence_enabled: bool = true
```

C#: `HLobbies.PresenceEnabled`

Whether lobbies the player creates or joins show in their Epic presence. Used only when the player has an Epic account (see [`HAuth.has_epic_account()`](./hauth.md#has_epic_account)): a player without one is never in a presence lobby, so they can be in several lobbies at once. A player with one can be in only one presence lobby at a time.

### local_rtc_options {#local_rtc_options}

```gdscript
var local_rtc_options: Dictionary = {
	flags = EOS.RTC.JoinRoomFlags.EnableDataChannel
}
```

C#: `HLobbies.LocalRtcOptions`

Local RTC options for the lobby<br /> (Optional) You can override any of the below keys.<br /> A `Dictionary` with keys:

- `flags`: A bitwise-or union of [`EOS.RTC.JoinRoomFlags`](../api/rtc.md#joinroomflags)
- `use_manual_audio_input`: `bool`
- `use_manual_audio_output`: `bool`
- `local_audio_device_input_starts_muted`: `bool`

## Method descriptions

### create_lobby_async {#create_lobby_async}

```gdscript
func create_lobby_async(settings: Variant = {}) -> HLobby
```

C#: `HLobbies.CreateLobbyAsync`

Create a new lobby and join it. Returns [`HLobby`](./hlobby.md) or `null`.<br /> `settings` is a `Dictionary` with any of these keys, or an `EOS.Lobby.CreateLobbyOptions` passed to the SDK as is:

- `max_players`: `int`, the most members the lobby allows, 1 to 64 (default `4`). `max_members` is a deprecated name for it
- `bucket_id`: `String`, used to find the lobby with [`search_by_bucket_id_async()`](#search_by_bucket_id_async), not empty (default `"default"`)
- `permission_level`: [`EOS.Lobby.LobbyPermissionLevel`](../api/lobby.md#lobbypermissionlevel) (default `PublicAdvertised`)
- `allow_invites`: `bool` (default `true`)
- `presence_enabled`: `bool`, show the lobby in the player's Epic presence (default [`presence_enabled`](#presence_enabled) when the player has an Epic account, else `false`)
- `allow_join_by_id`: `bool`, let [`join_by_id_async()`](#join_by_id_async) join an `InviteOnly` lobby, e.g. to support a platform's own invites (default `false`). It doesn't keep players out of other lobbies: EOS lets anyone with the id join a lobby that isn't `InviteOnly`.
- `rtc_room_enabled`: `bool`, create a voice and data room for the lobby, joined with [`local_rtc_options`](#local_rtc_options) (default `false`)
- `allow_host_migration`: `bool` (default `true`)
- `rejoin_after_kick_requires_invite`: `bool` (default `false`)
- `allowed_platform_ids`: `Array` of `int` (default empty, every platform)
- `attributes`: `Dictionary` of public lobby attributes, key to value (`bool`, `int`, `float` or `String`)
- `member_attributes`: `Dictionary` of public attributes for the local member, key to value

The attributes are set right after the lobby is created, so the returned lobby has them. An attribute with an empty key or a value of another type fails with `EOS.Result.InvalidParameters` before the lobby is created. If EOS rejects one, e.g. a key longer than 64 characters, the lobby is destroyed and `null` is returned.<br /> Example: `await HLobbies.create_lobby_async({max_players = 2, bucket_id = "deathmatch", attributes = {map = "desert"}})`

### get_joined_lobbies {#get_joined_lobbies}

```gdscript
func get_joined_lobbies() -> Array[HLobby]
```

C#: `HLobbies.GetJoinedLobbies`

Returns the lobbies the local player created or joined through [`HLobbies`](./hlobbies.md) and is still in. A lobby is forgotten when it emits [`HLobby.left`](./hlobby.md#left).<br /> It returns the same [`HLobby`](./hlobby.md) objects the create and join calls returned, so a game can drop its own reference and get the lobby back here.

### get_lobby {#get_lobby}

```gdscript
func get_lobby(lobby_id: String) -> HLobby
```

C#: `HLobbies.GetLobby`

Returns the lobby with `lobby_id` that the local player created or joined and is still in, or `null`. See [`get_joined_lobbies()`](#get_joined_lobbies).

### join_by_id_async {#join_by_id_async}

```gdscript
func join_by_id_async(lobby_id: String) -> HLobby
```

C#: `HLobbies.JoinByIdAsync`

Join a lobby by its id, without a search. EOS allows it for any lobby that isn't `InviteOnly`, and for an `InviteOnly` lobby only when it was created with `allow_join_by_id`; otherwise it fails with `EOS.Result.LobbyNoPermission`.<br /> Returns [`HLobby`](./hlobby.md) or `null`

### join_async {#join_async}

```gdscript
func join_async(lobby: HLobby) -> HLobby
```

C#: `HLobbies.JoinAsync`

Join an existing lobby e.g. one returned from search. Returns [`HLobby`](./hlobby.md) or `null`

### query_invites_async {#query_invites_async}

```gdscript
func query_invites_async() -> Array[String]
```

C#: `HLobbies.QueryInvitesAsync`

Query the lobby invites the local user has received.<br /> Call it after sign-in: an invite sent before sign-in or within about a second of it is stored without emitting [`lobby_invite_received`](#lobby_invite_received). Such an invite can take several seconds to show up here, so call it again later too, e.g. when showing the player their invites.<br /> Returns an `Array` of invite ids (`String`), empty on failure

### get_lobby_by_invite_id {#get_lobby_by_invite_id}

```gdscript
func get_lobby_by_invite_id(invite_id: String) -> HLobby
```

C#: `HLobbies.GetLobbyByInviteId`

Get the lobby an invite is for, without joining it, like a search result. Use [`join_async()`](#join_async) or [`join_by_invite_async()`](#join_by_invite_async) to join it.<br /> Returns [`HLobby`](./hlobby.md) or `null`

### join_by_invite_async {#join_by_invite_async}

```gdscript
func join_by_invite_async(invite_id: String) -> HLobby
```

C#: `HLobbies.JoinByInviteAsync`

Join the lobby an invite is for, e.g. one from [`lobby_invite_received`](#lobby_invite_received) or [`query_invites_async()`](#query_invites_async).<br /> Returns [`HLobby`](./hlobby.md) or `null`

### reject_invite_async {#reject_invite_async}

```gdscript
func reject_invite_async(invite_id: String) -> bool
```

C#: `HLobbies.RejectInviteAsync`

Decline a lobby invite, e.g. one from [`lobby_invite_received`](#lobby_invite_received) or [`query_invites_async()`](#query_invites_async). EOS deletes it, so [`query_invites_async()`](#query_invites_async) no longer returns it.<br /> Returns `true` if it worked, `false` with `EOS.Result.InvalidParameters` if `invite_id` is empty, or with the EOS result, e.g. `EOS.Result.NotFound` for an invite EOS doesn't know.

### search_by_product_user_id_async {#search_by_product_user_id_async}

```gdscript
func search_by_product_user_id_async(product_user_id: String) -> Array[HLobby]
```

C#: `HLobbies.SearchByProductUserIdAsync`

Search for the public lobbies the player `product_user_id` is in.<br /> Returns an `Array` of [`HLobby`](./hlobby.md), empty if none match or the search failed. Fails with `EOS.Result.InvalidParameters` when `product_user_id` is not a product user id

### search_by_attribute_async {#search_by_attribute_async}

```gdscript
func search_by_attribute_async(attributes: Variant) -> Array[HLobby]
```

C#: `HLobbies.SearchByAttributeAsync`

Search for public lobbies with the given attributes, all of which must match.<br /> `attributes` takes the same form as the `attributes` setting of [`create_lobby_async()`](#create_lobby_async), attribute key to value (`bool`, `int`, `float` or `String`), each compared with `Equal`: `{map = "desert", mode = "ranked"}`.<br /> For another comparison, pass a filter `Dictionary` with the keys `key`, `value` and `comparison` ([`EOS.ComparisonOp`](../api/enums.md#comparisonop), default `Equal`), or an `Array` of such filters and attribute Dictionaries: `[{key = "level", value = 10, comparison = EOS.ComparisonOp.GreaterThanOrEqual}]`. A Dictionary with a `key` entry is read as a filter, so an attribute named `key` needs the filter form.<br /> Fails with `EOS.Result.InvalidParameters` for an empty or malformed filter. Returns an `Array` of [`HLobby`](./hlobby.md), empty if none match or the search failed

### search_by_lobby_id_async {#search_by_lobby_id_async}

```gdscript
func search_by_lobby_id_async(lobby_id: String) -> Array[HLobby]
```

C#: `HLobbies.SearchByLobbyIdAsync`

Search for a lobby by its id. Returns an `Array` with at most one [`HLobby`](./hlobby.md), empty if none match or the search failed. A lobby that doesn't exist is no match: [`last_result`](#last_result) is `EOS.Result.Success`

### search_by_bucket_id_async {#search_by_bucket_id_async}

```gdscript
func search_by_bucket_id_async(bucket_id: String) -> Array[HLobby]
```

C#: `HLobbies.SearchByBucketIdAsync`

Search for lobbies in a bucket, set with the `bucket_id` setting of [`create_lobby_async()`](#create_lobby_async).<br /> Returns an `Array` of [`HLobby`](./hlobby.md), empty if none match or the search failed. Fails with `EOS.Result.InvalidParameters` when `bucket_id` is empty, as no lobby has an empty bucket id

### create_search {#create_search}

```gdscript
func create_search(opts: EOS.Lobby.CreateLobbySearchOptions) -> EOSGLobbySearch
```

C#: `HLobbies.CreateSearch`

(Advanced) Create a new lobby search. Returns [`EOSGLobbySearch`](../api/lobby.md#eosglobbysearch) or `null`. Use [`search_async()`](#search_async) to perform the search.

### search_async {#search_async}

```gdscript
func search_async(lobby_search: EOSGLobbySearch) -> Array[HLobby]
```

C#: `HLobbies.SearchAsync`

(Advanced) Perform the lobby search. Returns an `Array` of [`HLobby`](./hlobby.md), empty if none match or the search failed, with `EOS.Result.InvalidParameters` when `lobby_search` is `null`
