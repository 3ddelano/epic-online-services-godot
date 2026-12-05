---
title: KWS
---

# KWS

GDScript: `EOS.KWS`. C#: `EOSG.Kws`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Other interfaces](../topics/low-level-features.md#other-interfaces).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### KWSPermissionStatus

SDK: [EOS_EKWSPermissionStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ekws-permission-status)

| Name | Value |
| --- | --- |
| `Granted` | 0 |
| `Rejected` | 1 |
| `Pending` | 2 |

## Functions

### add_notify_permissions_update_received

```gdscript
EOS.KWS.KWSInterface.add_notify_permissions_update_received(options: AddNotifyPermissionsUpdateReceivedOptions = new()) -> int
```

C#: `Kws.KwsInterface.AddNotifyPermissionsUpdateReceived` returns `long`.

SDK: [EOS_KWS_AddNotifyPermissionsUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-add-notify-permissions-update-received)

Emits [`kws_interface_permissions_update_received`](#kws_interface_permissions_update_received) on each event until the returned id is passed to [`remove_notify_permissions_update_received()`](#remove_notify_permissions_update_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"kws_interface_permissions_update_received"`, to [`remove_notify_permissions_update_received()`](#remove_notify_permissions_update_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_all_permissions

```gdscript
EOS.KWS.KWSInterface.copy_all_permissions(options: CopyAllPermissionsOptions) -> Array[Dictionary]
```

C#: `Kws.KwsInterface.CopyAllPermissions` returns `PermissionStatus[]`.

SDK: [EOS_KWS_CopyPermissionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-copy-permission-by-index)

Calls `get_permissions_count`, then `copy_permission_by_index` for each index, and returns every item, each a [Dictionary (EOS_KWS_PermissionStatus)](#eos_kws_permissionstatus). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllPermissionsOptions` ([EOS_KWS_CopyPermissionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-copy-permission-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_permission_by_index

```gdscript
EOS.KWS.KWSInterface.copy_permission_by_index(options: CopyPermissionByIndexOptions) -> Dictionary
```

C#: `Kws.KwsInterface.CopyPermissionByIndex` returns `CopyPermissionByIndexResult`.

SDK: [EOS_KWS_CopyPermissionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-copy-permission-by-index)

Options: `CopyPermissionByIndexOptions` ([EOS_KWS_CopyPermissionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-copy-permission-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `permission` | [Dictionary (EOS_KWS_PermissionStatus)](#eos_kws_permissionstatus) |

### create_user

```gdscript
EOS.KWS.KWSInterface.create_user(options: CreateUserOptions) -> EOSGRequest
```

C#: `Kws.KwsInterface.CreateUser` returns `Request<CreateUserResult>`.

SDK: [EOS_KWS_CreateUser](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-create-user)

Options: `CreateUserOptions` ([EOS_KWS_CreateUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-create-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `date_of_birth` | String |  |
| `parent_email` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `kws_user_id` | String |
| `is_minor` | bool |

### get_permission_by_key

```gdscript
EOS.KWS.KWSInterface.get_permission_by_key(options: GetPermissionByKeyOptions) -> Dictionary
```

C#: `Kws.KwsInterface.GetPermissionByKey` returns `GetPermissionByKeyResult`.

SDK: [EOS_KWS_GetPermissionByKey](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-get-permission-by-key)

Options: `GetPermissionByKeyOptions` ([EOS_KWS_GetPermissionByKeyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-get-permission-by-key-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `key` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `permission` | [KWSPermissionStatus](#kwspermissionstatus) |

### get_permissions_count

```gdscript
EOS.KWS.KWSInterface.get_permissions_count(options: GetPermissionsCountOptions) -> int
```

C#: `Kws.KwsInterface.GetPermissionsCount` returns `long`.

SDK: [EOS_KWS_GetPermissionsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-get-permissions-count)

Options: `GetPermissionsCountOptions` ([EOS_KWS_GetPermissionsCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-get-permissions-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### query_age_gate

```gdscript
EOS.KWS.KWSInterface.query_age_gate(options: QueryAgeGateOptions = new()) -> EOSGRequest
```

C#: `Kws.KwsInterface.QueryAgeGate` returns `Request<QueryAgeGateResult>`.

SDK: [EOS_KWS_QueryAgeGate](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-query-age-gate)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `country_code` | String |
| `age_of_consent` | int |

### query_permissions

```gdscript
EOS.KWS.KWSInterface.query_permissions(options: QueryPermissionsOptions) -> EOSGRequest
```

C#: `Kws.KwsInterface.QueryPermissions` returns `Request<QueryPermissionsResult>`.

SDK: [EOS_KWS_QueryPermissions](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-query-permissions)

Options: `QueryPermissionsOptions` ([EOS_KWS_QueryPermissionsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-query-permissions-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `kws_user_id` | String |
| `date_of_birth` | String |
| `is_minor` | bool |
| `parent_email` | String |

### remove_notify_permissions_update_received

```gdscript
EOS.KWS.KWSInterface.remove_notify_permissions_update_received(notification_id: int) -> void
```

C#: `Kws.KwsInterface.RemoveNotifyPermissionsUpdateReceived` returns `void`.

SDK: [EOS_KWS_RemoveNotifyPermissionsUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-remove-notify-permissions-update-received)

### request_permissions

```gdscript
EOS.KWS.KWSInterface.request_permissions(options: RequestPermissionsOptions) -> EOSGRequest
```

C#: `Kws.KwsInterface.RequestPermissions` returns `Request<RequestPermissionsResult>`.

SDK: [EOS_KWS_RequestPermissions](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-request-permissions)

Options: `RequestPermissionsOptions` ([EOS_KWS_RequestPermissionsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-request-permissions-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `permission_keys` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### update_parent_email

```gdscript
EOS.KWS.KWSInterface.update_parent_email(options: UpdateParentEmailOptions) -> EOSGRequest
```

C#: `Kws.KwsInterface.UpdateParentEmail` returns `Request<UpdateParentEmailResult>`.

SDK: [EOS_KWS_UpdateParentEmail](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-update-parent-email)

Options: `UpdateParentEmailOptions` ([EOS_KWS_UpdateParentEmailOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-update-parent-email-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `parent_email` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

## Notifications

### kws_interface_permissions_update_received

Signal on [`IEOS`](./ieos.md). C#: event `Kws.KwsInterface.PermissionsUpdateReceived`.

SDK: [EOS_KWS_AddNotifyPermissionsUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-kws-add-notify-permissions-update-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_permissions_update_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["kws_interface_permissions_update_received"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `kws_user_id` | String |
| `date_of_birth` | String |
| `is_minor` | bool |
| `parent_email` | String |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_KWS_PermissionStatus

SDK: [EOS_KWS_PermissionStatus](https://dev.epicgames.com/docs/api-ref/structs/eos-kws-permission-status)

| Key | Type |
| --- | --- |
| `name` | String |
| `status` | [KWSPermissionStatus](#kwspermissionstatus) |
