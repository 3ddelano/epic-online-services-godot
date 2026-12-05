---
title: UI
---

# UI

GDScript: `EOS.UI`. C#: `EOSG.UI`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HUI](../heos/hui.md). Guide: [Social overlay](../topics/overlay.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### NotificationLocation

SDK: [EOS_UI_ENotificationLocation](https://dev.epicgames.com/docs/api-ref/enums/eos-ui-e-notification-location)

| Name | Value |
| --- | --- |
| `TopLeft` | 0 |
| `TopRight` | 1 |
| `BottomLeft` | 2 |
| `BottomRight` | 3 |

### OnScreenKeyboardBehavior

SDK: [EOS_UI_EOnScreenKeyboardBehavior](https://dev.epicgames.com/docs/api-ref/enums/eos-ui-e-on-screen-keyboard-behavior)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Notification` | 1 |
| `Native` | 2 |

### OnScreenKeyboardType

SDK: [EOS_UI_EOnScreenKeyboardType](https://dev.epicgames.com/docs/api-ref/enums/eos-ui-e-on-screen-keyboard-type)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Default` | 1 |
| `Text` | 2 |
| `TelephoneNumber` | 3 |
| `URL` | 4 |
| `Email` | 5 |
| `Numeric` | 6 |
| `Decimal` | 7 |
| `Search` | 8 |

### KeyCombination

SDK: [EOS_UI_EKeyCombination](https://dev.epicgames.com/docs/api-ref/enums/eos-ui-e-key-combination)

| Name | Value |
| --- | --- |
| `ModifierShift` | 16 |
| `KeyTypeMask` | 65535 |
| `ModifierMask` | -65536 |
| `Shift` | 65536 |
| `Control_` | 131072 |
| `Alt` | 262144 |
| `Meta` | 524288 |
| `AltGr` | 1048576 |
| `ValidModifierMask` | 2031616 |
| `None` | 0 |
| `Space` | 1 |
| `Backspace` | 2 |
| `Tab` | 3 |
| `Escape` | 4 |
| `PageUp` | 5 |
| `PageDown` | 6 |
| `End` | 7 |
| `Home` | 8 |
| `Insert` | 9 |
| `Delete` | 10 |
| `Left` | 11 |
| `Up` | 12 |
| `Right` | 13 |
| `Down` | 14 |
| `Key0` | 15 |
| `Key1` | 16 |
| `Key2` | 17 |
| `Key3` | 18 |
| `Key4` | 19 |
| `Key5` | 20 |
| `Key6` | 21 |
| `Key7` | 22 |
| `Key8` | 23 |
| `Key9` | 24 |
| `KeyA` | 25 |
| `KeyB` | 26 |
| `KeyC` | 27 |
| `KeyD` | 28 |
| `KeyE` | 29 |
| `KeyF` | 30 |
| `KeyG` | 31 |
| `KeyH` | 32 |
| `KeyI` | 33 |
| `KeyJ` | 34 |
| `KeyK` | 35 |
| `KeyL` | 36 |
| `KeyM` | 37 |
| `KeyN` | 38 |
| `KeyO` | 39 |
| `KeyP` | 40 |
| `KeyQ` | 41 |
| `KeyR` | 42 |
| `KeyS` | 43 |
| `KeyT` | 44 |
| `KeyU` | 45 |
| `KeyV` | 46 |
| `KeyW` | 47 |
| `KeyX` | 48 |
| `KeyY` | 49 |
| `KeyZ` | 50 |
| `Numpad0` | 51 |
| `Numpad1` | 52 |
| `Numpad2` | 53 |
| `Numpad3` | 54 |
| `Numpad4` | 55 |
| `Numpad5` | 56 |
| `Numpad6` | 57 |
| `Numpad7` | 58 |
| `Numpad8` | 59 |
| `Numpad9` | 60 |
| `NumpadAsterisk` | 61 |
| `NumpadPlus` | 62 |
| `NumpadMinus` | 63 |
| `NumpadPeriod` | 64 |
| `NumpadDivide` | 65 |
| `F1` | 66 |
| `F2` | 67 |
| `F3` | 68 |
| `F4` | 69 |
| `F5` | 70 |
| `F6` | 71 |
| `F7` | 72 |
| `F8` | 73 |
| `F9` | 74 |
| `F10` | 75 |
| `F11` | 76 |
| `F12` | 77 |
| `F13` | 78 |
| `F14` | 79 |
| `F15` | 80 |
| `F16` | 81 |
| `F17` | 82 |
| `F18` | 83 |
| `F19` | 84 |
| `F20` | 85 |
| `F21` | 86 |
| `F22` | 87 |
| `F23` | 88 |
| `F24` | 89 |
| `OemPlus` | 90 |
| `OemComma` | 91 |
| `OemMinus` | 92 |
| `OemPeriod` | 93 |
| `Oem1` | 94 |
| `Oem2` | 95 |
| `Oem3` | 96 |
| `Oem4` | 97 |
| `Oem5` | 98 |
| `Oem6` | 99 |
| `Oem7` | 100 |
| `Oem8` | 101 |
| `MaxKeyType` | 102 |

### InputStateButtonFlags

SDK: [EOS_UI_EInputStateButtonFlags](https://dev.epicgames.com/docs/api-ref/enums/eos-ui-e-input-state-button-flags)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `DPadLeft` | 1 |
| `DPadRight` | 2 |
| `DPadDown` | 4 |
| `DPadUp` | 8 |
| `FaceButtonLeft` | 16 |
| `FaceButtonRight` | 32 |
| `FaceButtonBottom` | 64 |
| `FaceButtonTop` | 128 |
| `LeftShoulder` | 256 |
| `RightShoulder` | 512 |
| `LeftTrigger` | 1024 |
| `RightTrigger` | 2048 |
| `SpecialLeft` | 4096 |
| `SpecialRight` | 8192 |
| `LeftThumbstick` | 16384 |
| `RightThumbstick` | 32768 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `ModifierShift` | int | `16` |
| `KeyTypeMask` | int | `65535` |
| `ModifierMask` | int | `-65536` |
| `Shift` | int | `65536` |
| `Control_` | int | `131072` |
| `Alt` | int | `262144` |
| `Meta` | int | `524288` |
| `AltGr` | int | `1048576` |
| `ValidModifierMask` | int | `2031616` |

## Functions

### acknowledge_event_id

```gdscript
EOS.UI.UIInterface.acknowledge_event_id(options: AcknowledgeEventIdOptions) -> Result
```

C#: `UI.UIInterface.AcknowledgeEventId` returns `Result`.

SDK: [EOS_UI_AcknowledgeEventId](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-acknowledge-event-id)

Options: `AcknowledgeEventIdOptions` ([EOS_UI_AcknowledgeEventIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-acknowledge-event-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `ui_event_id` | int |  |
| `result` | [Result](./enums.md#result) |  |

### add_notify_display_settings_updated

```gdscript
EOS.UI.UIInterface.add_notify_display_settings_updated(options: AddNotifyDisplaySettingsUpdatedOptions = new()) -> int
```

C#: `UI.UIInterface.AddNotifyDisplaySettingsUpdated` returns `long`.

SDK: [EOS_UI_AddNotifyDisplaySettingsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-display-settings-updated)

Emits [`ui_interface_display_settings_updated`](#ui_interface_display_settings_updated) on each event until the returned id is passed to [`remove_notify_display_settings_updated()`](#remove_notify_display_settings_updated).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"ui_interface_display_settings_updated"`, to [`remove_notify_display_settings_updated()`](#remove_notify_display_settings_updated). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_memory_monitor

```gdscript
EOS.UI.UIInterface.add_notify_memory_monitor(options: AddNotifyMemoryMonitorOptions = new()) -> int
```

C#: `UI.UIInterface.AddNotifyMemoryMonitor` returns `long`.

SDK: [EOS_UI_AddNotifyMemoryMonitor](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-memory-monitor)

Emits [`ui_interface_memory_monitor`](#ui_interface_memory_monitor) on each event until the returned id is passed to [`remove_notify_memory_monitor()`](#remove_notify_memory_monitor).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"ui_interface_memory_monitor"`, to [`remove_notify_memory_monitor()`](#remove_notify_memory_monitor). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_on_screen_keyboard_requested

```gdscript
EOS.UI.UIInterface.add_notify_on_screen_keyboard_requested(options: AddNotifyOnScreenKeyboardRequestedOptions = new()) -> int
```

C#: `UI.UIInterface.AddNotifyOnScreenKeyboardRequested` returns `long`.

SDK: [EOS_UI_AddNotifyOnScreenKeyboardRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-on-screen-keyboard-requested)

Emits [`ui_interface_on_screen_keyboard_requested`](#ui_interface_on_screen_keyboard_requested) on each event until the returned id is passed to [`remove_notify_on_screen_keyboard_requested()`](#remove_notify_on_screen_keyboard_requested).

### configure_on_screen_keyboard

```gdscript
EOS.UI.UIInterface.configure_on_screen_keyboard(options: ConfigureOnScreenKeyboardOptions) -> Result
```

C#: `UI.UIInterface.ConfigureOnScreenKeyboard` returns `Result`.

SDK: [EOS_UI_ConfigureOnScreenKeyboard](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-configure-on-screen-keyboard)

Options: `ConfigureOnScreenKeyboardOptions` ([EOS_UI_ConfigureOnScreenKeyboardOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-configure-on-screen-keyboard-options))

| Field | Type | Notes |
| --- | --- | --- |
| `behavior` | [OnScreenKeyboardBehavior](#onscreenkeyboardbehavior) |  |
| `is_device_checks_enabled` | bool |  |

### get_friends_exclusive_input

```gdscript
EOS.UI.UIInterface.get_friends_exclusive_input(options: GetFriendsExclusiveInputOptions) -> bool
```

C#: `UI.UIInterface.GetFriendsExclusiveInput` returns `bool`.

SDK: [EOS_UI_GetFriendsExclusiveInput](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-get-friends-exclusive-input)

Options: `GetFriendsExclusiveInputOptions` ([EOS_UI_GetFriendsExclusiveInputOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-get-friends-exclusive-input-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_friends_visible

```gdscript
EOS.UI.UIInterface.get_friends_visible(options: GetFriendsVisibleOptions) -> bool
```

C#: `UI.UIInterface.GetFriendsVisible` returns `bool`.

SDK: [EOS_UI_GetFriendsVisible](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-get-friends-visible)

Options: `GetFriendsVisibleOptions` ([EOS_UI_GetFriendsVisibleOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-get-friends-visible-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_notification_location_preference

```gdscript
EOS.UI.UIInterface.get_notification_location_preference() -> NotificationLocation
```

C#: `UI.UIInterface.GetNotificationLocationPreference` returns `long`.

SDK: [EOS_UI_GetNotificationLocationPreference](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-get-notification-location-preference)

### get_toggle_friends_button

```gdscript
EOS.UI.UIInterface.get_toggle_friends_button(options: GetToggleFriendsButtonOptions = new()) -> InputStateButtonFlags
```

C#: `UI.UIInterface.GetToggleFriendsButton` returns `long`.

SDK: [EOS_UI_GetToggleFriendsButton](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-get-toggle-friends-button)

### get_toggle_friends_key

```gdscript
EOS.UI.UIInterface.get_toggle_friends_key(options: GetToggleFriendsKeyOptions = new()) -> KeyCombination
```

C#: `UI.UIInterface.GetToggleFriendsKey` returns `long`.

SDK: [EOS_UI_GetToggleFriendsKey](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-get-toggle-friends-key)

### hide_friends

```gdscript
EOS.UI.UIInterface.hide_friends(options: HideFriendsOptions) -> EOSGRequest
```

C#: `UI.UIInterface.HideFriends` returns `Request<HideFriendsResult>`.

SDK: [EOS_UI_HideFriends](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-hide-friends)

Options: `HideFriendsOptions` ([EOS_UI_HideFriendsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-hide-friends-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### is_social_overlay_paused

```gdscript
EOS.UI.UIInterface.is_social_overlay_paused(options: IsSocialOverlayPausedOptions = new()) -> bool
```

C#: `UI.UIInterface.IsSocialOverlayPaused` returns `bool`.

SDK: [EOS_UI_IsSocialOverlayPaused](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-is-social-overlay-paused)

### is_valid_button_combination

```gdscript
EOS.UI.UIInterface.is_valid_button_combination(button_combination: InputStateButtonFlags) -> bool
```

C#: `UI.UIInterface.IsValidButtonCombination` returns `bool`.

SDK: [EOS_UI_IsValidButtonCombination](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-is-valid-button-combination)

### is_valid_key_combination

```gdscript
EOS.UI.UIInterface.is_valid_key_combination(key_combination: KeyCombination) -> bool
```

C#: `UI.UIInterface.IsValidKeyCombination` returns `bool`.

SDK: [EOS_UI_IsValidKeyCombination](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-is-valid-key-combination)

### pause_social_overlay

```gdscript
EOS.UI.UIInterface.pause_social_overlay(options: PauseSocialOverlayOptions) -> Result
```

C#: `UI.UIInterface.PauseSocialOverlay` returns `Result`.

SDK: [EOS_UI_PauseSocialOverlay](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-pause-social-overlay)

Options: `PauseSocialOverlayOptions` ([EOS_UI_PauseSocialOverlayOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-pause-social-overlay-options))

| Field | Type | Notes |
| --- | --- | --- |
| `is_paused` | bool |  |

### pre_present

```gdscript
EOS.UI.UIInterface.pre_present(options: PrePresentOptions = new()) -> Result
```

C#: `UI.UIInterface.PrePresent` returns `Result`.

SDK: [EOS_UI_PrePresent](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-pre-present)

### remove_notify_display_settings_updated

```gdscript
EOS.UI.UIInterface.remove_notify_display_settings_updated(notification_id: int) -> void
```

C#: `UI.UIInterface.RemoveNotifyDisplaySettingsUpdated` returns `void`.

SDK: [EOS_UI_RemoveNotifyDisplaySettingsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-remove-notify-display-settings-updated)

### remove_notify_memory_monitor

```gdscript
EOS.UI.UIInterface.remove_notify_memory_monitor(notification_id: int) -> void
```

C#: `UI.UIInterface.RemoveNotifyMemoryMonitor` returns `void`.

SDK: [EOS_UI_RemoveNotifyMemoryMonitor](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-remove-notify-memory-monitor)

### remove_notify_on_screen_keyboard_requested

```gdscript
EOS.UI.UIInterface.remove_notify_on_screen_keyboard_requested(notification_id: int) -> void
```

C#: `UI.UIInterface.RemoveNotifyOnScreenKeyboardRequested` returns `void`.

SDK: [EOS_UI_RemoveNotifyOnScreenKeyboardRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-remove-notify-on-screen-keyboard-requested)

### report_input_state

```gdscript
EOS.UI.UIInterface.report_input_state(options: ReportInputStateOptions) -> Result
```

C#: `UI.UIInterface.ReportInputState` returns `Result`.

SDK: [EOS_UI_ReportInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-report-input-state)

Options: `ReportInputStateOptions` ([EOS_UI_ReportInputStateOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-report-input-state-options))

| Field | Type | Notes |
| --- | --- | --- |
| `button_down_flags` | [InputStateButtonFlags](#inputstatebuttonflags) |  |
| `accept_is_face_button_right` | bool |  |
| `mouse_button_down` | bool |  |
| `mouse_pos_x` | int |  |
| `mouse_pos_y` | int |  |
| `gamepad_index` | int |  |
| `left_stick_x` | float |  |
| `left_stick_y` | float |  |
| `right_stick_x` | float |  |
| `right_stick_y` | float |  |
| `left_trigger` | float |  |
| `right_trigger` | float |  |

### set_display_preference

```gdscript
EOS.UI.UIInterface.set_display_preference(options: SetDisplayPreferenceOptions) -> Result
```

C#: `UI.UIInterface.SetDisplayPreference` returns `Result`.

SDK: [EOS_UI_SetDisplayPreference](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-set-display-preference)

Options: `SetDisplayPreferenceOptions` ([EOS_UI_SetDisplayPreferenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-set-display-preference-options))

| Field | Type | Notes |
| --- | --- | --- |
| `notification_location` | [NotificationLocation](#notificationlocation) |  |

### set_toggle_friends_button

```gdscript
EOS.UI.UIInterface.set_toggle_friends_button(options: SetToggleFriendsButtonOptions) -> Result
```

C#: `UI.UIInterface.SetToggleFriendsButton` returns `Result`.

SDK: [EOS_UI_SetToggleFriendsButton](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-set-toggle-friends-button)

Options: `SetToggleFriendsButtonOptions` ([EOS_UI_SetToggleFriendsButtonOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-set-toggle-friends-button-options))

| Field | Type | Notes |
| --- | --- | --- |
| `button_combination` | [InputStateButtonFlags](#inputstatebuttonflags) |  |

### set_toggle_friends_key

```gdscript
EOS.UI.UIInterface.set_toggle_friends_key(options: SetToggleFriendsKeyOptions) -> Result
```

C#: `UI.UIInterface.SetToggleFriendsKey` returns `Result`.

SDK: [EOS_UI_SetToggleFriendsKey](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-set-toggle-friends-key)

Options: `SetToggleFriendsKeyOptions` ([EOS_UI_SetToggleFriendsKeyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-set-toggle-friends-key-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key_combination` | [KeyCombination](#keycombination) |  |

### show_block_player

```gdscript
EOS.UI.UIInterface.show_block_player(options: ShowBlockPlayerOptions) -> EOSGRequest
```

C#: `UI.UIInterface.ShowBlockPlayer` returns `Request<ShowBlockPlayerResult>`.

SDK: [EOS_UI_ShowBlockPlayer](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-show-block-player)

Options: `ShowBlockPlayerOptions` ([EOS_UI_ShowBlockPlayerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-show-block-player-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

### show_friends

```gdscript
EOS.UI.UIInterface.show_friends(options: ShowFriendsOptions) -> EOSGRequest
```

C#: `UI.UIInterface.ShowFriends` returns `Request<ShowFriendsResult>`.

SDK: [EOS_UI_ShowFriends](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-show-friends)

Options: `ShowFriendsOptions` ([EOS_UI_ShowFriendsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-show-friends-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### show_native_profile

```gdscript
EOS.UI.UIInterface.show_native_profile(options: ShowNativeProfileOptions) -> EOSGRequest
```

C#: `UI.UIInterface.ShowNativeProfile` returns `Request<ShowNativeProfileResult>`.

SDK: [EOS_UI_ShowNativeProfile](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-show-native-profile)

Options: `ShowNativeProfileOptions` ([EOS_UI_ShowNativeProfileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-show-native-profile-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

### show_report_player

```gdscript
EOS.UI.UIInterface.show_report_player(options: ShowReportPlayerOptions) -> EOSGRequest
```

C#: `UI.UIInterface.ShowReportPlayer` returns `Request<ShowReportPlayerResult>`.

SDK: [EOS_UI_ShowReportPlayer](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-show-report-player)

Options: `ShowReportPlayerOptions` ([EOS_UI_ShowReportPlayerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ui-show-report-player-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

## Notifications

### ui_interface_display_settings_updated

Signal on [`IEOS`](./ieos.md). C#: event `UI.UIInterface.DisplaySettingsUpdated`.

SDK: [EOS_UI_AddNotifyDisplaySettingsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-display-settings-updated)

Subscribed when the platform is created, so connect to it without calling `add_notify_display_settings_updated()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["ui_interface_display_settings_updated"]`.

| Key | Type |
| --- | --- |
| `is_visible` | bool |
| `is_exclusive_input` | bool |

### ui_interface_memory_monitor

Signal on [`IEOS`](./ieos.md). C#: event `UI.UIInterface.MemoryMonitor`.

SDK: [EOS_UI_AddNotifyMemoryMonitor](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-memory-monitor)

Subscribed when the platform is created, so connect to it without calling `add_notify_memory_monitor()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["ui_interface_memory_monitor"]`.

### ui_interface_on_screen_keyboard_requested

Signal on [`IEOS`](./ieos.md). C#: event `UI.UIInterface.OnScreenKeyboardRequested`.

SDK: [EOS_UI_AddNotifyOnScreenKeyboardRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-ui-add-notify-on-screen-keyboard-requested)

| Key | Type |
| --- | --- |
| `type` | int |
