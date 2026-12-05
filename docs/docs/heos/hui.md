---
title: HUI
sidebar_position: 14
description: "Autoload for the Epic social overlay: opens and hides the friends list, reports when the overlay opens or closes, and sets the key that toggles it and where its notifications appear. The overlay runs on Windows with the Epic Games Launcher; opening the friends list needs an Epic account login."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hui.gd
---

# HUI

Autoload, defined in `heos/hui.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HUI`. Generated from the script's `##` comments.

Guide: [Social overlay](../topics/overlay.md). Low-level API: [UI](../api/ui.md).

Autoload for the Epic social overlay: opens and hides the friends list, reports when the overlay opens or closes, and sets the key that toggles it and where its notifications appear. The overlay runs on Windows with the Epic Games Launcher; opening the friends list needs an Epic account login.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`show_friends_async`](#show_friends_async)`()` |
| `bool` | [`hide_friends_async`](#hide_friends_async)`()` |
| `bool` | [`is_friends_visible`](#is_friends_visible)`()` |
| `bool` | [`is_overlay_visible`](#is_overlay_visible)`()` |
| `bool` | [`is_exclusive_input`](#is_exclusive_input)`()` |
| [`EOS.UI.KeyCombination`](../api/ui.md#keycombination) | [`get_toggle_friends_key`](#get_toggle_friends_key)`()` |
| `bool` | [`set_toggle_friends_key`](#set_toggle_friends_key)`(key_combination: EOS.UI.KeyCombination)` |
| [`EOS.UI.NotificationLocation`](../api/ui.md#notificationlocation) | [`get_notification_location`](#get_notification_location)`()` |
| `bool` | [`set_notification_location`](#set_notification_location)`(location: EOS.UI.NotificationLocation)` |

## Signals

### overlay_visibility_changed {#overlay_visibility_changed}

```gdscript
signal overlay_visibility_changed(visible: bool, exclusive_input: bool)
```

C#: `HUI.OverlayVisibilityChanged`

Emitted when the overlay opens or closes. While `exclusive_input` is `true` the overlay takes all input, so pause the game's input

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HUI.LastResult`

Read-only. Result of the last call on HUI that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### show_friends_async {#show_friends_async}

```gdscript
func show_friends_async() -> bool
```

C#: `HUI.ShowFriendsAsync`

Opens the friends list in the overlay. Returns `true` when it worked.<br /> Needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### hide_friends_async {#hide_friends_async}

```gdscript
func hide_friends_async() -> bool
```

C#: `HUI.HideFriendsAsync`

Hides the friends list in the overlay. Returns `true` when it worked.<br /> Needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### is_friends_visible {#is_friends_visible}

```gdscript
func is_friends_visible() -> bool
```

C#: `HUI.IsFriendsVisible`

Returns `true` when the friends list is open in the overlay. Without an Epic account login it returns `false` and fails with `EOS.Result.InvalidUser`

### is_overlay_visible {#is_overlay_visible}

```gdscript
func is_overlay_visible() -> bool
```

C#: `HUI.IsOverlayVisible`

Returns `true` while the overlay is open, as last reported by [`overlay_visibility_changed`](#overlay_visibility_changed)

### is_exclusive_input {#is_exclusive_input}

```gdscript
func is_exclusive_input() -> bool
```

C#: `HUI.IsExclusiveInput`

Returns `true` while the open overlay takes all input, as last reported by [`overlay_visibility_changed`](#overlay_visibility_changed)

### get_toggle_friends_key {#get_toggle_friends_key}

```gdscript
func get_toggle_friends_key() -> EOS.UI.KeyCombination
```

C#: `HUI.GetToggleFriendsKey`

Returns the key combination that toggles the friends overlay: an [`EOS.UI.KeyCombination`](../api/ui.md#keycombination) key, combined with modifiers such as `EOS.UI.KeyCombination.Shift`. Returns `EOS.UI.KeyCombination.None` when the platform is not set up

### set_toggle_friends_key {#set_toggle_friends_key}

```gdscript
func set_toggle_friends_key(key_combination: EOS.UI.KeyCombination) -> bool
```

C#: `HUI.SetToggleFriendsKey`

Sets the key combination that toggles the friends overlay, like `EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3`. Returns `true` when it worked. A combination the overlay can't use fails with `EOS.Result.InvalidParameters`

### get_notification_location {#get_notification_location}

```gdscript
func get_notification_location() -> EOS.UI.NotificationLocation
```

C#: `HUI.GetNotificationLocation`

Returns the corner where overlay notifications appear. Returns `EOS.UI.NotificationLocation.TopLeft` when the platform is not set up

### set_notification_location {#set_notification_location}

```gdscript
func set_notification_location(location: EOS.UI.NotificationLocation) -> bool
```

C#: `HUI.SetNotificationLocation`

Sets the corner where overlay notifications appear. Returns `true` when it worked
