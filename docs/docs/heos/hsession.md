---
title: HSession
sidebar_position: 31
description: "A session from HSessions: one the local player is in, which it can update, start, end and leave, or a search result to join with HSessions.join_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hsession.gd
---

# HSession

Class, defined in `heos/hsession.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HSession`. Generated from the script's `##` comments.

Guide: [Sessions](../topics/sessions.md), [Dedicated servers](../topics/dedicated-servers.md). Low-level API: [Sessions](../api/sessions.md).

A session from HSessions: one the local player is in, which it can update, start, end and leave, or a search result to join with [`HSessions.join_async()`](./hsessions.md#join_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `String` | [`session_name`](#session_name) | `""` |
| `String` | [`session_id`](#session_id) | `""` |
| `String` | [`owner_product_user_id`](#owner_product_user_id) | `""` |
| `String` | [`owner_server_client_id`](#owner_server_client_id) | `""` |
| `String` | [`host_address`](#host_address) | `""` |
| `String` | [`bucket_id`](#bucket_id) | `""` |
| `int` | [`max_players`](#max_players) | `0` |
| `int` | [`open_slots`](#open_slots) | `0` |
| [`EOS.Sessions.OnlineSessionPermissionLevel`](../api/sessions.md#onlinesessionpermissionlevel) | [`permission_level`](#permission_level) | `EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised` |
| `bool` | [`allow_join_in_progress`](#allow_join_in_progress) | `true` |
| `bool` | [`allow_invites`](#allow_invites) | `true` |
| `bool` | [`sanctions_enabled`](#sanctions_enabled) | `false` |
| `Array` | [`allowed_platform_ids`](#allowed_platform_ids) | `[]` |
| [`EOS.Sessions.OnlineSessionState`](../api/sessions.md#onlinesessionstate) | [`state`](#state) | `EOS.Sessions.OnlineSessionState.NoSession` |
| `Array[String]` | [`registered_players`](#registered_players) | `[]` |
| `Array[Dictionary]` | [`attributes`](#attributes) | `[]` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_active`](#is_active)`()` |
| `bool` | [`is_owner`](#is_owner)`(product_user_id: String = "")` |
| `Dictionary` | [`get_attribute`](#get_attribute)`(key: String)` |
| `Variant` | [`get_attribute_value`](#get_attribute_value)`(key: String, default: Variant = null)` |
| `bool` | [`set_attribute`](#set_attribute)`(key: String, value: Variant, advertisement_type: EOS.Sessions.SessionAttributeAdvertisementType = EOS.Sessions.SessionAttributeAdvertisementType.Advertise)` |
| `bool` | [`remove_attribute`](#remove_attribute)`(key: String)` |
| `bool` | [`update_async`](#update_async)`()` |
| `bool` | [`start_async`](#start_async)`()` |
| `bool` | [`end_async`](#end_async)`()` |
| `bool` | [`register_players_async`](#register_players_async)`(product_user_ids: PackedStringArray)` |
| `bool` | [`unregister_players_async`](#unregister_players_async)`(product_user_ids: PackedStringArray)` |
| `bool` | [`invite_async`](#invite_async)`(product_user_id: String)` |
| `bool` | [`refresh_async`](#refresh_async)`()` |
| `bool` | [`leave_async`](#leave_async)`()` |
| `bool` | [`destroy_async`](#destroy_async)`()` |

## Signals

### updated {#updated}

```gdscript
signal updated
```

C#: `HSession.Updated`

Emitted when the session's info, attributes or registered players change after a call on this session.<br /> EOS doesn't tell other players when the owner changes a session, so call [`refresh_async()`](#refresh_async) to see the owner's changes.

### left {#left}

```gdscript
signal left(reason: LeaveReason)
```

C#: `HSession.Left`

Emitted once when the local player is no longer in the session, with the [`LeaveReason`](#LeaveReason): after [`leave_async()`](#leave_async) or [`destroy_async()`](#destroy_async), when the social overlay asks to leave it, or when the local player logs out, which leaves every session [`HSessions`](./hsessions.md) tracks.<br /> EOS doesn't tell other players when the owner destroys the session: for them [`refresh_async()`](#refresh_async) returns `false`.

## Enumerations

### LeaveReason {#LeaveReason}

```gdscript
enum LeaveReason {
	LEFT,
	DESTROYED,
}
```

C#: `HSession.LeaveReason`

Why the local player is no longer in the session. See [`left`](#left).

- `LEFT` = `0`: The local player left with [`leave_async()`](#leave_async), or from the social overlay, and doesn't own the session.
- `DESTROYED` = `1`: The local player destroyed the session with [`destroy_async()`](#destroy_async), or the owner left it with [`leave_async()`](#leave_async), which destroys it.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HSession.LastResult`

Read-only. Result of the last call on this session that talked to EOS: `EOS.Result.Success` when it worked

### session_name {#session_name}

```gdscript
var session_name: String = ""
```

C#: `HSession.SessionName`

Read-only. The local name of the session, given to [`HSessions.create_session_async()`](./hsessions.md#create_session_async) or [`HSessions.join_async()`](./hsessions.md#join_async). Empty for a search result.

### session_id {#session_id}

```gdscript
var session_id: String = ""
```

C#: `HSession.SessionId`

Read-only. The id EOS gave the session

### owner_product_user_id {#owner_product_user_id}

```gdscript
var owner_product_user_id: String = ""
```

C#: `HSession.OwnerProductUserId`

Read-only. The product user id of the player who owns the session. Empty when a dedicated server owns it.

### owner_server_client_id {#owner_server_client_id}

```gdscript
var owner_server_client_id: String = ""
```

C#: `HSession.OwnerServerClientId`

Read-only. The client id of the dedicated server that owns the session, or empty

### host_address {#host_address}

```gdscript
var host_address: String = ""
```

C#: `HSession.HostAddress`

The address players connect to, set with the `host_address` setting. Empty if none was set.

### bucket_id {#bucket_id}

```gdscript
var bucket_id: String = ""
```

C#: `HSession.BucketId`

The bucket the session is in, searched with [`HSessions.search_by_bucket_id_async()`](./hsessions.md#search_by_bucket_id_async)

### max_players {#max_players}

```gdscript
var max_players: int = 0
```

C#: `HSession.MaxPlayers`

The number of players the session allows

### open_slots {#open_slots}

```gdscript
var open_slots: int = 0
```

C#: `HSession.OpenSlots`

Read-only. The number of free player slots: [`max_players`](#max_players) minus the registered players. EOS doesn't count joins, so a player can join a session with no open slots; [`register_players_async()`](#register_players_async) is what fails then

### permission_level {#permission_level}

```gdscript
var permission_level: EOS.Sessions.OnlineSessionPermissionLevel = EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised
```

C#: `HSession.PermissionLevel`

Who can find and join the session

### allow_join_in_progress {#allow_join_in_progress}

```gdscript
var allow_join_in_progress: bool = true
```

C#: `HSession.AllowJoinInProgress`

Whether players can join after [`start_async()`](#start_async). When `false`, a started session is left out of bucket and attribute searches, and only players registered before it started can join it

### allow_invites {#allow_invites}

```gdscript
var allow_invites: bool = true
```

C#: `HSession.AllowInvites`

Whether players in the session can invite others

### sanctions_enabled {#sanctions_enabled}

```gdscript
var sanctions_enabled: bool = false
```

C#: `HSession.SanctionsEnabled`

Read-only. Whether players sanctioned by Epic are kept out of the session

### allowed_platform_ids {#allowed_platform_ids}

```gdscript
var allowed_platform_ids: Array = []
```

C#: `HSession.AllowedPlatformIds`

The platforms that can join, or empty for every platform.<br /> After the session is created, platforms can be added but not removed: EOS adds the ids it gets to the session's list instead of replacing it. [`update_async()`](#update_async) sends only the ids added since the session was last read, and returns `false` with `EOS.Result.InvalidParameters` if an id was removed or the list was cleared. When an update fails for any reason, this goes back to the session's list.<br /> EOS may reject an id, depending on the product and the login, for example `100` (`EOS.OnlinePlatformType.Epic`) for an anonymous login, with `EOS.Result.SessionsInvalidSession`. EOS then keeps the rejected id in its own copy of the session and sends it with every later update, so every later [`update_async()`](#update_async) fails the same way: destroy the session and create a new one.

### state {#state}

```gdscript
var state: EOS.Sessions.OnlineSessionState = EOS.Sessions.OnlineSessionState.NoSession
```

C#: `HSession.State`

Read-only. The state of the session for the local player. `NoSession` for a search result.

### registered_players {#registered_players}

```gdscript
var registered_players: Array[String] = []
```

C#: `HSession.RegisteredPlayers`

The product user ids of the players registered with [`register_players_async()`](#register_players_async) on this device. EOS keeps the registered players only where they were registered, which is the owner for a real registration: for other players this stays empty, even after [`refresh_async()`](#refresh_async), unless they mirror the owner's calls.

### attributes {#attributes}

```gdscript
var attributes: Array[Dictionary] = []
```

C#: `HSession.Attributes`

The session attributes, each a `Dictionary` with `key`, `value` and `advertisement_type` ([`EOS.Sessions.SessionAttributeAdvertisementType`](../api/sessions.md#sessionattributeadvertisementtype))

## Method descriptions

### is_active {#is_active}

```gdscript
func is_active() -> bool
```

C#: `HSession.IsActive`

Returns `true` if the local player is in this session, `false` for a search result or a session that was left

### is_owner {#is_owner}

```gdscript
func is_owner(product_user_id: String = "") -> bool
```

C#: `HSession.IsOwner`

Returns `true` if `product_user_id` owns the session. Empty means the local player, or on a dedicated server where nobody is logged in, this server: then it is `true` when [`owner_server_client_id`](#owner_server_client_id) is the client id the platform was set up with.

### get_attribute {#get_attribute}

```gdscript
func get_attribute(key: String) -> Dictionary
```

C#: `HSession.GetAttribute`

Returns the session attribute `key` as a `Dictionary` with `key`, `value` and `advertisement_type`, or an empty `Dictionary` if the session has none.<br /> Keys are case-insensitive: EOS sends them to other players in upper case.

### get_attribute_value {#get_attribute_value}

```gdscript
func get_attribute_value(key: String, default: Variant = null) -> Variant
```

C#: `HSession.GetAttributeValue`

Returns the value of the session attribute `key`, or `default` if the session has none.<br /> A change made with [`set_attribute()`](#set_attribute) or [`remove_attribute()`](#remove_attribute) shows here after [`update_async()`](#update_async).

### set_attribute {#set_attribute}

```gdscript
func set_attribute(key: String, value: Variant, advertisement_type: EOS.Sessions.SessionAttributeAdvertisementType = EOS.Sessions.SessionAttributeAdvertisementType.Advertise) -> bool
```

C#: `HSession.SetAttribute`

Set a session attribute, replacing any earlier value for `key`.<br /> `value` is a `bool`, `int`, `float` or `String`. An advertised attribute can be searched with [`HSessions.search_by_attribute_async()`](./hsessions.md#search_by_attribute_async). Call [`update_async()`](#update_async) to send the change.<br /> Returns `false` with `EOS.Result.InvalidParameters` in [`last_result`](#last_result) if `key` is empty or `value` has another type. Only the owner can change attributes: in a session the local player doesn't own it fails with `EOS.Result.SessionsNoPermission`, and on a search result or a session that was left (see [`is_active()`](#is_active)) with `EOS.Result.InvalidState`.

### remove_attribute {#remove_attribute}

```gdscript
func remove_attribute(key: String) -> bool
```

C#: `HSession.RemoveAttribute`

Remove the session attribute `key`. Call [`update_async()`](#update_async) to send the change.<br /> Returns `false` with `EOS.Result.InvalidParameters` in [`last_result`](#last_result) if `key` is empty. Only the owner can change attributes: in a session the local player doesn't own it fails with `EOS.Result.SessionsNoPermission`, and on a search result or a session that was left (see [`is_active()`](#is_active)) with `EOS.Result.InvalidState`.

### update_async {#update_async}

```gdscript
func update_async() -> bool
```

C#: `HSession.UpdateAsync`

Send the pending attribute changes and the current [`bucket_id`](#bucket_id), [`max_players`](#max_players), [`permission_level`](#permission_level), [`allow_join_in_progress`](#allow_join_in_progress), [`allow_invites`](#allow_invites), [`host_address`](#host_address), and the platforms added to [`allowed_platform_ids`](#allowed_platform_ids).<br /> Returns `true` if it worked, `false` with `EOS.Result.InvalidParameters` if a platform was removed from [`allowed_platform_ids`](#allowed_platform_ids), which EOS can't do, and then nothing is sent. When it fails, [`allowed_platform_ids`](#allowed_platform_ids) goes back to the session's list; the other settings and the attribute changes stay as they are, to fix and send again.<br /> Only the owner can update a session. For a player who doesn't own it, EOS would change only the copy on this device, so it fails with `EOS.Result.SessionsNoPermission`, nothing is sent, the settings go back to the session's values and pending attribute changes are dropped.

### start_async {#start_async}

```gdscript
func start_async() -> bool
```

C#: `HSession.StartAsync`

Start the session, e.g. when the match begins. Players can still join if [`allow_join_in_progress`](#allow_join_in_progress) is `true`.<br /> For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.<br /> Returns `true` if it worked

### end_async {#end_async}

```gdscript
func end_async() -> bool
```

C#: `HSession.EndAsync`

End the session, e.g. when the match is over. It can be started again with [`start_async()`](#start_async).<br /> For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.<br /> Returns `true` if it worked

### register_players_async {#register_players_async}

```gdscript
func register_players_async(product_user_ids: PackedStringArray) -> bool
```

C#: `HSession.RegisterPlayersAsync`

Register players with the session, e.g. when they connect to the game server. Registered players count towards [`max_players`](#max_players).<br /> For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.<br /> Returns `true` if it worked, also when the players were already registered. Players sanctioned by Epic are not registered when [`sanctions_enabled`](#sanctions_enabled) is `true`. An empty `product_user_ids` fails with `EOS.Result.InvalidParameters`. It fails with `EOS.Result.SessionsTooManyPlayers` when the session is full, and with `EOS.Result.SessionsSessionInProgress` after [`start_async()`](#start_async) when [`allow_join_in_progress`](#allow_join_in_progress) is `false`.

### unregister_players_async {#unregister_players_async}

```gdscript
func unregister_players_async(product_user_ids: PackedStringArray) -> bool
```

C#: `HSession.UnregisterPlayersAsync`

Unregister players from the session, e.g. when they leave the game server.<br /> For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.<br /> Returns `true` if it worked, also when the players were not registered. An empty `product_user_ids` fails with `EOS.Result.InvalidParameters`

### invite_async {#invite_async}

```gdscript
func invite_async(product_user_id: String) -> bool
```

C#: `HSession.InviteAsync`

Invite another player to this session. The session must allow invites (see [`allow_invites`](#allow_invites)).<br /> Their game gets [`HSessions.session_invite_received`](./hsessions.md#session_invite_received) and joins with [`HSessions.join_by_invite_async()`](./hsessions.md#join_by_invite_async).<br /> Returns `true` if EOS sent the invite. An id that is not a product user id fails with `EOS.Result.InvalidParameters`; EOS doesn't tell whether a well-formed id belongs to a player. A player who is registered in this session can't be invited: it fails with `EOS.Result.SessionsInviteFailed`

### refresh_async {#refresh_async}

```gdscript
func refresh_async() -> bool
```

C#: `HSession.RefreshAsync`

Read the session again from EOS, including its attributes, and emit [`updated`](#updated) if it worked. Use it to see changes the owner made.<br /> Returns `true` if it worked, `false` if the session can't be found (e.g. it was destroyed)

### leave_async {#leave_async}

```gdscript
func leave_async() -> bool
```

C#: `HSession.LeaveAsync`

Leave the session. For the owner this destroys it, the same as [`destroy_async()`](#destroy_async).<br /> Returns `true` if it worked. On a search result or a session that was already left (see [`is_active()`](#is_active)) it fails with `EOS.Result.InvalidState`, like [`HLobby.leave_async()`](./hlobby.md#leave_async)

### destroy_async {#destroy_async}

```gdscript
func destroy_async() -> bool
```

C#: `HSession.DestroyAsync`

Destroy the session for every player. Only the owner can destroy it; other players use [`leave_async()`](#leave_async).<br /> Returns `true` if it worked
