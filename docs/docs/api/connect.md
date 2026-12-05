---
title: Connect
---

# Connect

GDScript: `EOS.Connect`. C#: `EOSG.Connect`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HAuth](../heos/hauth.md). Classes: [EOSGContinuanceToken](./eosgcontinuancetoken.md). Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `CONNECT_TIME_UNDEFINED` | int | `-1` |

## Functions

### add_notify_auth_expiration

```gdscript
EOS.Connect.ConnectInterface.add_notify_auth_expiration(options: AddNotifyAuthExpirationOptions = new()) -> int
```

C#: `Connect.ConnectInterface.AddNotifyAuthExpiration` returns `long`.

SDK: [EOS_Connect_AddNotifyAuthExpiration](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-add-notify-auth-expiration)

Emits [`connect_interface_auth_expiration`](#connect_interface_auth_expiration) on each event until the returned id is passed to [`remove_notify_auth_expiration()`](#remove_notify_auth_expiration).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"connect_interface_auth_expiration"`, to [`remove_notify_auth_expiration()`](#remove_notify_auth_expiration). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_login_status_changed

```gdscript
EOS.Connect.ConnectInterface.add_notify_login_status_changed(options: AddNotifyLoginStatusChangedOptions = new()) -> int
```

C#: `Connect.ConnectInterface.AddNotifyLoginStatusChanged` returns `long`.

SDK: [EOS_Connect_AddNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-add-notify-login-status-changed)

Emits [`connect_interface_login_status_changed`](#connect_interface_login_status_changed) on each event until the returned id is passed to [`remove_notify_login_status_changed()`](#remove_notify_login_status_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"connect_interface_login_status_changed"`, to [`remove_notify_login_status_changed()`](#remove_notify_login_status_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_all_product_user_external_accounts

```gdscript
EOS.Connect.ConnectInterface.copy_all_product_user_external_accounts(options: CopyAllProductUserExternalAccountsOptions) -> Array[Dictionary]
```

C#: `Connect.ConnectInterface.CopyAllProductUserExternalAccounts` returns `ExternalAccountInfo[]`.

SDK: [EOS_Connect_CopyProductUserExternalAccountByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-product-user-external-account-by-index)

Calls `get_product_user_external_account_count`, then `copy_product_user_external_account_by_index` for each index, and returns every item, each a [Dictionary (EOS_Connect_ExternalAccountInfo)](#eos_connect_externalaccountinfo). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllProductUserExternalAccountsOptions` ([EOS_Connect_CopyProductUserExternalAccountByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-product-user-external-account-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### copy_id_token

```gdscript
EOS.Connect.ConnectInterface.copy_id_token(options: CopyIdTokenOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.CopyIdToken` returns `CopyIdTokenResult`.

SDK: [EOS_Connect_CopyIdToken](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-id-token)

Options: `CopyIdTokenOptions` ([EOS_Connect_CopyIdTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-id-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `id_token` | [Dictionary (EOS_Connect_IdToken)](#eos_connect_idtoken) |

### copy_product_user_external_account_by_account_id

```gdscript
EOS.Connect.ConnectInterface.copy_product_user_external_account_by_account_id(options: CopyProductUserExternalAccountByAccountIdOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.CopyProductUserExternalAccountByAccountId` returns `CopyProductUserExternalAccountByAccountIdResult`.

SDK: [EOS_Connect_CopyProductUserExternalAccountByAccountId](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-product-user-external-account-by-account-id)

Options: `CopyProductUserExternalAccountByAccountIdOptions` ([EOS_Connect_CopyProductUserExternalAccountByAccountIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-product-user-external-account-by-account-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `account_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `external_account_info` | [Dictionary (EOS_Connect_ExternalAccountInfo)](#eos_connect_externalaccountinfo) |

### copy_product_user_external_account_by_account_type

```gdscript
EOS.Connect.ConnectInterface.copy_product_user_external_account_by_account_type(options: CopyProductUserExternalAccountByAccountTypeOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.CopyProductUserExternalAccountByAccountType` returns `CopyProductUserExternalAccountByAccountTypeResult`.

SDK: [EOS_Connect_CopyProductUserExternalAccountByAccountType](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-product-user-external-account-by-account-type)

Options: `CopyProductUserExternalAccountByAccountTypeOptions` ([EOS_Connect_CopyProductUserExternalAccountByAccountTypeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-product-user-external-account-by-account-type-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `account_id_type` | [ExternalAccountType](./enums.md#externalaccounttype) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `external_account_info` | [Dictionary (EOS_Connect_ExternalAccountInfo)](#eos_connect_externalaccountinfo) |

### copy_product_user_external_account_by_index

```gdscript
EOS.Connect.ConnectInterface.copy_product_user_external_account_by_index(options: CopyProductUserExternalAccountByIndexOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.CopyProductUserExternalAccountByIndex` returns `CopyProductUserExternalAccountByIndexResult`.

SDK: [EOS_Connect_CopyProductUserExternalAccountByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-product-user-external-account-by-index)

Options: `CopyProductUserExternalAccountByIndexOptions` ([EOS_Connect_CopyProductUserExternalAccountByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-product-user-external-account-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `external_account_info_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `external_account_info` | [Dictionary (EOS_Connect_ExternalAccountInfo)](#eos_connect_externalaccountinfo) |

### copy_product_user_info

```gdscript
EOS.Connect.ConnectInterface.copy_product_user_info(options: CopyProductUserInfoOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.CopyProductUserInfo` returns `CopyProductUserInfoResult`.

SDK: [EOS_Connect_CopyProductUserInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-copy-product-user-info)

Options: `CopyProductUserInfoOptions` ([EOS_Connect_CopyProductUserInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-copy-product-user-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `external_account_info` | [Dictionary (EOS_Connect_ExternalAccountInfo)](#eos_connect_externalaccountinfo) |

### create_device_id

```gdscript
EOS.Connect.ConnectInterface.create_device_id(options: CreateDeviceIdOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.CreateDeviceId` returns `Request<CreateDeviceIdResult>`.

SDK: [EOS_Connect_CreateDeviceId](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-create-device-id)

Options: `CreateDeviceIdOptions` ([EOS_Connect_CreateDeviceIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-create-device-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `device_model` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### create_user

```gdscript
EOS.Connect.ConnectInterface.create_user(options: CreateUserOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.CreateUser` returns `Request<CreateUserResult>`.

SDK: [EOS_Connect_CreateUser](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-create-user)

Options: `CreateUserOptions` ([EOS_Connect_CreateUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-create-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `continuance_token` | [EOSGContinuanceToken](./eosgcontinuancetoken.md) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### delete_device_id

```gdscript
EOS.Connect.ConnectInterface.delete_device_id(options: DeleteDeviceIdOptions = new()) -> EOSGRequest
```

C#: `Connect.ConnectInterface.DeleteDeviceId` returns `Request<DeleteDeviceIdResult>`.

SDK: [EOS_Connect_DeleteDeviceId](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-delete-device-id)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### get_external_account_mapping

```gdscript
EOS.Connect.ConnectInterface.get_external_account_mapping(options: GetExternalAccountMappingsOptions) -> String
```

C#: `Connect.ConnectInterface.GetExternalAccountMapping` returns `string`.

SDK: [EOS_Connect_GetExternalAccountMapping](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-external-account-mapping)

Options: `GetExternalAccountMappingsOptions` ([EOS_Connect_GetExternalAccountMappingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-get-external-account-mappings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `account_id_type` | [ExternalAccountType](./enums.md#externalaccounttype) |  |
| `target_external_user_id` | String |  |

### get_logged_in_user_by_index

```gdscript
EOS.Connect.ConnectInterface.get_logged_in_user_by_index(index: int) -> String
```

C#: `Connect.ConnectInterface.GetLoggedInUserByIndex` returns `string`.

SDK: [EOS_Connect_GetLoggedInUserByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-logged-in-user-by-index)

### get_logged_in_users_count

```gdscript
EOS.Connect.ConnectInterface.get_logged_in_users_count() -> int
```

C#: `Connect.ConnectInterface.GetLoggedInUsersCount` returns `long`.

SDK: [EOS_Connect_GetLoggedInUsersCount](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-logged-in-users-count)

### get_login_status

```gdscript
EOS.Connect.ConnectInterface.get_login_status(local_user_id: String = EOS.get_local_product_user_id()) -> LoginStatus
```

C#: `Connect.ConnectInterface.GetLoginStatus` returns `long`.

SDK: [EOS_Connect_GetLoginStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-login-status)

### get_product_user_external_account_count

```gdscript
EOS.Connect.ConnectInterface.get_product_user_external_account_count(options: GetProductUserExternalAccountCountOptions) -> int
```

C#: `Connect.ConnectInterface.GetProductUserExternalAccountCount` returns `long`.

SDK: [EOS_Connect_GetProductUserExternalAccountCount](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-product-user-external-account-count)

Options: `GetProductUserExternalAccountCountOptions` ([EOS_Connect_GetProductUserExternalAccountCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-get-product-user-external-account-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### get_product_user_id_mapping

```gdscript
EOS.Connect.ConnectInterface.get_product_user_id_mapping(options: GetProductUserIdMappingOptions) -> Dictionary
```

C#: `Connect.ConnectInterface.GetProductUserIdMapping` returns `GetProductUserIdMappingResult`.

SDK: [EOS_Connect_GetProductUserIdMapping](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-get-product-user-id-mapping)

Options: `GetProductUserIdMappingOptions` ([EOS_Connect_GetProductUserIdMappingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-get-product-user-id-mapping-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `account_id_type` | [ExternalAccountType](./enums.md#externalaccounttype) |  |
| `target_product_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `account_id` | String |

### link_account

```gdscript
EOS.Connect.ConnectInterface.link_account(options: LinkAccountOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.LinkAccount` returns `Request<LinkAccountResult>`.

SDK: [EOS_Connect_LinkAccount](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-link-account)

Options: `LinkAccountOptions` ([EOS_Connect_LinkAccountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-link-account-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `continuance_token` | [EOSGContinuanceToken](./eosgcontinuancetoken.md) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### login

```gdscript
EOS.Connect.ConnectInterface.login(options: LoginOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.Login` returns `Request<LoginResult>`.

SDK: [EOS_Connect_Login](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-login)

Options: `LoginOptions` ([EOS_Connect_LoginOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-login-options))

| Field | Type | Notes |
| --- | --- | --- |
| `credentials` | [Credentials](#credentials) |  |
| `user_login_info` | [UserLoginInfo](#userlogininfo) | optional |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `continuance_token` | [EOSGContinuanceToken](./eosgcontinuancetoken.md) |

### logout

```gdscript
EOS.Connect.ConnectInterface.logout(options: LogoutOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.Logout` returns `Request<LogoutResult>`.

SDK: [EOS_Connect_Logout](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-logout)

Options: `LogoutOptions` ([EOS_Connect_LogoutOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-logout-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_external_account_mappings

```gdscript
EOS.Connect.ConnectInterface.query_external_account_mappings(options: QueryExternalAccountMappingsOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.QueryExternalAccountMappings` returns `Request<QueryExternalAccountMappingsResult>`.

SDK: [EOS_Connect_QueryExternalAccountMappings](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-query-external-account-mappings)

Options: `QueryExternalAccountMappingsOptions` ([EOS_Connect_QueryExternalAccountMappingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-query-external-account-mappings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `account_id_type` | [ExternalAccountType](./enums.md#externalaccounttype) |  |
| `external_account_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_product_user_id_mappings

```gdscript
EOS.Connect.ConnectInterface.query_product_user_id_mappings(options: QueryProductUserIdMappingsOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.QueryProductUserIdMappings` returns `Request<QueryProductUserIdMappingsResult>`.

SDK: [EOS_Connect_QueryProductUserIdMappings](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-query-product-user-id-mappings)

Options: `QueryProductUserIdMappingsOptions` ([EOS_Connect_QueryProductUserIdMappingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-query-product-user-id-mappings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `product_user_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### remove_notify_auth_expiration

```gdscript
EOS.Connect.ConnectInterface.remove_notify_auth_expiration(notification_id: int) -> void
```

C#: `Connect.ConnectInterface.RemoveNotifyAuthExpiration` returns `void`.

SDK: [EOS_Connect_RemoveNotifyAuthExpiration](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-remove-notify-auth-expiration)

### remove_notify_login_status_changed

```gdscript
EOS.Connect.ConnectInterface.remove_notify_login_status_changed(notification_id: int) -> void
```

C#: `Connect.ConnectInterface.RemoveNotifyLoginStatusChanged` returns `void`.

SDK: [EOS_Connect_RemoveNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-remove-notify-login-status-changed)

### transfer_device_id_account

```gdscript
EOS.Connect.ConnectInterface.transfer_device_id_account(options: TransferDeviceIdAccountOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.TransferDeviceIdAccount` returns `Request<TransferDeviceIdAccountResult>`.

SDK: [EOS_Connect_TransferDeviceIdAccount](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-transfer-device-id-account)

Options: `TransferDeviceIdAccountOptions` ([EOS_Connect_TransferDeviceIdAccountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-transfer-device-id-account-options))

| Field | Type | Notes |
| --- | --- | --- |
| `primary_local_user_id` | String |  |
| `local_device_user_id` | String |  |
| `product_user_id_to_preserve` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### unlink_account

```gdscript
EOS.Connect.ConnectInterface.unlink_account(options: UnlinkAccountOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.UnlinkAccount` returns `Request<UnlinkAccountResult>`.

SDK: [EOS_Connect_UnlinkAccount](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-unlink-account)

Options: `UnlinkAccountOptions` ([EOS_Connect_UnlinkAccountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-unlink-account-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### verify_id_token

```gdscript
EOS.Connect.ConnectInterface.verify_id_token(options: VerifyIdTokenOptions) -> EOSGRequest
```

C#: `Connect.ConnectInterface.VerifyIdToken` returns `Request<VerifyIdTokenResult>`.

SDK: [EOS_Connect_VerifyIdToken](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-verify-id-token)

Options: `VerifyIdTokenOptions` ([EOS_Connect_VerifyIdTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-verify-id-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `id_token` | [IdToken](#idtoken) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `product_user_id` | String |
| `is_account_info_present` | bool |
| `account_id_type` | int |
| `account_id` | String |
| `platform` | String |
| `device_type` | String |
| `client_id` | String |
| `product_id` | String |
| `sandbox_id` | String |
| `deployment_id` | String |

## Notifications

### connect_interface_auth_expiration

Signal on [`IEOS`](./ieos.md). C#: event `Connect.ConnectInterface.AuthExpiration`.

SDK: [EOS_Connect_AddNotifyAuthExpiration](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-add-notify-auth-expiration)

Subscribed when the platform is created, so connect to it without calling `add_notify_auth_expiration()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["connect_interface_auth_expiration"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |

### connect_interface_login_status_changed

Signal on [`IEOS`](./ieos.md). C#: event `Connect.ConnectInterface.LoginStatusChanged`.

SDK: [EOS_Connect_AddNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-connect-add-notify-login-status-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_login_status_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["connect_interface_login_status_changed"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `previous_status` | int |
| `current_status` | int |

## Classes

Classes that Options fields take.

### Credentials

GDScript: `EOS.Connect.Credentials`. SDK: [EOS_Connect_Credentials](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-credentials)

| Field | Type | Notes |
| --- | --- | --- |
| `token` | String |  |
| `type` | [ExternalCredentialType](./enums.md#externalcredentialtype) |  |

### IdToken

GDScript: `EOS.Connect.IdToken`. SDK: [EOS_Connect_IdToken](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-id-token)

| Field | Type | Notes |
| --- | --- | --- |
| `product_user_id` | String |  |
| `json_web_token` | String |  |

### UserLoginInfo

GDScript: `EOS.Connect.UserLoginInfo`. SDK: [EOS_Connect_UserLoginInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-user-login-info)

| Field | Type | Notes |
| --- | --- | --- |
| `display_name` | String |  |
| `nsa_id_token` | String |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Connect_ExternalAccountInfo

SDK: [EOS_Connect_ExternalAccountInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-external-account-info)

| Key | Type |
| --- | --- |
| `product_user_id` | String |
| `display_name` | String |
| `account_id` | String |
| `account_id_type` | [ExternalAccountType](./enums.md#externalaccounttype) |
| `last_login_time` | int |

### EOS_Connect_IdToken

SDK: [EOS_Connect_IdToken](https://dev.epicgames.com/docs/api-ref/structs/eos-connect-id-token)

| Key | Type |
| --- | --- |
| `product_user_id` | String |
| `json_web_token` | String |
