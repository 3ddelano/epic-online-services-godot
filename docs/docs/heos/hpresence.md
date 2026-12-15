---
title: HPresence
sidebar_position: 10
description: "Autoload that sets the local user's presence (status, rich text and custom data) and reads the presence of their friends. Needs an Epic account login."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hpresence.gd
---

# HPresence

Autoload, defined in `heos/hpresence.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HPresence`. Generated from the script's `##` comments.

Guide: [Friends](../topics/friends.md), [Presence](../topics/presence.md). Low-level API: [Friends](../api/friends.md), [Presence](../api/presence.md).

Autoload that sets the local user's presence (status, rich text and custom data) and reads the presence of their friends. Needs an Epic account login.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`set_presence_async`](#set_presence_async)`(status: EOS.Presence.Status, rich_text: String, data: Dictionary = {})` |
| `bool` | [`set_status_async`](#set_status_async)`(status: EOS.Presence.Status)` |
| `bool` | [`set_rich_text_async`](#set_rich_text_async)`(text: String)` |
| `bool` | [`set_data_async`](#set_data_async)`(data: Dictionary)` |
| `bool` | [`remove_data_async`](#remove_data_async)`(keys: PackedStringArray)` |
| `bool` | [`set_join_info_async`](#set_join_info_async)`(join_info: String)` |
| [`HPresenceInfo`](./hpresenceinfo.md) | [`get_presence_async`](#get_presence_async)`(epic_account_id: String)` |

## Signals

### presence_changed {#presence_changed}

```gdscript
signal presence_changed(epic_account_id: String)
```

C#: `HPresence.PresenceChanged`

Emitted when the presence of the local user or one of their friends changes. Call [`get_presence_async()`](#get_presence_async) to read it.<br /> It is emitted only while a user with an Epic account is logged in, so a change EOS reports during or after a logout, when the presence can no longer be read, is dropped

### join_game_requested {#join_game_requested}

```gdscript
signal join_game_requested(join_info: String, epic_account_id: String)
```

C#: `HPresence.JoinGameRequested`

Emitted when the local player clicks Join on a friend in the Epic social overlay, for a friend whose presence has join info set with [`set_join_info_async()`](#set_join_info_async).<br /> `join_info` is the friend's join info, which the game uses to join them. `epic_account_id` is the friend's Epic account id.<br /> Joining a friend's lobby or session from the overlay emits [`HLobbies.join_requested`](./hlobbies.md#join_requested) or [`HSessions.join_requested`](./hsessions.md#join_requested) instead.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HPresence.LastResult`

Read-only. Result of the last call on HPresence that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### set_presence_async {#set_presence_async}

```gdscript
func set_presence_async(status: EOS.Presence.Status, rich_text: String, data: Dictionary = {}) -> bool
```

C#: `HPresence.SetPresenceAsync`

Sets the local user's online `status` and `rich_text` in one request, and adds or replaces the custom `data` like [`set_data_async()`](#set_data_async). Returns `true` when it worked.<br /> An empty `rich_text` clears the rich text. Data keys not in `data` keep their values.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_status_async {#set_status_async}

```gdscript
func set_status_async(status: EOS.Presence.Status) -> bool
```

C#: `HPresence.SetStatusAsync`

Sets the local user's online status, which their friends see. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_rich_text_async {#set_rich_text_async}

```gdscript
func set_rich_text_async(text: String) -> bool
```

C#: `HPresence.SetRichTextAsync`

Sets the local user's rich text, a short line like `"Racing in Margao"` that their friends see. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_data_async {#set_data_async}

```gdscript
func set_data_async(data: Dictionary) -> bool
```

C#: `HPresence.SetDataAsync`

Adds or replaces custom key-value data in the local user's presence. Keys and values are stored as `String`s, other values are converted with `@GlobalScope.str()`. Keys not in `data` keep their values. An empty `data` changes nothing and returns `true`. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### remove_data_async {#remove_data_async}

```gdscript
func remove_data_async(keys: PackedStringArray) -> bool
```

C#: `HPresence.RemoveDataAsync`

Removes the custom data `keys` from the local user's presence. An empty `keys` changes nothing and returns `true`. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_join_info_async {#set_join_info_async}

```gdscript
func set_join_info_async(join_info: String) -> bool
```

C#: `HPresence.SetJoinInfoAsync`

Sets the join info in the local user's presence: a string the game defines and uses to join them, like a server address or a lobby id. Friends then get a Join button in the Epic social overlay, and clicking it emits [`join_game_requested`](#join_game_requested) in their game. An empty `join_info` removes the join info, and with it the Join button. Returns `true` when it worked.<br /> The overlay shows a Join button for only one of: a lobby with presence ([`HLobbies.presence_enabled`](./hlobbies.md#presence_enabled)), a session with presence, or join info. Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### get_presence_async {#get_presence_async}

```gdscript
func get_presence_async(epic_account_id: String) -> HPresenceInfo
```

C#: `HPresence.GetPresenceAsync`

Returns the presence of the user with `epic_account_id`, or `null` on failure. Pass [`HAuth.epic_account_id`](./hauth.md#epic_account_id) for the local user.<br /> Presence is shared between friends only, so reading a user who is not a friend fails. Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`. An id that isn't an Epic account id fails with `EOS.Result.InvalidParameters`. A product user id has the same form, so EOS gets it and fails with `EOS.Result.NotFound`
