---
title: Guards
---

# Guards

GDScript: `EOS.Guards`. C#: `EOSG.Guards`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### GuardIdType

SDK: [EOS_EGuardIdType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-guard-id-type)

| Name | Value |
| --- | --- |
| `Epic` | 0 |
| `External` | 1 |

## Functions

### add_notify_message_to_client

```gdscript
EOS.Guards.GuardsInterface.add_notify_message_to_client(options: AddNotifyMessageToClientOptions = new()) -> int
```

C#: `Guards.GuardsInterface.AddNotifyMessageToClient` returns `long`.

SDK: [EOS_Guards_AddNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-add-notify-message-to-client)

Emits [`anticheat_server_interface_message_to_client`](#anticheat_server_interface_message_to_client) on each event until the returned id is passed to [`remove_notify_message_to_client()`](#remove_notify_message_to_client).

### apply_pass

```gdscript
EOS.Guards.GuardsInterface.apply_pass(options: ApplyPassOptions) -> Result
```

C#: `Guards.GuardsInterface.ApplyPass` returns `Result`.

SDK: [EOS_Guards_ApplyPass](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-apply-pass)

Options: `ApplyPassOptions` ([EOS_Guards_ApplyPassOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-apply-pass-options))

| Field | Type | Notes |
| --- | --- | --- |
| `guard_pass` | [EOSGGuardPass](#eosgguardpass) |  |

### copy_all_pass

```gdscript
EOS.Guards.GuardsInterface.copy_all_pass(options: CopyAllPassOptions) -> Array[EOSGGuardPass]
```

C#: `Guards.GuardsInterface.CopyAllPass` returns `GuardPass[]`.

SDK: [EOS_Guards_CopyPassByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-copy-pass-by-index)

Calls `get_pass_count`, then `copy_pass_by_index` for each index, and returns every item, each a [EOSGGuardPass](#eosgguardpass). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllPassOptions` ([EOS_Guards_CopyPassByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-copy-pass-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_pass_by_index

```gdscript
EOS.Guards.GuardsInterface.copy_pass_by_index(options: CopyPassByIndexOptions) -> Dictionary
```

C#: `Guards.GuardsInterface.CopyPassByIndex` returns `CopyPassByIndexResult`.

SDK: [EOS_Guards_CopyPassByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-copy-pass-by-index)

Options: `CopyPassByIndexOptions` ([EOS_Guards_CopyPassByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-copy-pass-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `pass_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `guard_pass` | [EOSGGuardPass](#eosgguardpass) |

### copy_record

```gdscript
EOS.Guards.GuardsInterface.copy_record(options: CopyRecordOptions) -> Dictionary
```

C#: `Guards.GuardsInterface.CopyRecord` returns `CopyRecordResult`.

SDK: [EOS_Guards_CopyRecord](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-copy-record)

Options: `CopyRecordOptions` ([EOS_Guards_CopyRecordOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-copy-record-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `record` | [Dictionary (EOS_Guards_Record)](#eos_guards_record) |

### get_pass_count

```gdscript
EOS.Guards.GuardsInterface.get_pass_count(options: GetPassCountOptions) -> int
```

C#: `Guards.GuardsInterface.GetPassCount` returns `long`.

SDK: [EOS_Guards_GetPassCount](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-get-pass-count)

Options: `GetPassCountOptions` ([EOS_Guards_GetPassCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-get-pass-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_selected_account_id

```gdscript
EOS.Guards.GuardsInterface.get_selected_account_id(local_user_id: String = EOS.get_local_epic_account_id()) -> Dictionary
```

C#: `Guards.GuardsInterface.GetSelectedAccountId` returns `GetSelectedAccountIdResult`.

SDK: [EOS_Guards_GetSelectedAccountId](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-get-selected-account-id)

### is_watching

```gdscript
EOS.Guards.GuardsInterface.is_watching(options: IsWatchingOptions) -> bool
```

C#: `Guards.GuardsInterface.IsWatching` returns `bool`.

SDK: [EOS_Guards_IsWatching](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-is-watching)

Options: `IsWatchingOptions` ([EOS_Guards_IsWatchingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-is-watching-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |

### load_catalog

```gdscript
EOS.Guards.GuardsInterface.load_catalog(options: LoadCatalogOptions) -> Result
```

C#: `Guards.GuardsInterface.LoadCatalog` returns `Result`.

SDK: [EOS_Guards_LoadCatalog](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-load-catalog)

Options: `LoadCatalogOptions` ([EOS_Guards_LoadCatalogOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-load-catalog-options))

| Field | Type | Notes |
| --- | --- | --- |
| `path_to_bin_file` | String |  |

### protect_message

```gdscript
EOS.Guards.GuardsInterface.protect_message(options: ProtectMessageOptions) -> Dictionary
```

C#: `Guards.GuardsInterface.ProtectMessage` returns `ProtectMessageResult`.

SDK: [EOS_Guards_ProtectMessage](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-protect-message)

Options: `ProtectMessageOptions` ([EOS_Guards_ProtectMessageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-protect-message-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `data` | PackedByteArray |  |
| `out_buffer_size_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `out_buffer` | PackedByteArray |
| `out_bytes_written` | int |

### query_rules

```gdscript
EOS.Guards.GuardsInterface.query_rules(options: QueryRulesOptions) -> EOSGRequest
```

C#: `Guards.GuardsInterface.QueryRules` returns `Request<QueryRulesResult>`.

SDK: [EOS_Guards_QueryRules](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-query-rules)

Options: `QueryRulesOptions` ([EOS_Guards_QueryRulesOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-query-rules-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `settings` | [Dictionary (EOS_Guards_ScanSettings)](#eos_guards_scansettings) |  |

Returns EOSGRequest, which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `settings` | Dictionary, the `settings` passed in the Options |
| `version` | int |
| `continuance_token` | EOSGContinuanceToken |
| `complete` | bool |
| `account_id` | String |
| `weight` | float |
| `total` | int |
| `stamp` | int |
| `previous_result` | [Result](./enums.md#result) |
| `members` | Array of String |
| `entries` | Array of Dictionary with `name` (String), `count` (int) |

### register_client

```gdscript
EOS.Guards.GuardsInterface.register_client(options: RegisterClientOptions) -> Result
```

C#: `Guards.GuardsInterface.RegisterClient` returns `Result`.

SDK: [EOS_Guards_RegisterClient](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-register-client)

Options: `RegisterClientOptions` ([EOS_Guards_RegisterClientOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-register-client-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `user_id` | String |  |
| `account_id` | String |  |
| `ip_address` | String | optional |
| `weight` | float |  |
| `score` | int |  |
| `stamp` | int |  |
| `port` | int |  |
| `level` | int |  |
| `last_result` | [Result](./enums.md#result) |  |
| `position` | Vector3 |  |
| `rotation` | Quaternion |  |

### remove_notify_message_to_client

```gdscript
EOS.Guards.GuardsInterface.remove_notify_message_to_client(notification_id: int) -> void
```

C#: `Guards.GuardsInterface.RemoveNotifyMessageToClient` returns `void`.

SDK: [EOS_Guards_RemoveNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-remove-notify-message-to-client)

### scan

```gdscript
EOS.Guards.GuardsInterface.scan(options: ScanOptions) -> Result
```

C#: `Guards.GuardsInterface.Scan` returns `Result`.

SDK: [EOS_Guards_Scan](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-scan)

Options: `ScanOptions` ([EOS_Guards_ScanOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-scan-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `settings` | [Dictionary (EOS_Guards_ScanSettings)](#eos_guards_scansettings) | optional |
| `value` | Variant |  |
| `id` | String |  |
| `id_type` | [GuardIdType](#guardidtype) |  |
| `tags` | PackedStringArray |  |
| `ports` | PackedInt64Array |  |
| `labels` | [Array of Dictionary (EOS_Guards_Label)](#eos_guards_label) |  |
| `keys` | PackedStringArray |  |
| `values` | PackedStringArray |  |

### unregister_client

```gdscript
EOS.Guards.GuardsInterface.unregister_client(options: UnregisterClientOptions) -> Result
```

C#: `Guards.GuardsInterface.UnregisterClient` returns `Result`.

SDK: [EOS_Guards_UnregisterClient](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-unregister-client)

Options: `UnregisterClientOptions` ([EOS_Guards_UnregisterClientOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-unregister-client-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |

## Notifications

### anticheat_server_interface_message_to_client

Signal on `IEOS`. C#: event `Guards.GuardsInterface.MessageToClient`.

SDK: [EOS_Guards_AddNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-guards-add-notify-message-to-client)

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `channel` | int |
| `message_data` | PackedByteArray |

## EOSGGuardPass

C#: `GuardPass`. Released with [EOS_GuardPass_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-guard-pass-release).

### EOSGGuardPass.get_level

```gdscript
get_level(options: EOS.Guards.GuardPassGetLevelOptions = null) -> int
```

C#: `GuardPass.GetLevel` returns `long`.

SDK: [EOS_GuardPass_GetLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-guard-pass-get-level)

### EOSGGuardPass.set_tags

```gdscript
set_tags(options: EOS.Guards.GuardPassSetTagsOptions) -> Result
```

C#: `GuardPass.SetTags` returns `Result`.

SDK: [EOS_GuardPass_SetTags](https://dev.epicgames.com/docs/api-ref/functions/eos-guard-pass-set-tags)

Options: `GuardPassSetTagsOptions` ([EOS_GuardPass_SetTagsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-guard-pass-set-tags-options))

| Field | Type | Notes |
| --- | --- | --- |
| `tags` | PackedStringArray |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Guards_Label

SDK: [EOS_Guards_Label](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-label)

| Key | Type |
| --- | --- |
| `name` | String |

### EOS_Guards_Record

SDK: [EOS_Guards_Record](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-record)

| Key | Type |
| --- | --- |
| `ratio` | float |
| `account_id` | String |
| `delta` | int |
| `total` | int |
| `outcome` | Result |
| `stamp` | int |
| `level` | int |
| `entries` | Array of Dictionary with `name` (String), `count` (int) |

### EOS_Guards_ScanSettings

SDK: [EOS_Guards_ScanSettings](https://dev.epicgames.com/docs/api-ref/structs/eos-guards-scan-settings)

| Key | Type |
| --- | --- |
| `depth` | int |
| `deep` | bool |
