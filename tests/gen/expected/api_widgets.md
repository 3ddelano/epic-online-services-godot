---
title: Widgets
---

# Widgets

GDScript: `EOS.Widgets`. C#: `EOSG.Widgets`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HWidgets](../heos/hwidgets.md). Classes: [EOS](./eos.md), [EOSGWidgetPeer](./eosgwidgetpeer.md), [EOSGRuntime](./eosgruntime.md). Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### WidgetShape

SDK: [EOS_EWidgetShape](https://dev.epicgames.com/docs/api-ref/enums/eos-e-widget-shape)

| Name | Value |
| --- | --- |
| `Square` | 0 |
| `Round` | 1 |
| `Star` | 16 |

## Functions

### add_notify_sound_before_play

```gdscript
EOS.Widgets.WidgetsInterface.add_notify_sound_before_play(options: AddNotifySoundBeforePlayOptions = new()) -> int
```

C#: `Widgets.WidgetsInterface.AddNotifySoundBeforePlay` returns `long`.

SDK: [EOS_Widgets_AddNotifySoundBeforePlay](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-sound-before-play)

Emits [`widgets_interface_sound_before_play`](#widgets_interface_sound_before_play) on each event until the returned id is passed to [`remove_notify_sound_before_play()`](#remove_notify_sound_before_play).

### add_notify_widget_changed

```gdscript
EOS.Widgets.WidgetsInterface.add_notify_widget_changed(options: AddNotifyWidgetChangedOptions = new()) -> int
```

C#: `Widgets.WidgetsInterface.AddNotifyWidgetChanged` returns `long`.

SDK: [EOS_Widgets_AddNotifyWidgetChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-widget-changed)

Fires only for widgets that change shape.

Emits [`widgets_interface_widget_changed`](#widgets_interface_widget_changed) on each event until the returned id is passed to [`remove_notify_widget_changed()`](#remove_notify_widget_changed).

### add_notify_widget_deleted

```gdscript
EOS.Widgets.WidgetsInterface.add_notify_widget_deleted(options: AddNotifyWidgetDeletedOptions = new()) -> int
```

C#: `Widgets.WidgetsInterface.AddNotifyWidgetDeleted` returns `long`.

SDK: [EOS_Widgets_AddNotifyWidgetDeleted](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-widget-deleted)

Emits [`widgets_interface_widget_deleted`](#widgets_interface_widget_deleted) on each event until the returned id is passed to [`remove_notify_widget_deleted()`](#remove_notify_widget_deleted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"widgets_interface_widget_deleted"`, to [`remove_notify_widget_deleted()`](#remove_notify_widget_deleted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_all_widgets

```gdscript
EOS.Widgets.WidgetsInterface.copy_all_widgets(options: CopyAllWidgetsOptions) -> Array[Dictionary]
```

C#: `Widgets.WidgetsInterface.CopyAllWidgets` returns `Widget[]`.

SDK: [EOS_Widgets_CopyWidgetByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-copy-widget-by-index)

Calls `get_widget_count`, then `copy_widget_by_index` for each index, and returns every item, each a [Dictionary (EOS_Widgets_Widget)](#eos_widgets_widget). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllWidgetsOptions` ([EOS_Widgets_CopyWidgetByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-copy-widget-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_port_by_index

```gdscript
EOS.Widgets.WidgetsInterface.copy_port_by_index(options: CopyPortByIndexOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.CopyPortByIndex` returns `CopyPortByIndexResult`.

SDK: [EOS_Widgets_CopyPortByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-copy-port-by-index)

Options: `CopyPortByIndexOptions` ([EOS_Widgets_CopyPortByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-copy-port-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `port_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `port` | [Dictionary (EOS_Widgets_Port)](#eos_widgets_port) |

### copy_widget_by_index

```gdscript
EOS.Widgets.WidgetsInterface.copy_widget_by_index(options: CopyWidgetByIndexOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.CopyWidgetByIndex` returns `CopyWidgetByIndexResult`.

SDK: [EOS_Widgets_CopyWidgetByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-copy-widget-by-index)

Options: `CopyWidgetByIndexOptions` ([EOS_Widgets_CopyWidgetByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-copy-widget-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `widget_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `widget_info` | [Dictionary (EOS_Widgets_Widget)](#eos_widgets_widget) |

### copy_widget_details_handle

```gdscript
EOS.Widgets.WidgetsInterface.copy_widget_details_handle(options: CopyWidgetDetailsHandleOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.CopyWidgetDetailsHandle` returns `CopyWidgetDetailsHandleResult`.

SDK: [EOS_Widgets_CopyWidgetDetailsHandle](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-copy-widget-details-handle)

Options: `CopyWidgetDetailsHandleOptions` ([EOS_Widgets_CopyWidgetDetailsHandleOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-copy-widget-details-handle-options))

| Field | Type | Notes |
| --- | --- | --- |
| `widget_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `widget_details` | [EOSGWidgetDetails](#eosgwidgetdetails) |

### create_widget

```gdscript
EOS.Widgets.WidgetsInterface.create_widget(options: CreateWidgetOptions) -> EOSGRequest
```

C#: `Widgets.WidgetsInterface.CreateWidget` returns `Request<CreateWidgetResult>`.

SDK: [EOS_Widgets_CreateWidget](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-create-widget)

Options: `CreateWidgetOptions` ([EOS_Widgets_CreateWidgetOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-create-widget-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `name` | String | optional |
| `shape` | [WidgetShape](#widgetshape) |  |
| `attribute` | [Dictionary (EOS_Widgets_AttributeData)](#eos_widgets_attributedata) |  |
| `payload` | PackedByteArray |  |
| `shared_with` | PackedStringArray |  |

Returns EOSGRequest, which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `widget_id` | String |
| `revision_count` | int |

### get_all_tags

```gdscript
EOS.Widgets.WidgetsInterface.get_all_tags(options: GetAllTagsOptions) -> PackedStringArray
```

C#: `Widgets.WidgetsInterface.GetAllTags` returns `string[]`.

SDK: [EOS_Widgets_GetTagByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-tag-by-index)

Calls `get_tags_count`, then `get_tag_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `GetAllTagsOptions` ([EOS_Widgets_GetTagByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-tag-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_ports_count

```gdscript
EOS.Widgets.WidgetsInterface.get_ports_count(options: GetPortsCountOptions = new()) -> int
```

C#: `Widgets.WidgetsInterface.GetPortsCount` returns `long`.

SDK: [EOS_Widgets_GetPortsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-ports-count)

### get_room_name

```gdscript
EOS.Widgets.WidgetsInterface.get_room_name(options: GetRoomNameOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetRoomName` returns `GetRoomNameResult`.

SDK: [EOS_Widgets_GetRoomName](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-room-name)

Options: `GetRoomNameOptions` ([EOS_Widgets_GetRoomNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-room-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `room_name` | String |

### get_secret

```gdscript
EOS.Widgets.WidgetsInterface.get_secret(options: GetSecretOptions = new()) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetSecret` returns `GetSecretResult`.

SDK: [EOS_Widgets_GetSecret](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-secret)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `secret` | String |

### get_setting

```gdscript
EOS.Widgets.WidgetsInterface.get_setting(options: GetSettingOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetSetting` returns `GetSettingResult`.

SDK: [EOS_Widgets_GetSetting](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-setting)

Options: `GetSettingOptions` ([EOS_Widgets_GetSettingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-setting-options))

| Field | Type | Notes |
| --- | --- | --- |
| `shape` | [WidgetShape](#widgetshape) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `is_default_value` | bool |
| `value_type` | int |
| `value` | Variant |

### get_tag_by_index

```gdscript
EOS.Widgets.WidgetsInterface.get_tag_by_index(options: GetTagByIndexOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetTagByIndex` returns `GetTagByIndexResult`.

SDK: [EOS_Widgets_GetTagByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-tag-by-index)

Options: `GetTagByIndexOptions` ([EOS_Widgets_GetTagByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-tag-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `tag_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `tag` | String |

### get_tags_count

```gdscript
EOS.Widgets.WidgetsInterface.get_tags_count(options: GetTagsCountOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetTagsCount` returns `GetTagsCountResult`.

SDK: [EOS_Widgets_GetTagsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-tags-count)

Options: `GetTagsCountOptions` ([EOS_Widgets_GetTagsCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-tags-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `tags_count` | int |

### get_widget_count

```gdscript
EOS.Widgets.WidgetsInterface.get_widget_count(options: GetWidgetCountOptions) -> int
```

C#: `Widgets.WidgetsInterface.GetWidgetCount` returns `long`.

SDK: [EOS_Widgets_GetWidgetCount](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-widget-count)

Options: `GetWidgetCountOptions` ([EOS_Widgets_GetWidgetCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-widget-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_widget_name

```gdscript
EOS.Widgets.WidgetsInterface.get_widget_name(options: GetWidgetNameOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetWidgetName` returns `GetWidgetNameResult`.

SDK: [EOS_Widgets_GetWidgetName](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-widget-name)

Options: `GetWidgetNameOptions` ([EOS_Widgets_GetWidgetNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-widget-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `widget_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `widget_name` | String |

### get_widget_status

```gdscript
EOS.Widgets.WidgetsInterface.get_widget_status(options: GetWidgetStatusOptions) -> Dictionary
```

C#: `Widgets.WidgetsInterface.GetWidgetStatus` returns `GetWidgetStatusResult`.

SDK: [EOS_Widgets_GetWidgetStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-get-widget-status)

Options: `GetWidgetStatusOptions` ([EOS_Widgets_GetWidgetStatusOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-get-widget-status-options))

| Field | Type | Notes |
| --- | --- | --- |
| `widget_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `shape` | [WidgetShape](#widgetshape) |
| `reason` | String |

### play_sound

```gdscript
EOS.Widgets.WidgetsInterface.play_sound(options: PlaySoundOptions) -> Result
```

C#: `Widgets.WidgetsInterface.PlaySound` returns `Result`.

SDK: [EOS_Widgets_PlaySound](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-play-sound)

Options: `PlaySoundOptions` ([EOS_Widgets_PlaySoundOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-play-sound-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `buffer` | [SoundBuffer](#soundbuffer) |  |
| `device` | [Dictionary (EOS_Widgets_SoundDevice)](#eos_widgets_sounddevice) |  |

### query_ports

```gdscript
EOS.Widgets.WidgetsInterface.query_ports(options: QueryPortsOptions = new()) -> EOSGRequest
```

C#: `Widgets.WidgetsInterface.QueryPorts` returns `Request<QueryPortsResult>`.

SDK: [EOS_Widgets_QueryPorts](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-query-ports)

Returns EOSGRequest, which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `ports` | [Array of Dictionary (EOS_Widgets_Port)](#eos_widgets_port) |

### read_widget

```gdscript
EOS.Widgets.WidgetsInterface.read_widget(options: ReadWidgetOptions) -> EOSGWidgetTransfer
```

C#: `Widgets.WidgetsInterface.ReadWidget` returns `FileTransferRequest<ReadWidgetResult>`.

SDK: [EOS_Widgets_ReadWidget](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-read-widget)

Options: `ReadWidgetOptions` ([EOS_Widgets_ReadWidgetOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-read-widget-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |
| `read_chunk_length_bytes` | int | defaults to 4096 |

Emits `read_widget_data` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `filename` | String |
| `is_last_chunk` | bool |
| `data_chunk_length_bytes` | int |
| `data_chunk` | PackedByteArray |

Emits `transfer_progress` on the request:

| Key | Type |
| --- | --- |
| `bytes_transferred` | int |
| `total_file_size_bytes` | int |

Returns EOSGWidgetTransfer, which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `filename` | String |

### remove_notify_sound_before_play

```gdscript
EOS.Widgets.WidgetsInterface.remove_notify_sound_before_play(notification_id: int) -> void
```

C#: `Widgets.WidgetsInterface.RemoveNotifySoundBeforePlay` returns `void`.

SDK: [EOS_Widgets_RemoveNotifySoundBeforePlay](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-remove-notify-sound-before-play)

### remove_notify_widget_changed

```gdscript
EOS.Widgets.WidgetsInterface.remove_notify_widget_changed(notification_id: int) -> void
```

C#: `Widgets.WidgetsInterface.RemoveNotifyWidgetChanged` returns `void`.

SDK: [EOS_Widgets_RemoveNotifyWidgetChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-remove-notify-widget-changed)

### remove_notify_widget_deleted

```gdscript
EOS.Widgets.WidgetsInterface.remove_notify_widget_deleted(notification_id: int) -> void
```

C#: `Widgets.WidgetsInterface.RemoveNotifyWidgetDeleted` returns `void`.

SDK: [EOS_Widgets_RemoveNotifyWidgetDeleted](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-remove-notify-widget-deleted)

### write_widget

```gdscript
EOS.Widgets.WidgetsInterface.write_widget(options: WriteWidgetOptions) -> EOSGWidgetTransfer
```

C#: `Widgets.WidgetsInterface.WriteWidget` returns `FileTransferRequest<WriteWidgetResult>`.

SDK: [EOS_Widgets_WriteWidget](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-write-widget)

Options: `WriteWidgetOptions` ([EOS_Widgets_WriteWidgetOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-write-widget-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |
| `chunk_length_bytes` | int |  |
| `data` | PackedByteArray |  |

Emits `write_widget_data` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `data_buffer_length_bytes` | int |

Emits `transfer_progress` on the request:

| Key | Type |
| --- | --- |
| `bytes_transferred` | int |
| `total_file_size_bytes` | int |

Returns EOSGWidgetTransfer, which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `filename` | String |

## Notifications

### widgets_interface_sound_before_play

Signal on `IEOS`. C#: event `Widgets.WidgetsInterface.SoundBeforePlay`.

SDK: [EOS_Widgets_AddNotifySoundBeforePlay](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-sound-before-play)

| Key | Type |
| --- | --- |
| `buffer` | Dictionary with `frames_count` (int), `sample_rate` (int), `channels` (int), `frames` (PackedInt32Array) |

### widgets_interface_widget_changed

Signal on `IEOS`. C#: event `Widgets.WidgetsInterface.WidgetChanged`.

SDK: [EOS_Widgets_AddNotifyWidgetChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-widget-changed)

Fires only for widgets that change shape.

| Key | Type |
| --- | --- |
| `widget_id` | String |
| `shape` | int |

### widgets_interface_widget_deleted

Signal on `IEOS`. C#: event `Widgets.WidgetsInterface.WidgetDeleted`.

SDK: [EOS_Widgets_AddNotifyWidgetDeleted](https://dev.epicgames.com/docs/api-ref/functions/eos-widgets-add-notify-widget-deleted)

Subscribed when the platform is created, so connect to it without calling `add_notify_widget_deleted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["widgets_interface_widget_deleted"]`.

| Key | Type |
| --- | --- |
| `widget_id` | String |

## EOSGWidgetDetails

C#: `WidgetDetails`. Released with [EOS_WidgetDetails_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-release).

### EOSGWidgetDetails.add_parts

```gdscript
add_parts(options: EOS.Widgets.WidgetDetailsAddPartsOptions) -> Result
```

C#: `WidgetDetails.AddParts` returns `Result`.

SDK: [EOS_WidgetDetails_AddParts](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-add-parts)

Options: `WidgetDetailsAddPartsOptions` ([EOS_WidgetDetails_AddPartsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widget-details-add-parts-options))

| Field | Type | Notes |
| --- | --- | --- |
| `parts` | Dictionary (String keys and values) |  |

### EOSGWidgetDetails.get_all_part_owners

```gdscript
get_all_part_owners(options: EOS.Widgets.WidgetDetailsGetAllPartOwnersOptions = null) -> PackedStringArray
```

C#: `WidgetDetails.GetAllPartOwners` returns `string[]`.

SDK: [EOS_WidgetDetails_GetPartOwnerByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-get-part-owner-by-index)

Calls `EOSGWidgetDetails.get_part_count`, then `EOSGWidgetDetails.get_part_owner_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

### EOSGWidgetDetails.get_part_count

```gdscript
get_part_count(options: EOS.Widgets.WidgetDetailsGetPartCountOptions = null) -> int
```

C#: `WidgetDetails.GetPartCount` returns `long`.

SDK: [EOS_WidgetDetails_GetPartCount](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-get-part-count)

### EOSGWidgetDetails.get_part_owner_by_index

```gdscript
get_part_owner_by_index(options: EOS.Widgets.WidgetDetailsGetPartOwnerByIndexOptions) -> String
```

C#: `WidgetDetails.GetPartOwnerByIndex` returns `string`.

SDK: [EOS_WidgetDetails_GetPartOwnerByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-get-part-owner-by-index)

Options: `WidgetDetailsGetPartOwnerByIndexOptions` ([EOS_WidgetDetails_GetPartOwnerByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widget-details-get-part-owner-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `part_index` | int |  |

### EOSGWidgetDetails.set_attribute

```gdscript
set_attribute(options: EOS.Widgets.WidgetDetailsSetAttributeOptions) -> Result
```

C#: `WidgetDetails.SetAttribute` returns `Result`.

SDK: [EOS_WidgetDetails_SetAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-set-attribute)

Options: `WidgetDetailsSetAttributeOptions` ([EOS_WidgetDetails_SetAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widget-details-set-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `shape` | [WidgetShape](#widgetshape) |  |

### EOSGWidgetDetails.set_label

```gdscript
set_label(options: EOS.Widgets.WidgetDetailsSetLabelOptions) -> Result
```

C#: `WidgetDetails.SetLabel` returns `Result`.

SDK: [EOS_WidgetDetails_SetLabel](https://dev.epicgames.com/docs/api-ref/functions/eos-widget-details-set-label)

Options: `WidgetDetailsSetLabelOptions` ([EOS_WidgetDetails_SetLabelOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-widget-details-set-label-options))

| Field | Type | Notes |
| --- | --- | --- |
| `label` | String |  |
| `pinned` | bool |  |

## Classes

Classes that Options fields take.

### SoundBuffer

GDScript: `EOS.Widgets.SoundBuffer`. SDK: [EOS_Widgets_SoundBuffer](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-sound-buffer)

| Field | Type | Notes |
| --- | --- | --- |
| `frames` | PackedInt32Array |  |
| `sample_rate` | int |  |
| `channels` | int |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Widgets_AttributeData

SDK: [EOS_Widgets_AttributeData](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-attribute-data)

| Key | Type |
| --- | --- |
| `key` | String |
| `value` | Variant |

### EOS_Widgets_Port

SDK: [EOS_Widgets_Port](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-port)

| Key | Type |
| --- | --- |
| `port_name` | String |

### EOS_Widgets_Settings

SDK: [EOS_Widgets_Settings](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-settings)

| Key | Type |
| --- | --- |
| `shape` | [WidgetShape](#widgetshape) |
| `visible` | bool |
| `allowed_platform_ids` | Array of int |

### EOS_Widgets_SoundDevice

SDK: [EOS_Widgets_SoundDevice](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-sound-device)

| Key | Type |
| --- | --- |
| `name` | String |

### EOS_Widgets_Widget

SDK: [EOS_Widgets_Widget](https://dev.epicgames.com/docs/api-ref/structs/eos-widgets-widget)

| Key | Type |
| --- | --- |
| `widget_id` | String |
| `owner_id` | String |
| `size` | int |
| `settings` | [Dictionary (EOS_Widgets_Settings)](#eos_widgets_settings) |
| `value` | Variant |
| `tags` | Array of String |
