---
title: HPresence
sidebar_position: 10
---

# HPresence

Autoload, defined in `heos/hpresence.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that sets the local user's presence (status, rich text and custom data) and reads the presence of their friends. Needs an Epic account login.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HPresence that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### set_presence_async {#set_presence_async}

```gdscript
func set_presence_async(status: EOS.Presence.Status, rich_text: String, data: Dictionary = {}) -> bool
```

Sets the local user's online `status` and `rich_text` in one request, and adds or replaces the custom `data` like [`set_data_async()`](#set_data_async). Returns `true` when it worked.<br /> An empty `rich_text` clears the rich text. Data keys not in `data` keep their values.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_status_async {#set_status_async}

```gdscript
func set_status_async(status: EOS.Presence.Status) -> bool
```

Sets the local user's online status, which their friends see. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_rich_text_async {#set_rich_text_async}

```gdscript
func set_rich_text_async(text: String) -> bool
```

Sets the local user's rich text, a short line like `"Racing in Margao"` that their friends see. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### set_data_async {#set_data_async}

```gdscript
func set_data_async(data: Dictionary) -> bool
```

Adds or replaces custom key-value data in the local user's presence. Keys and values are stored as `String`s, other values are converted with `@GlobalScope.str()`. Keys not in `data` keep their values. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### remove_data_async {#remove_data_async}

```gdscript
func remove_data_async(keys: PackedStringArray) -> bool
```

Removes the custom data `keys` from the local user's presence. Returns `true` when it worked.<br /> Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### get_presence_async {#get_presence_async}

```gdscript
func get_presence_async(epic_account_id: String) -> HPresenceInfo
```

Returns the presence of the user with `epic_account_id`, or `null` on failure. Pass [`HAuth.epic_account_id`](./hauth.md#epic_account_id) for the local user.<br /> Presence is shared between friends only, so reading a user who is not a friend fails. Presence needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

## Signals

### presence_changed {#presence_changed}

```gdscript
signal presence_changed(epic_account_id: String)
```

Emitted when the presence of the local user or one of their friends changes. Call [`get_presence_async()`](#get_presence_async) to read it
