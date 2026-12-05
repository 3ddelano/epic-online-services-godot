---
title: Auth
---

# Auth

GDScript: `EOS.Auth`. C#: `EOSG.Auth`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HAuth](../heos/hauth.md). Classes: [EOSGContinuanceToken](./eosgcontinuancetoken.md). Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### AuthTokenType

SDK: [EOS_EAuthTokenType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-auth-token-type)

| Name | Value |
| --- | --- |
| `Client` | 0 |
| `User` | 1 |

### LinkAccountFlags

SDK: [EOS_ELinkAccountFlags](https://dev.epicgames.com/docs/api-ref/enums/eos-e-link-account-flags)

| Name | Value |
| --- | --- |
| `NoFlags` | 0 |
| `NintendoNsaId` | 1 |

### AuthScopeFlags

SDK: [EOS_EAuthScopeFlags](https://dev.epicgames.com/docs/api-ref/enums/eos-e-auth-scope-flags)

| Name | Value |
| --- | --- |
| `NoFlags` | 0 |
| `BasicProfile` | 1 |
| `FriendsList` | 2 |
| `Presence` | 4 |
| `FriendsManagement` | 8 |
| `Email` | 16 |
| `Country` | 32 |

### LoginCredentialType

SDK: [EOS_ELoginCredentialType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-login-credential-type)

| Name | Value |
| --- | --- |
| `PasswordDeprecated` | 0 |
| `ExchangeCode` | 1 |
| `PersistentAuth` | 2 |
| `DeviceCode` | 3 |
| `Developer` | 4 |
| `RefreshToken` | 5 |
| `AccountPortal` | 6 |
| `ExternalAuth` | 7 |

### LoginFlags

SDK: bit flags, the `EOS_LF_*` defines

| Name | Value |
| --- | --- |
| `None` | 0 |
| `NoUserInterface` | 1 |
| `NoInternalRetry` | 2 |

## Functions

### add_notify_login_status_changed

```gdscript
EOS.Auth.AuthInterface.add_notify_login_status_changed(options: AddNotifyLoginStatusChangedOptions = new()) -> int
```

C#: `Auth.AuthInterface.AddNotifyLoginStatusChanged` returns `long`.

SDK: [EOS_Auth_AddNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-add-notify-login-status-changed)

Emits [`auth_interface_login_status_changed`](#auth_interface_login_status_changed) on each event until the returned id is passed to [`remove_notify_login_status_changed()`](#remove_notify_login_status_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"auth_interface_login_status_changed"`, to [`remove_notify_login_status_changed()`](#remove_notify_login_status_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### cancel_login

```gdscript
EOS.Auth.AuthInterface.cancel_login(options: CancelLoginOptions = new()) -> EOSGRequest
```

C#: `Auth.AuthInterface.CancelLogin` returns `Request<CancelLoginResult>`.

SDK: [EOS_Auth_CancelLogin](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-cancel-login)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### copy_id_token

```gdscript
EOS.Auth.AuthInterface.copy_id_token(options: CopyIdTokenOptions) -> Dictionary
```

C#: `Auth.AuthInterface.CopyIdToken` returns `CopyIdTokenResult`.

SDK: [EOS_Auth_CopyIdToken](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-copy-id-token)

Options: `CopyIdTokenOptions` ([EOS_Auth_CopyIdTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-copy-id-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `account_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `id_token` | [Dictionary (EOS_Auth_IdToken)](#eos_auth_idtoken) |

### copy_user_auth_token

```gdscript
EOS.Auth.AuthInterface.copy_user_auth_token(options: CopyUserAuthTokenOptions = new(), local_user_id: String) -> Dictionary
```

C#: `Auth.AuthInterface.CopyUserAuthToken` returns `CopyUserAuthTokenResult`.

SDK: [EOS_Auth_CopyUserAuthToken](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-copy-user-auth-token)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `user_auth_token` | [Dictionary (EOS_Auth_Token)](#eos_auth_token) |

### delete_persistent_auth

```gdscript
EOS.Auth.AuthInterface.delete_persistent_auth(options: DeletePersistentAuthOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.DeletePersistentAuth` returns `Request<DeletePersistentAuthResult>`.

SDK: [EOS_Auth_DeletePersistentAuth](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-delete-persistent-auth)

Options: `DeletePersistentAuthOptions` ([EOS_Auth_DeletePersistentAuthOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-delete-persistent-auth-options))

| Field | Type | Notes |
| --- | --- | --- |
| `refresh_token` | String | optional |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### get_logged_in_account_by_index

```gdscript
EOS.Auth.AuthInterface.get_logged_in_account_by_index(index: int) -> String
```

C#: `Auth.AuthInterface.GetLoggedInAccountByIndex` returns `string`.

SDK: [EOS_Auth_GetLoggedInAccountByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-logged-in-account-by-index)

### get_logged_in_accounts_count

```gdscript
EOS.Auth.AuthInterface.get_logged_in_accounts_count() -> int
```

C#: `Auth.AuthInterface.GetLoggedInAccountsCount` returns `long`.

SDK: [EOS_Auth_GetLoggedInAccountsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-logged-in-accounts-count)

### get_login_status

```gdscript
EOS.Auth.AuthInterface.get_login_status(local_user_id: String = EOS.get_local_epic_account_id()) -> LoginStatus
```

C#: `Auth.AuthInterface.GetLoginStatus` returns `long`.

SDK: [EOS_Auth_GetLoginStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-login-status)

### get_merged_account_by_index

```gdscript
EOS.Auth.AuthInterface.get_merged_account_by_index(local_user_id: String, index: int) -> String
```

C#: `Auth.AuthInterface.GetMergedAccountByIndex` returns `string`.

SDK: [EOS_Auth_GetMergedAccountByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-merged-account-by-index)

### get_merged_accounts_count

```gdscript
EOS.Auth.AuthInterface.get_merged_accounts_count(local_user_id: String = EOS.get_local_epic_account_id()) -> int
```

C#: `Auth.AuthInterface.GetMergedAccountsCount` returns `long`.

SDK: [EOS_Auth_GetMergedAccountsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-merged-accounts-count)

### get_selected_account_id

```gdscript
EOS.Auth.AuthInterface.get_selected_account_id(local_user_id: String = EOS.get_local_epic_account_id()) -> Dictionary
```

C#: `Auth.AuthInterface.GetSelectedAccountId` returns `GetSelectedAccountIdResult`.

SDK: [EOS_Auth_GetSelectedAccountId](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-get-selected-account-id)

### link_account

```gdscript
EOS.Auth.AuthInterface.link_account(options: LinkAccountOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.LinkAccount` returns `Request<LinkAccountResult>`.

SDK: [EOS_Auth_LinkAccount](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-link-account)

Options: `LinkAccountOptions` ([EOS_Auth_LinkAccountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-link-account-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `link_account_flags` | [LinkAccountFlags](#linkaccountflags) |  |
| `continuance_token` | [EOSGContinuanceToken](./eosgcontinuancetoken.md) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `pin_grant_info` | Dictionary with `user_code` (String), `verification_uri` (String), `expires_in` (int), `verification_uri_complete` (String) |

### login

```gdscript
EOS.Auth.AuthInterface.login(options: LoginOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.Login` returns `Request<LoginResult>`.

SDK: [EOS_Auth_Login](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-login)

Options: `LoginOptions` ([EOS_Auth_LoginOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-login-options))

| Field | Type | Notes |
| --- | --- | --- |
| `credentials` | [Credentials](#credentials) |  |
| `scope_flags` | [AuthScopeFlags](#authscopeflags) |  |
| `login_flags` | int |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `pin_grant_info` | Dictionary with `user_code` (String), `verification_uri` (String), `expires_in` (int), `verification_uri_complete` (String) |
| `continuance_token` | [EOSGContinuanceToken](./eosgcontinuancetoken.md) |

### logout

```gdscript
EOS.Auth.AuthInterface.logout(options: LogoutOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.Logout` returns `Request<LogoutResult>`.

SDK: [EOS_Auth_Logout](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-logout)

Options: `LogoutOptions` ([EOS_Auth_LogoutOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-logout-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_id_token

```gdscript
EOS.Auth.AuthInterface.query_id_token(options: QueryIdTokenOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.QueryIdToken` returns `Request<QueryIdTokenResult>`.

SDK: [EOS_Auth_QueryIdToken](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-query-id-token)

Options: `QueryIdTokenOptions` ([EOS_Auth_QueryIdTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-query-id-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_account_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_account_id` | String |

### remove_notify_login_status_changed

```gdscript
EOS.Auth.AuthInterface.remove_notify_login_status_changed(notification_id: int) -> void
```

C#: `Auth.AuthInterface.RemoveNotifyLoginStatusChanged` returns `void`.

SDK: [EOS_Auth_RemoveNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-remove-notify-login-status-changed)

### verify_id_token

```gdscript
EOS.Auth.AuthInterface.verify_id_token(options: VerifyIdTokenOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.VerifyIdToken` returns `Request<VerifyIdTokenResult>`.

SDK: [EOS_Auth_VerifyIdToken](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-verify-id-token)

Options: `VerifyIdTokenOptions` ([EOS_Auth_VerifyIdTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-verify-id-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `id_token` | [IdToken](#idtoken) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `application_id` | String |
| `client_id` | String |
| `product_id` | String |
| `sandbox_id` | String |
| `deployment_id` | String |
| `display_name` | String |
| `is_external_account_info_present` | bool |
| `external_account_id_type` | int |
| `external_account_id` | String |
| `external_account_display_name` | String |
| `platform` | String |

### verify_user_auth

```gdscript
EOS.Auth.AuthInterface.verify_user_auth(options: VerifyUserAuthOptions) -> EOSGRequest
```

C#: `Auth.AuthInterface.VerifyUserAuth` returns `Request<VerifyUserAuthResult>`.

SDK: [EOS_Auth_VerifyUserAuth](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-verify-user-auth)

Options: `VerifyUserAuthOptions` ([EOS_Auth_VerifyUserAuthOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-verify-user-auth-options))

| Field | Type | Notes |
| --- | --- | --- |
| `auth_token` | [Token](#token) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

## Notifications

### auth_interface_login_status_changed

Signal on [`IEOS`](./ieos.md). C#: event `Auth.AuthInterface.LoginStatusChanged`.

SDK: [EOS_Auth_AddNotifyLoginStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-auth-add-notify-login-status-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_login_status_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["auth_interface_login_status_changed"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `prev_status` | int |
| `current_status` | int |

## Classes

Classes that Options fields take.

### Credentials

GDScript: `EOS.Auth.Credentials`. SDK: [EOS_Auth_Credentials](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-credentials)

| Field | Type | Notes |
| --- | --- | --- |
| `id` | String |  |
| `token` | String |  |
| `type` | [LoginCredentialType](#logincredentialtype) |  |
| `external_type` | [ExternalCredentialType](./enums.md#externalcredentialtype) |  |

### IdToken

GDScript: `EOS.Auth.IdToken`. SDK: [EOS_Auth_IdToken](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-id-token)

| Field | Type | Notes |
| --- | --- | --- |
| `account_id` | String |  |
| `json_web_token` | String |  |

### Token

GDScript: `EOS.Auth.Token`. SDK: [EOS_Auth_Token](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-token)

| Field | Type | Notes |
| --- | --- | --- |
| `app` | String |  |
| `client_id` | String |  |
| `account_id` | String |  |
| `access_token` | String |  |
| `expires_in` | float |  |
| `expires_at` | String |  |
| `auth_type` | [AuthTokenType](#authtokentype) |  |
| `refresh_token` | String |  |
| `refresh_expires_in` | float |  |
| `refresh_expires_at` | String |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Auth_IdToken

SDK: [EOS_Auth_IdToken](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-id-token)

| Key | Type |
| --- | --- |
| `account_id` | String |
| `json_web_token` | String |

### EOS_Auth_Token

SDK: [EOS_Auth_Token](https://dev.epicgames.com/docs/api-ref/structs/eos-auth-token)

| Key | Type |
| --- | --- |
| `app` | String |
| `client_id` | String |
| `account_id` | String |
| `access_token` | String |
| `expires_in` | float |
| `expires_at` | String |
| `auth_type` | [AuthTokenType](#authtokentype) |
| `refresh_token` | String |
| `refresh_expires_in` | float |
| `refresh_expires_at` | String |
