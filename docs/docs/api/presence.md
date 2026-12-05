---
title: Presence
---

# Presence

GDScript: `EOS.Presence`. C#: `EOSG.Presence`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HFriends](../heos/hfriends.md), [HPresence](../heos/hpresence.md). Guide: [Friends](../topics/friends.md), [Presence](../topics/presence.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### PresenceModificationTemplateType

SDK: [EOS_EPresenceModificationTemplateType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-presence-modification-template-type)

| Name | Value |
| --- | --- |
| `Int` | 1 |
| `String` | 2 |

### Status

SDK: [EOS_Presence_EStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-presence-e-status)

| Name | Value |
| --- | --- |
| `Offline` | 0 |
| `Online` | 1 |
| `Away` | 2 |
| `ExtendedAway` | 3 |
| `DoNotDisturb` | 4 |

## Functions

### add_notify_join_game_accepted

```gdscript
EOS.Presence.PresenceInterface.add_notify_join_game_accepted(options: AddNotifyJoinGameAcceptedOptions = new()) -> int
```

C#: `Presence.PresenceInterface.AddNotifyJoinGameAccepted` returns `long`.

SDK: [EOS_Presence_AddNotifyJoinGameAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-add-notify-join-game-accepted)

Emits [`presence_interface_join_game_accepted`](#presence_interface_join_game_accepted) on each event until the returned id is passed to [`remove_notify_join_game_accepted()`](#remove_notify_join_game_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"presence_interface_join_game_accepted"`, to [`remove_notify_join_game_accepted()`](#remove_notify_join_game_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_on_presence_changed

```gdscript
EOS.Presence.PresenceInterface.add_notify_on_presence_changed(options: AddNotifyOnPresenceChangedOptions = new()) -> int
```

C#: `Presence.PresenceInterface.AddNotifyOnPresenceChanged` returns `long`.

SDK: [EOS_Presence_AddNotifyOnPresenceChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-add-notify-on-presence-changed)

Emits [`presence_interface_on_presence_changed`](#presence_interface_on_presence_changed) on each event until the returned id is passed to [`remove_notify_on_presence_changed()`](#remove_notify_on_presence_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"presence_interface_on_presence_changed"`, to [`remove_notify_on_presence_changed()`](#remove_notify_on_presence_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_presence

```gdscript
EOS.Presence.PresenceInterface.copy_presence(options: CopyPresenceOptions) -> Dictionary
```

C#: `Presence.PresenceInterface.CopyPresence` returns `CopyPresenceResult`.

SDK: [EOS_Presence_CopyPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-copy-presence)

Options: `CopyPresenceOptions` ([EOS_Presence_CopyPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-copy-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `presence` | [Dictionary (EOS_Presence_Info)](#eos_presence_info) |

### create_presence_modification

```gdscript
EOS.Presence.PresenceInterface.create_presence_modification(options: CreatePresenceModificationOptions) -> Dictionary
```

C#: `Presence.PresenceInterface.CreatePresenceModification` returns `CreatePresenceModificationResult`.

SDK: [EOS_Presence_CreatePresenceModification](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-create-presence-modification)

Options: `CreatePresenceModificationOptions` ([EOS_Presence_CreatePresenceModificationOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-create-presence-modification-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `presence_modification` | [EOSGPresenceModification](#eosgpresencemodification) |

### get_join_info

```gdscript
EOS.Presence.PresenceInterface.get_join_info(options: GetJoinInfoOptions) -> Dictionary
```

C#: `Presence.PresenceInterface.GetJoinInfo` returns `GetJoinInfoResult`.

SDK: [EOS_Presence_GetJoinInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-get-join-info)

Options: `GetJoinInfoOptions` ([EOS_Presence_GetJoinInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-get-join-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `join_info` | String |

### has_explicit_presence

```gdscript
EOS.Presence.PresenceInterface.has_explicit_presence(options: HasExplicitPresenceOptions) -> bool
```

C#: `Presence.PresenceInterface.HasExplicitPresence` returns `bool`.

SDK: [EOS_Presence_HasExplicitPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-has-explicit-presence)

Options: `HasExplicitPresenceOptions` ([EOS_Presence_HasExplicitPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-has-explicit-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### has_presence

```gdscript
EOS.Presence.PresenceInterface.has_presence(options: HasPresenceOptions) -> bool
```

C#: `Presence.PresenceInterface.HasPresence` returns `bool`.

SDK: [EOS_Presence_HasPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-has-presence)

Options: `HasPresenceOptions` ([EOS_Presence_HasPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-has-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

### query_presence

```gdscript
EOS.Presence.PresenceInterface.query_presence(options: QueryPresenceOptions) -> EOSGRequest
```

C#: `Presence.PresenceInterface.QueryPresence` returns `Request<QueryPresenceResult>`.

SDK: [EOS_Presence_QueryPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-query-presence)

Options: `QueryPresenceOptions` ([EOS_Presence_QueryPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-query-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

### remove_notify_join_game_accepted

```gdscript
EOS.Presence.PresenceInterface.remove_notify_join_game_accepted(notification_id: int) -> void
```

C#: `Presence.PresenceInterface.RemoveNotifyJoinGameAccepted` returns `void`.

SDK: [EOS_Presence_RemoveNotifyJoinGameAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-remove-notify-join-game-accepted)

### remove_notify_on_presence_changed

```gdscript
EOS.Presence.PresenceInterface.remove_notify_on_presence_changed(notification_id: int) -> void
```

C#: `Presence.PresenceInterface.RemoveNotifyOnPresenceChanged` returns `void`.

SDK: [EOS_Presence_RemoveNotifyOnPresenceChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-remove-notify-on-presence-changed)

### set_presence

```gdscript
EOS.Presence.PresenceInterface.set_presence(options: SetPresenceOptions) -> EOSGRequest
```

C#: `Presence.PresenceInterface.SetPresence` returns `Request<SetPresenceResult>`.

SDK: [EOS_Presence_SetPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-set-presence)

Options: `SetPresenceOptions` ([EOS_Presence_SetPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-set-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `presence_modification` | [EOSGPresenceModification](#eosgpresencemodification) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `rich_presence_result_code` | [Result](./enums.md#result) |

## Notifications

### presence_interface_join_game_accepted

Signal on [`IEOS`](./ieos.md). C#: event `Presence.PresenceInterface.JoinGameAccepted`.

SDK: [EOS_Presence_AddNotifyJoinGameAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-add-notify-join-game-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_join_game_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["presence_interface_join_game_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `join_info` | String |
| `target_user_id` | String |
| `ui_event_id` | int |

### presence_interface_on_presence_changed

Signal on [`IEOS`](./ieos.md). C#: event `Presence.PresenceInterface.OnPresenceChanged`.

SDK: [EOS_Presence_AddNotifyOnPresenceChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-add-notify-on-presence-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_on_presence_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["presence_interface_on_presence_changed"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `presence_user_id` | String |

## EOSGPresenceModification

C#: `PresenceModification`. Released with [EOS_PresenceModification_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-release).

### EOSGPresenceModification.delete_data

```gdscript
delete_data(options: EOS.Presence.PresenceModificationDeleteDataOptions) -> Result
```

C#: `PresenceModification.DeleteData` returns `Result`.

SDK: [EOS_PresenceModification_DeleteData](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-delete-data)

Options: `PresenceModificationDeleteDataOptions` ([EOS_PresenceModification_DeleteDataOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-delete-data-options))

| Field | Type | Notes |
| --- | --- | --- |
| `records` | PackedStringArray |  |

### EOSGPresenceModification.set_data

```gdscript
set_data(options: EOS.Presence.PresenceModificationSetDataOptions) -> Result
```

C#: `PresenceModification.SetData` returns `Result`.

SDK: [EOS_PresenceModification_SetData](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-data)

Options: `PresenceModificationSetDataOptions` ([EOS_PresenceModification_SetDataOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-data-options))

| Field | Type | Notes |
| --- | --- | --- |
| `records` | Dictionary (String keys and values) |  |

### EOSGPresenceModification.set_join_info

```gdscript
set_join_info(options: EOS.Presence.PresenceModificationSetJoinInfoOptions) -> Result
```

C#: `PresenceModification.SetJoinInfo` returns `Result`.

SDK: [EOS_PresenceModification_SetJoinInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-join-info)

Options: `PresenceModificationSetJoinInfoOptions` ([EOS_PresenceModification_SetJoinInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-join-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `join_info` | String |  |

### EOSGPresenceModification.set_raw_rich_text

```gdscript
set_raw_rich_text(options: EOS.Presence.PresenceModificationSetRawRichTextOptions) -> Result
```

C#: `PresenceModification.SetRawRichText` returns `Result`.

SDK: [EOS_PresenceModification_SetRawRichText](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-raw-rich-text)

Options: `PresenceModificationSetRawRichTextOptions` ([EOS_PresenceModification_SetRawRichTextOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-raw-rich-text-options))

| Field | Type | Notes |
| --- | --- | --- |
| `rich_text` | String |  |

### EOSGPresenceModification.set_status

```gdscript
set_status(options: EOS.Presence.PresenceModificationSetStatusOptions) -> Result
```

C#: `PresenceModification.SetStatus` returns `Result`.

SDK: [EOS_PresenceModification_SetStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-status)

Options: `PresenceModificationSetStatusOptions` ([EOS_PresenceModification_SetStatusOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-status-options))

| Field | Type | Notes |
| --- | --- | --- |
| `status` | [Status](#status) |  |

### EOSGPresenceModification.set_template_data

```gdscript
set_template_data(options: EOS.Presence.PresenceModificationSetTemplateDataOptions) -> Result
```

C#: `PresenceModification.SetTemplateData` returns `Result`.

SDK: [EOS_PresenceModification_SetTemplateData](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-template-data)

Options: `PresenceModificationSetTemplateDataOptions` ([EOS_PresenceModification_SetTemplateDataOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-template-data-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [PresenceModificationTemplateType](#presencemodificationtemplatetype) |  |

### EOSGPresenceModification.set_template_id

```gdscript
set_template_id(options: EOS.Presence.PresenceModificationSetTemplateIdOptions) -> Result
```

C#: `PresenceModification.SetTemplateId` returns `Result`.

SDK: [EOS_PresenceModification_SetTemplateId](https://dev.epicgames.com/docs/api-ref/functions/eos-presence-modification-set-template-id)

Options: `PresenceModificationSetTemplateIdOptions` ([EOS_PresenceModification_SetTemplateIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-modification-set-template-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `template_id` | String |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Presence_Info

SDK: [EOS_Presence_Info](https://dev.epicgames.com/docs/api-ref/structs/eos-presence-info)

| Key | Type |
| --- | --- |
| `status` | [Status](#status) |
| `user_id` | String |
| `product_id` | String |
| `product_version` | String |
| `platform` | String |
| `rich_text` | String |
| `product_name` | String |
| `integrated_platform` | String |
| `records` | Array of Dictionary with `key` (String), `value` (String) |
