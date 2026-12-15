---
title: HLobbyMember
sidebar_position: 24
description: "A member of an HLobby, in HLobby.members: their ids, display name, member attributes and voice room state."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlobbymember.gd
---

# HLobbyMember

Class, defined in `heos/hlobbymember.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLobbyMember`. Generated from the script's `##` comments.

Guide: [Lobbies](../topics/lobbies.md). Low-level API: [Lobby](../api/lobby.md), [RTC](../api/rtc.md), [RTCAudio](../api/rtcaudio.md), [RTCData](../api/rtcdata.md), [RTCAdmin](../api/rtcadmin.md).

A member of an [`HLobby`](./hlobby.md), in [`HLobby.members`](./hlobby.md#members): their ids, display name, member attributes and voice room state.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `String` | [`product_user_id`](#product_user_id) |  |
| `String` | [`epic_account_id`](#epic_account_id) |  |
| `String` | [`display_name`](#display_name) |  |
| `Array[Dictionary]` | [`attributes`](#attributes) | `[]` |
| `Dictionary` | [`rtc_state`](#rtc_state) | `{` |

## Methods

| Returns | Method |
| --- | --- |
| `Dictionary` | [`get_attribute`](#get_attribute)`(key: String)` |
| `Variant` | [`get_attribute_value`](#get_attribute_value)`(key: String, default: Variant = null)` |
| `bool` | [`is_muted`](#is_muted)`()` |
| `bool` | [`is_hard_muted`](#is_hard_muted)`()` |
| `bool` | [`is_owner`](#is_owner)`()` |
| `bool` | [`set_muted_async`](#set_muted_async)`(muted: bool)` |
| `bool` | [`set_hard_muted_async`](#set_hard_muted_async)`(muted: bool)` |
| `bool` | [`kick_async`](#kick_async)`()` |
| `bool` | [`promote_async`](#promote_async)`()` |
| `bool` | [`is_self`](#is_self)`()` |
| [`HLobby`](./hlobby.md) | [`get_lobby`](#get_lobby)`()` |
| `bool` | [`toggle_mute_member_async`](#toggle_mute_member_async)`()` <span className="badge badge--warning">Deprecated</span> |
| `bool` | [`toggle_hard_mute_member_async`](#toggle_hard_mute_member_async)`()` <span className="badge badge--warning">Deprecated</span> |
| `bool` | [`kick_member_async`](#kick_member_async)`()` <span className="badge badge--warning">Deprecated</span> |
| `bool` | [`promote_member_async`](#promote_member_async)`()` <span className="badge badge--warning">Deprecated</span> |

## Signals

### rtc_state_updated {#rtc_state_updated}

```gdscript
signal rtc_state_updated
```

C#: `HLobbyMember.RtcStateUpdated`

Emitted when the member's rtc state changes

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HLobbyMember.LastResult`

Read-only. Result of the last call on this member that talked to EOS: `EOS.Result.Success` when it worked

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HLobbyMember.ProductUserId`

Read-only. The member's product user id

### epic_account_id {#epic_account_id}

```gdscript
var epic_account_id: String
```

C#: `HLobbyMember.EpicAccountId`

Read-only. The member's Epic account id, or empty if they have no linked Epic account.<br /> Filled in asynchronously after the member is first seen. [`HLobby.lobby_updated`](./hlobby.md#lobby_updated) is emitted when it arrives.<br /> Stays empty in lobbies returned by a search, which carry no member ids.

### display_name {#display_name}

```gdscript
var display_name: String
```

C#: `HLobbyMember.DisplayName`

Read-only. The member's display name, or empty if they have none.<br /> For the local member it is [`HAuth.display_name`](./hauth.md#display_name). For other members it is filled in asynchronously after the member is first seen, and [`HLobby.lobby_updated`](./hlobby.md#lobby_updated) is emitted when it arrives.<br /> EOS has no name for players who logged in anonymously or with a Device ID, so it stays empty for them on every other device. To show their names, have each player send theirs as a member attribute, e.g. `lobby.set_current_member_attribute("name", HAuth.display_name)` and [`HLobby.update_async()`](./hlobby.md#update_async), and read it with `member.get_attribute_value("name", member.display_name)`.<br /> Stays empty in lobbies returned by a search, which carry no member ids.

### attributes {#attributes}

```gdscript
var attributes: Array[Dictionary] = []
```

C#: `HLobbyMember.Attributes`

`Array` of `Dictionary` having \{"key": String, "value": Variant, "visibility": [`EOS.Lobby.LobbyAttributeVisibility`](../api/lobby.md#lobbyattributevisibility) \}

### rtc_state {#rtc_state}

```gdscript
var rtc_state: Dictionary = {
	is_in_rtc_room = false,
	is_talking = false,
	is_locally_muted = false,
	is_hard_muted = false,
	is_audio_output_disabled = false,
}
```

C#: `HLobbyMember.RtcState`

Read-only. The member's voice state: `is_in_rtc_room`, `is_talking`, `is_locally_muted`, `is_hard_muted` and `is_audio_output_disabled` (`bool` each)

## Method descriptions

### get_attribute {#get_attribute}

```gdscript
func get_attribute(key: String) -> Dictionary
```

C#: `HLobbyMember.GetAttribute`

Returns the member's attribute `key` as a `Dictionary` with `key`, `value` and `visibility`, or an empty `Dictionary` if not found. Keys are case-insensitive

### get_attribute_value {#get_attribute_value}

```gdscript
func get_attribute_value(key: String, default: Variant = null) -> Variant
```

C#: `HLobbyMember.GetAttributeValue`

Returns the value of the member's attribute `key`, or `default` if the member has none

### is_muted {#is_muted}

```gdscript
func is_muted() -> bool
```

C#: `HLobbyMember.IsMuted`

Returns `true` if this member is muted: for the local member, whether it sends no audio, which is so from the start when it joined with `local_audio_device_input_starts_muted` in [`HLobbies.local_rtc_options`](./hlobbies.md#local_rtc_options); for another member, whether the local player muted them with [`set_muted_async()`](#set_muted_async)

### is_hard_muted {#is_hard_muted}

```gdscript
func is_hard_muted() -> bool
```

C#: `HLobbyMember.IsHardMuted`

Returns true if this member is hard muted

### is_owner {#is_owner}

```gdscript
func is_owner() -> bool
```

C#: `HLobbyMember.IsOwner`

Returns true if this member is the lobby owner

### set_muted_async {#set_muted_async}

```gdscript
func set_muted_async(muted: bool) -> bool
```

C#: `HLobbyMember.SetMutedAsync`

Mute or unmute this member, depending on `muted`. Needs the lobby's RTC room ([`HLobby.rtc_room_enabled`](./hlobby.md#rtc_room_enabled)).<br /> For the local member it stops or resumes sending its audio; for another member it stops or resumes playing their audio on this device only. Another member has to be in the voice room (`rtc_state.is_in_rtc_room`), otherwise it fails with `EOS.Result.NotFound`; wait for [`rtc_state_updated`](#rtc_state_updated).<br /> Returns `true` when it worked

### set_hard_muted_async {#set_hard_muted_async}

```gdscript
func set_hard_muted_async(muted: bool) -> bool
```

C#: `HLobbyMember.SetHardMutedAsync`

Hard mute or unhard mute this member for everyone in the lobby, depending on `muted`. A hard muted member can't speak but still hears the others. Only the lobby owner can do this.<br /> Returns `true` when it worked

### kick_async {#kick_async}

```gdscript
func kick_async() -> bool
```

C#: `HLobbyMember.KickAsync`

Kick this member from the lobby. Only the lobby owner can kick a member. Returns `true` when it worked.<br /> The local player can't kick themselves: on the local member ([`is_self()`](#is_self)) it fails with `EOS.Result.InvalidParameters` without changing the lobby. Use [`HLobby.leave_async()`](./hlobby.md#leave_async) to leave

### promote_async {#promote_async}

```gdscript
func promote_async() -> bool
```

C#: `HLobbyMember.PromoteAsync`

Make this member the lobby owner. Only the lobby owner can promote a member. Returns `true` when it worked.<br /> It returns when EOS has accepted the change, a moment before the lobby has it: [`is_owner()`](#is_owner) and [`HLobby.is_owner()`](./hlobby.md#is_owner) change when [`HLobby.lobby_owner_changed`](./hlobby.md#lobby_owner_changed) is emitted

### is_self {#is_self}

```gdscript
func is_self() -> bool
```

C#: `HLobbyMember.IsSelf`

Returns true if the member is the current logged in user

### get_lobby {#get_lobby}

```gdscript
func get_lobby() -> HLobby
```

C#: `HLobbyMember.GetLobby`

Returns the [`HLobby`](./hlobby.md) this member belongs to, or `null` if the lobby no longer exists.

### toggle_mute_member_async <span className="badge badge--warning">Deprecated</span> {#toggle_mute_member_async}

```gdscript
func toggle_mute_member_async() -> bool
```

Deprecated: use [`set_muted_async()`](#set_muted_async) instead.

### toggle_hard_mute_member_async <span className="badge badge--warning">Deprecated</span> {#toggle_hard_mute_member_async}

```gdscript
func toggle_hard_mute_member_async() -> bool
```

Deprecated: use [`set_hard_muted_async()`](#set_hard_muted_async) instead.

### kick_member_async <span className="badge badge--warning">Deprecated</span> {#kick_member_async}

```gdscript
func kick_member_async() -> bool
```

Deprecated: use [`kick_async()`](#kick_async) instead.

### promote_member_async <span className="badge badge--warning">Deprecated</span> {#promote_member_async}

```gdscript
func promote_member_async() -> bool
```

Deprecated: use [`promote_async()`](#promote_async) instead.
