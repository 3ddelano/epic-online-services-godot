---
title: HLobby
sidebar_position: 23
description: "A lobby, returned by HLobbies: one the local user created or joined, which keeps itself up to date and emits signals when it changes, or a search result to join with HLobbies.join_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlobby.gd
---

# HLobby

Class, defined in `heos/hlobby.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLobby`. Generated from the script's `##` comments.

Guide: [Lobbies](../topics/lobbies.md). Low-level API: [Lobby](../api/lobby.md), [RTC](../api/rtc.md), [RTCAudio](../api/rtcaudio.md), [RTCData](../api/rtcdata.md), [RTCAdmin](../api/rtcadmin.md).

A lobby, returned by [`HLobbies`](./hlobbies.md): one the local user created or joined, which keeps itself up to date and emits signals when it changes, or a search result to join with [`HLobbies.join_async()`](./hlobbies.md#join_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `String` | [`lobby_id`](#lobby_id) |  |
| `String` | [`owner_product_user_id`](#owner_product_user_id) |  |
| `String` | [`bucket_id`](#bucket_id) |  |
| `int` | [`max_members`](#max_members) |  |
| `int` | [`open_slots`](#open_slots) |  |
| [`Array[HLobbyMember]`](./hlobbymember.md) | [`members`](#members) | `[]` |
| `bool` | [`allow_invites`](#allow_invites) |  |
| [`EOS.Lobby.LobbyPermissionLevel`](../api/lobby.md#lobbypermissionlevel) | [`permission_level`](#permission_level) |  |
| `bool` | [`presence_enabled`](#presence_enabled) |  |
| `bool` | [`allow_host_migration`](#allow_host_migration) |  |
| `Array[Dictionary]` | [`attributes`](#attributes) | `[]` |
| `bool` | [`rtc_room_enabled`](#rtc_room_enabled) |  |
| `String` | [`rtc_room_name`](#rtc_room_name) |  |
| `bool` | [`rtc_room_connected`](#rtc_room_connected) |  |
| `bool` | [`allow_join_by_id`](#allow_join_by_id) |  |
| `bool` | [`rejoin_after_kick_requires_invite`](#rejoin_after_kick_requires_invite) |  |
| `Array` | [`allowed_platform_ids`](#allowed_platform_ids) |  |
| `int` | [`available_slots`](#available_slots) <span className="badge badge--warning">Deprecated</span> |  |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_active`](#is_active)`()` |
| `bool` | [`is_owner`](#is_owner)`(product_user_id: String = "")` |
| [`HLobbyMember`](./hlobbymember.md) | [`get_member_by_product_user_id`](#get_member_by_product_user_id)`(product_user_id: String)` |
| [`HLobbyMember`](./hlobbymember.md) | [`get_current_member`](#get_current_member)`()` |
| [`HLobbyMember`](./hlobbymember.md) | [`get_owner`](#get_owner)`()` |
| `bool` | [`init_from_id`](#init_from_id)`(p_lobby_id: String)` |
| `Dictionary` | [`get_attribute`](#get_attribute)`(key: String)` |
| `Variant` | [`get_attribute_value`](#get_attribute_value)`(key: String, default: Variant = null)` |
| `bool` | [`set_attribute`](#set_attribute)`(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public)` |
| `bool` | [`remove_attribute`](#remove_attribute)`(key: String)` |
| `Dictionary` | [`get_current_member_attribute`](#get_current_member_attribute)`(key: String)` |
| `Variant` | [`get_current_member_attribute_value`](#get_current_member_attribute_value)`(key: String, default: Variant = null)` |
| `bool` | [`set_current_member_attribute`](#set_current_member_attribute)`(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public)` |
| `bool` | [`remove_current_member_attribute`](#remove_current_member_attribute)`(key: String)` |
| `Dictionary` | [`make_attribute`](#make_attribute)`(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public)` static |
| `bool` | [`update_async`](#update_async)`()` |
| `bool` | [`leave_async`](#leave_async)`()` |
| `bool` | [`destroy_async`](#destroy_async)`()` |
| `bool` | [`can_invite`](#can_invite)`(p_product_user_id: String)` |
| `bool` | [`invite_async`](#invite_async)`(product_user_id: String)` |
| `bool` | [`rtc_send_data`](#rtc_send_data)`(data: Variant)` |
| `bool` | [`rtc_send_data_raw`](#rtc_send_data_raw)`(data: PackedByteArray)` |
| `bool` | [`is_valid`](#is_valid)`()` <span className="badge badge--warning">Deprecated</span> |
| `bool` | [`add_attribute`](#add_attribute)`(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public)` <span className="badge badge--warning">Deprecated</span> |
| `bool` | [`add_current_member_attribute`](#add_current_member_attribute)`(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public)` <span className="badge badge--warning">Deprecated</span> |

## Signals

### lobby_updated {#lobby_updated}

```gdscript
signal lobby_updated
```

C#: `HLobby.LobbyUpdated`

Emitted when anything about the lobby changes, except when the local user stops being in it: see [`left`](#left) for that.

### left {#left}

```gdscript
signal left(reason: LeaveReason)
```

C#: `HLobby.Left`

Emitted once when the local user stops being in the lobby, with the [`LeaveReason`](#LeaveReason): after [`leave_async()`](#leave_async) or [`destroy_async()`](#destroy_async), when the owner kicks them, the lobby is closed, the connection to it is lost, or the local user logs out. [`lobby_id`](#lobby_id) is already empty when it is emitted

### lobby_owner_changed {#lobby_owner_changed}

```gdscript
signal lobby_owner_changed
```

C#: `HLobby.LobbyOwnerChanged`

Emitted when another member is promoted to the lobby owner. Use [`get_owner()`](#get_owner) to get the new owner.

### rtc_data_received {#rtc_data_received}

```gdscript
signal rtc_data_received(data: PackedByteArray, participant_id: String)
```

C#: `HLobby.RtcDataReceived`

Emitted when the current user in the lobby receives data through the RTC data channel.<br /> `data` is the raw bytes sent with [`rtc_send_data_raw()`](#rtc_send_data_raw) (use `@GlobalScope.bytes_to_var()` for [`rtc_send_data()`](#rtc_send_data)), and `participant_id` is the product user id of the member who sent it.

### kicked_from_lobby <span className="badge badge--warning">Deprecated</span> {#kicked_from_lobby}

```gdscript
signal kicked_from_lobby
```

Deprecated: use [`left`](#left) instead. Emitted when the local user is kicked, the lobby is closed or destroyed, or the connection to it is lost

## Enumerations

### LeaveReason {#LeaveReason}

```gdscript
enum LeaveReason {
	LEFT,
	KICKED,
	DESTROYED,
	DISCONNECTED,
}
```

C#: `HLobby.LeaveReason`

Why the local user stopped being in the lobby. See [`left`](#left).

- `LEFT` = `0`: The local user left with [`leave_async()`](#leave_async), from the social overlay, or by logging out with [`HAuth.logout_async()`](./hauth.md#logout_async).
- `KICKED` = `1`: The lobby owner kicked the local user.
- `DESTROYED` = `2`: The lobby was destroyed, by the local user with [`destroy_async()`](#destroy_async) or by logging out of a lobby they own, or by its owner.
- `DISCONNECTED` = `3`: The local user lost its connection to the lobby, or the SDK logged them out, for example when a login refresh failed.

## Constants

### RTC_DATA_MAX_SIZE_BYTES {#RTC_DATA_MAX_SIZE_BYTES}

```gdscript
const RTC_DATA_MAX_SIZE_BYTES: int = 1160
```

C#: `HLobby.RtcDataMaxSizeBytes`

The most bytes [`rtc_send_data()`](#rtc_send_data) and [`rtc_send_data_raw()`](#rtc_send_data_raw) send in one message. The SDK takes up to [`EOS.RTCData.MAX_PACKET_SIZE_BYTES`](../api/rtcdata.md#constants) (1170) bytes and reports success, but a message of more than 1160 bytes never reaches the other members.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HLobby.LastResult`

Read-only. Result of the last call on this lobby that talked to EOS: `EOS.Result.Success` when it worked

### lobby_id {#lobby_id}

```gdscript
var lobby_id: String
```

C#: `HLobby.LobbyId`

Read-only. The id of the lobby, empty once it was left or destroyed

### owner_product_user_id {#owner_product_user_id}

```gdscript
var owner_product_user_id: String
```

C#: `HLobby.OwnerProductUserId`

Read-only. The product user id of the lobby owner. See [`is_owner()`](#is_owner) and [`get_owner()`](#get_owner).

### bucket_id {#bucket_id}

```gdscript
var bucket_id: String
```

C#: `HLobby.BucketId`

The bucket the lobby is in, searched with [`HLobbies.search_by_bucket_id_async()`](./hlobbies.md#search_by_bucket_id_async). The owner can change it and send it with [`update_async()`](#update_async).

### max_members {#max_members}

```gdscript
var max_members: int
```

C#: `HLobby.MaxMembers`

The most members the lobby allows. The owner can change it and send it with [`update_async()`](#update_async).

### open_slots {#open_slots}

```gdscript
var open_slots: int
```

C#: `HLobby.OpenSlots`

Read-only. The number of free member slots

### members {#members}

```gdscript
var members: Array[HLobbyMember] = []
```

C#: `HLobby.Members`

Read-only. The members of the lobby, the local player included

### allow_invites {#allow_invites}

```gdscript
var allow_invites: bool
```

C#: `HLobby.AllowInvites`

Whether members can invite other players with [`invite_async()`](#invite_async). The owner can change it and send it with [`update_async()`](#update_async).

### permission_level {#permission_level}

```gdscript
var permission_level: EOS.Lobby.LobbyPermissionLevel
```

C#: `HLobby.PermissionLevel`

Who can find and join the lobby. The owner can change it and send it with [`update_async()`](#update_async).

### presence_enabled {#presence_enabled}

```gdscript
var presence_enabled: bool
```

C#: `HLobby.PresenceEnabled`

Read-only. Whether the lobby shows in its members' presence

### allow_host_migration {#allow_host_migration}

```gdscript
var allow_host_migration: bool
```

C#: `HLobby.AllowHostMigration`

Read-only. Whether another member becomes the owner when the owner leaves

### attributes {#attributes}

```gdscript
var attributes: Array[Dictionary] = []
```

C#: `HLobby.Attributes`

Read-only. The lobby attributes, an `Array` of `Dictionary` having \{"key": String, "value": Variant, "visibility": [`EOS.Lobby.LobbyAttributeVisibility`](../api/lobby.md#lobbyattributevisibility) \}. Change them with [`set_attribute()`](#set_attribute) and [`remove_attribute()`](#remove_attribute).

### rtc_room_enabled {#rtc_room_enabled}

```gdscript
var rtc_room_enabled: bool
```

C#: `HLobby.RtcRoomEnabled`

Read-only. Whether the lobby has a voice chat room

### rtc_room_name {#rtc_room_name}

```gdscript
var rtc_room_name: String
```

C#: `HLobby.RtcRoomName`

Read-only. The name of the lobby's voice chat room, empty when it has none

### rtc_room_connected {#rtc_room_connected}

```gdscript
var rtc_room_connected: bool
```

C#: `HLobby.RtcRoomConnected`

Read-only. Whether the local user is connected to the lobby's voice chat room. The data channel can take longer to open. See [`rtc_send_data()`](#rtc_send_data).

### allow_join_by_id {#allow_join_by_id}

```gdscript
var allow_join_by_id: bool
```

C#: `HLobby.AllowJoinById`

Read-only. Whether players can join the lobby with [`HLobbies.join_by_id_async()`](./hlobbies.md#join_by_id_async). EOS reports `true` for every lobby that isn't `InviteOnly`, whatever `allow_join_by_id` it was created with.

### rejoin_after_kick_requires_invite {#rejoin_after_kick_requires_invite}

```gdscript
var rejoin_after_kick_requires_invite: bool
```

C#: `HLobby.RejoinAfterKickRequiresInvite`

Read-only. Whether a kicked member needs an invite to join again

### allowed_platform_ids {#allowed_platform_ids}

```gdscript
var allowed_platform_ids: Array
```

C#: `HLobby.AllowedPlatformIds`

The platform ids that can join, or empty for every platform. The owner can change it and send it with [`update_async()`](#update_async).

### available_slots <span className="badge badge--warning">Deprecated</span> {#available_slots}

```gdscript
var available_slots: int
```

Deprecated: use [`open_slots`](#open_slots) instead.

## Method descriptions

### is_active {#is_active}

```gdscript
func is_active() -> bool
```

C#: `HLobby.IsActive`

Returns `true` if the local player is in this lobby: it was created or joined and not left. `false` for a search result the local player is not a member of, and after [`left`](#left). After [`left`](#left), calls on the lobby fail with `EOS.Result.InvalidState`, except [`rtc_send_data()`](#rtc_send_data) and [`rtc_send_data_raw()`](#rtc_send_data_raw), which fail with `EOS.Result.NotFound`

### is_owner {#is_owner}

```gdscript
func is_owner(product_user_id: String = "") -> bool
```

C#: `HLobby.IsOwner`

Returns `true` if `product_user_id` owns the lobby. Empty means the local player, so it is `false` when nobody is logged in.

### get_member_by_product_user_id {#get_member_by_product_user_id}

```gdscript
func get_member_by_product_user_id(product_user_id: String) -> HLobbyMember
```

C#: `HLobby.GetMemberByProductUserId`

Returns a [`HLobbyMember`](./hlobbymember.md) based on product user id or null

### get_current_member {#get_current_member}

```gdscript
func get_current_member() -> HLobbyMember
```

C#: `HLobby.GetCurrentMember`

Returns the current lobby member [`HLobbyMember`](./hlobbymember.md) or null

### get_owner {#get_owner}

```gdscript
func get_owner() -> HLobbyMember
```

C#: `HLobby.GetOwner`

Returns [`HLobbyMember`](./hlobbymember.md) or null

### init_from_id {#init_from_id}

```gdscript
func init_from_id(p_lobby_id: String) -> bool
```

C#: `HLobby.InitFromId`

Fill the lobby from `p_lobby_id`, a lobby the local player is in. Returns `true` if it worked; on failure the lobby is left as it was.

### get_attribute {#get_attribute}

```gdscript
func get_attribute(key: String) -> Dictionary
```

C#: `HLobby.GetAttribute`

Returns the lobby attribute `key` as a `Dictionary` with `key`, `value` and `visibility`, or an empty `Dictionary` if the lobby has none.<br /> Keys are case-insensitive: EOS sends them to other players in upper case, so `"map"` arrives as `"MAP"`.

### get_attribute_value {#get_attribute_value}

```gdscript
func get_attribute_value(key: String, default: Variant = null) -> Variant
```

C#: `HLobby.GetAttributeValue`

Returns the value of the lobby attribute `key`, or `default` if the lobby has none.<br /> A change made with [`set_attribute()`](#set_attribute) or [`remove_attribute()`](#remove_attribute) shows here after [`update_async()`](#update_async).

### set_attribute {#set_attribute}

```gdscript
func set_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool
```

C#: `HLobby.SetAttribute`

Set a lobby attribute, replacing any earlier value for `key`. Call [`update_async()`](#update_async) to send the change.<br /> `value` is a `bool`, `int`, `float` or `String`.<br /> Returns `false` with `EOS.Result.InvalidParameters` in [`last_result`](#last_result) if `key` is empty or `value` has another type. Only the lobby owner can set lobby attributes: for anyone else it fails with `EOS.Result.LobbyNotOwner`.

### remove_attribute {#remove_attribute}

```gdscript
func remove_attribute(key: String) -> bool
```

C#: `HLobby.RemoveAttribute`

Remove the lobby attribute `key`. Call [`update_async()`](#update_async) to send the change.<br /> Returns `false` with `EOS.Result.InvalidParameters` in [`last_result`](#last_result) if `key` is empty. Only the lobby owner can remove lobby attributes: for anyone else it fails with `EOS.Result.LobbyNotOwner`.

### get_current_member_attribute {#get_current_member_attribute}

```gdscript
func get_current_member_attribute(key: String) -> Dictionary
```

C#: `HLobby.GetCurrentMemberAttribute`

Returns the local member's attribute `key` as a `Dictionary`, or an empty `Dictionary` if not found

### get_current_member_attribute_value {#get_current_member_attribute_value}

```gdscript
func get_current_member_attribute_value(key: String, default: Variant = null) -> Variant
```

C#: `HLobby.GetCurrentMemberAttributeValue`

Returns the value of the local member's attribute `key`, or `default` if it has none.<br /> A change made with [`set_current_member_attribute()`](#set_current_member_attribute) or [`remove_current_member_attribute()`](#remove_current_member_attribute) shows here after [`update_async()`](#update_async).

### set_current_member_attribute {#set_current_member_attribute}

```gdscript
func set_current_member_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool
```

C#: `HLobby.SetCurrentMemberAttribute`

Set an attribute on the local member, replacing any earlier value for `key`.<br /> `value` is a `bool`, `int`, `float` or `String`. Call [`update_async()`](#update_async) to send the change.<br /> Returns `false` with `EOS.Result.InvalidState` in [`last_result`](#last_result) if the local user is not in the lobby, or `EOS.Result.InvalidParameters` if `key` is empty or `value` has another type

### remove_current_member_attribute {#remove_current_member_attribute}

```gdscript
func remove_current_member_attribute(key: String) -> bool
```

C#: `HLobby.RemoveCurrentMemberAttribute`

Remove the local member's attribute `key`. Call [`update_async()`](#update_async) to send the change.<br /> Returns `false` with `EOS.Result.InvalidState` in [`last_result`](#last_result) if the local user is not in the lobby, or `EOS.Result.InvalidParameters` if `key` is empty

### make_attribute {#make_attribute}

```gdscript
static func make_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> Dictionary
```

C#: `HLobby.MakeAttribute`

Helper function to create an attribute with key, value and visibility

### update_async {#update_async}

```gdscript
func update_async() -> bool
```

C#: `HLobby.UpdateAsync`

Send the pending changes to the lobby: the local member's attributes, and for the owner the lobby attributes and the current [`max_members`](#max_members), [`bucket_id`](#bucket_id), [`permission_level`](#permission_level), [`allow_invites`](#allow_invites) and [`allowed_platform_ids`](#allowed_platform_ids). Returns `true` if it worked.<br /> If any change fails, e.g. an attribute key longer than 64 characters, nothing is sent, [`last_result`](#last_result) holds the first failing result and the changes stay pending.<br /> If a member who is not the owner changed one of those settings, it fails with `EOS.Result.LobbyNotOwner`, nothing is sent and the settings go back to the lobby's values.

### leave_async {#leave_async}

```gdscript
func leave_async() -> bool
```

C#: `HLobby.LeaveAsync`

Leave the lobby. Returns `true` if it worked.<br /> On a search result the local player is not a member of, or a lobby that was already left (see [`is_active()`](#is_active)), it fails with `EOS.Result.InvalidState` without asking EOS, like [`HSession.leave_async()`](./hsession.md#leave_async). When EOS no longer has the lobby, for example because its owner destroyed it at the same moment, the local player is out of it as asked: it returns `true` and emits [`left`](#left)

### destroy_async {#destroy_async}

```gdscript
func destroy_async() -> bool
```

C#: `HLobby.DestroyAsync`

Destroy the lobby. Only the owner can call this. Returns true if the destroy was successful, or EOS no longer has the lobby

### can_invite {#can_invite}

```gdscript
func can_invite(p_product_user_id: String) -> bool
```

C#: `HLobby.CanInvite`

Returns `true` if the local player can invite the player `p_product_user_id` with [`invite_async()`](#invite_async): the local player is in the lobby, it allows invites and has an open slot, and `p_product_user_id` is a product user id of a player who is not in it yet

### invite_async {#invite_async}

```gdscript
func invite_async(product_user_id: String) -> bool
```

C#: `HLobby.InviteAsync`

Invite another player to this lobby. The lobby must allow invites (see [`allow_invites`](#allow_invites)).<br /> `product_user_id` is the product user id of the player to invite. Their game gets [`HLobbies.lobby_invite_received`](./hlobbies.md#lobby_invite_received) and joins with [`HLobbies.join_by_invite_async()`](./hlobbies.md#join_by_invite_async).<br /> Returns `true` if EOS sent the invite. An id that is not a product user id fails with `EOS.Result.InvalidParameters`; EOS doesn't tell whether a well-formed id belongs to a player.

### rtc_send_data {#rtc_send_data}

```gdscript
func rtc_send_data(data: Variant) -> bool
```

C#: `HLobby.RtcSendData`

Send data as a Variant to all users in the lobby's RTC data channel. Just after joining, the data channel can still be opening even when [`rtc_room_connected`](#rtc_room_connected) is `true`. If the first send returns `false` with [`EOS.Result.UnexpectedError`](../api/enums.md#result), wait briefly and retry with a time limit. The value is encoded with `@GlobalScope.var_to_bytes()`, which adds a few bytes and does not encode objects, and the encoded message can have at most [`RTC_DATA_MAX_SIZE_BYTES`](#RTC_DATA_MAX_SIZE_BYTES) bytes: a larger one fails with [`EOS.Result.InvalidParameters`](../api/enums.md#result) and is not sent. Use [`rtc_send_data_raw()`](#rtc_send_data_raw) to encode the data yourself.

### rtc_send_data_raw {#rtc_send_data_raw}

```gdscript
func rtc_send_data_raw(data: PackedByteArray) -> bool
```

C#: `HLobby.RtcSendDataRaw`

Send raw bytes as PackedByteArray to all users in the lobby's RTC data channel. Like [`rtc_send_data()`](#rtc_send_data), the first send can fail with [`EOS.Result.UnexpectedError`](../api/enums.md#result) while the data channel opens. Wait briefly and retry with a time limit. `data` can have at most [`RTC_DATA_MAX_SIZE_BYTES`](#RTC_DATA_MAX_SIZE_BYTES) bytes: a larger message fails with [`EOS.Result.InvalidParameters`](../api/enums.md#result) and is not sent.

### is_valid <span className="badge badge--warning">Deprecated</span> {#is_valid}

```gdscript
func is_valid() -> bool
```

Deprecated: use [`is_active()`](#is_active) instead. Returns `true` while the lobby has a [`lobby_id`](#lobby_id), also for a search result

### add_attribute <span className="badge badge--warning">Deprecated</span> {#add_attribute}

```gdscript
func add_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool
```

Deprecated: use [`set_attribute()`](#set_attribute) instead.

### add_current_member_attribute <span className="badge badge--warning">Deprecated</span> {#add_current_member_attribute}

```gdscript
func add_current_member_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool
```

Deprecated: use [`set_current_member_attribute()`](#set_current_member_attribute) instead.
