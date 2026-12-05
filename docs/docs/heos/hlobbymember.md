---
title: HLobbyMember
sidebar_position: 24
description: "A high-level lobby member wrapper for EOSG"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlobbymember.gd
---

# HLobbyMember

Class, defined in `heos/hlobbymember.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A high-level lobby member wrapper for EOSG

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on this member that talked to EOS: `EOS.Result.Success` when it worked

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

Read-only. The member's product user id

### epic_account_id {#epic_account_id}

```gdscript
var epic_account_id: String
```

Read-only. The member's Epic account id, or empty if they have no linked Epic account.<br /> Filled in asynchronously after the member is first seen. [`HLobby.lobby_updated`](./hlobby.md#lobby_updated) is emitted when it arrives.<br /> Stays empty in lobbies returned by a search, which carry no member ids.

### display_name {#display_name}

```gdscript
var display_name: String
```

Read-only. The member's display name, or empty if they have none.<br /> Filled in asynchronously after the member is first seen. [`HLobby.lobby_updated`](./hlobby.md#lobby_updated) is emitted when it arrives.<br /> Stays empty in lobbies returned by a search, which carry no member ids.

### attributes {#attributes}

```gdscript
var attributes: Array[Dictionary] = []
```

`Array` of `Dictionary` having \{"key": String, "value": Variant, "visibility": `EOS.Lobby.LobbyAttributeVisibility` \}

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

Read-only. The member's voice state: `is_in_rtc_room`, `is_talking`, `is_locally_muted`, `is_hard_muted` and `is_audio_output_disabled` (`bool` each)

## Methods

### get_attribute {#get_attribute}

```gdscript
func get_attribute(key: String) -> Dictionary
```

Returns the member's attribute `key` as a `Dictionary` with `key`, `value` and `visibility`, or an empty `Dictionary` if not found. Keys are case-insensitive

### get_attribute_value {#get_attribute_value}

```gdscript
func get_attribute_value(key: String, default: Variant = null) -> Variant
```

Returns the value of the member's attribute `key`, or `default` if the member has none

### is_muted {#is_muted}

```gdscript
func is_muted() -> bool
```

Returns true if this member is muted

### is_hard_muted {#is_hard_muted}

```gdscript
func is_hard_muted() -> bool
```

Returns true if this member is hard muted

### is_owner {#is_owner}

```gdscript
func is_owner() -> bool
```

Returns true if this member is the lobby owner

### set_muted_async {#set_muted_async}

```gdscript
func set_muted_async(muted: bool) -> bool
```

Mute or unmute this member, depending on `muted`. Needs the lobby's RTC room ([`HLobby.rtc_room_enabled`](./hlobby.md#rtc_room_enabled)).<br /> For the local member it stops or resumes sending its audio; for another member it stops or resumes playing their audio on this device only. Another member has to be in the voice room (`rtc_state.is_in_rtc_room`), otherwise it fails with `EOS.Result.NotFound`; wait for [`rtc_state_updated`](#rtc_state_updated).<br /> Returns `true` when it worked

### set_hard_muted_async {#set_hard_muted_async}

```gdscript
func set_hard_muted_async(muted: bool) -> bool
```

Hard mute or unhard mute this member for everyone in the lobby, depending on `muted`. A hard muted member can't speak but still hears the others. Only the lobby owner can do this.<br /> Returns `true` when it worked

### kick_async {#kick_async}

```gdscript
func kick_async() -> bool
```

Kick this member from the lobby. Only the lobby owner can kick a member. Returns `true` when it worked

### promote_async {#promote_async}

```gdscript
func promote_async() -> bool
```

Make this member the lobby owner. Only the lobby owner can promote a member. Returns `true` when it worked

### toggle_mute_member_async {#toggle_mute_member_async}

```gdscript
func toggle_mute_member_async() -> bool
```

Deprecated: use [`set_muted_async()`](#set_muted_async) instead.

### toggle_hard_mute_member_async {#toggle_hard_mute_member_async}

```gdscript
func toggle_hard_mute_member_async() -> bool
```

Deprecated: use [`set_hard_muted_async()`](#set_hard_muted_async) instead.

### kick_member_async {#kick_member_async}

```gdscript
func kick_member_async() -> bool
```

Deprecated: use [`kick_async()`](#kick_async) instead.

### promote_member_async {#promote_member_async}

```gdscript
func promote_member_async() -> bool
```

Deprecated: use [`promote_async()`](#promote_async) instead.

### is_self {#is_self}

```gdscript
func is_self() -> bool
```

Returns true if the member is the current logged in user

### get_lobby {#get_lobby}

```gdscript
func get_lobby() -> HLobby
```

Returns the [`HLobby`](./hlobby.md) this member belongs to, or `null` if the lobby no longer exists.

## Signals

### rtc_state_updated {#rtc_state_updated}

```gdscript
signal rtc_state_updated
```

Emitted when the member's rtc state changes
