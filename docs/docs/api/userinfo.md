---
title: UserInfo
---

# UserInfo

GDScript: `EOS.UserInfo`. C#: `EOSG.UserInfo`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

## Functions

### copy_all_external_user_info

```gdscript
EOS.UserInfo.UserInfoInterface.copy_all_external_user_info(options: CopyAllExternalUserInfoOptions) -> Array[Dictionary]
```

C#: `UserInfo.UserInfoInterface.CopyAllExternalUserInfo` returns `ExternalUserInfo[]`.

SDK: [EOS_UserInfo_CopyExternalUserInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-external-user-info-by-index)

Calls `get_external_user_info_count`, then `copy_external_user_info_by_index` for each index, and returns every item, each a Dictionary (EOS_UserInfo_ExternalUserInfo). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllExternalUserInfoOptions` ([EOS_UserInfo_CopyExternalUserInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-external-user-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

### copy_best_display_name

```gdscript
EOS.UserInfo.UserInfoInterface.copy_best_display_name(options: CopyBestDisplayNameOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyBestDisplayName` returns `CopyBestDisplayNameResult`.

SDK: [EOS_UserInfo_CopyBestDisplayName](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-best-display-name)

Options: `CopyBestDisplayNameOptions` ([EOS_UserInfo_CopyBestDisplayNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-best-display-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `best_display_name` | Dictionary (EOS_UserInfo_BestDisplayName) |

### copy_best_display_name_with_platform

```gdscript
EOS.UserInfo.UserInfoInterface.copy_best_display_name_with_platform(options: CopyBestDisplayNameWithPlatformOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyBestDisplayNameWithPlatform` returns `CopyBestDisplayNameWithPlatformResult`.

SDK: [EOS_UserInfo_CopyBestDisplayNameWithPlatform](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-best-display-name-with-platform)

Options: `CopyBestDisplayNameWithPlatformOptions` ([EOS_UserInfo_CopyBestDisplayNameWithPlatformOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-best-display-name-with-platform-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `target_platform_type` | OnlinePlatformType |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `best_display_name` | Dictionary (EOS_UserInfo_BestDisplayName) |

### copy_external_user_info_by_account_id

```gdscript
EOS.UserInfo.UserInfoInterface.copy_external_user_info_by_account_id(options: CopyExternalUserInfoByAccountIdOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyExternalUserInfoByAccountId` returns `CopyExternalUserInfoByAccountIdResult`.

SDK: [EOS_UserInfo_CopyExternalUserInfoByAccountId](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-external-user-info-by-account-id)

Options: `CopyExternalUserInfoByAccountIdOptions` ([EOS_UserInfo_CopyExternalUserInfoByAccountIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-external-user-info-by-account-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `account_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `external_user_info` | Dictionary (EOS_UserInfo_ExternalUserInfo) |

### copy_external_user_info_by_account_type

```gdscript
EOS.UserInfo.UserInfoInterface.copy_external_user_info_by_account_type(options: CopyExternalUserInfoByAccountTypeOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyExternalUserInfoByAccountType` returns `CopyExternalUserInfoByAccountTypeResult`.

SDK: [EOS_UserInfo_CopyExternalUserInfoByAccountType](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-external-user-info-by-account-type)

Options: `CopyExternalUserInfoByAccountTypeOptions` ([EOS_UserInfo_CopyExternalUserInfoByAccountTypeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-external-user-info-by-account-type-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `account_type` | ExternalAccountType |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `external_user_info` | Dictionary (EOS_UserInfo_ExternalUserInfo) |

### copy_external_user_info_by_index

```gdscript
EOS.UserInfo.UserInfoInterface.copy_external_user_info_by_index(options: CopyExternalUserInfoByIndexOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyExternalUserInfoByIndex` returns `CopyExternalUserInfoByIndexResult`.

SDK: [EOS_UserInfo_CopyExternalUserInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-external-user-info-by-index)

Options: `CopyExternalUserInfoByIndexOptions` ([EOS_UserInfo_CopyExternalUserInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-external-user-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `external_user_info` | Dictionary (EOS_UserInfo_ExternalUserInfo) |

### copy_user_info

```gdscript
EOS.UserInfo.UserInfoInterface.copy_user_info(options: CopyUserInfoOptions) -> Dictionary
```

C#: `UserInfo.UserInfoInterface.CopyUserInfo` returns `CopyUserInfoResult`.

SDK: [EOS_UserInfo_CopyUserInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-copy-user-info)

Options: `CopyUserInfoOptions` ([EOS_UserInfo_CopyUserInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-copy-user-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `user_info` | Dictionary (EOS_UserInfo) |

### get_external_user_info_count

```gdscript
EOS.UserInfo.UserInfoInterface.get_external_user_info_count(options: GetExternalUserInfoCountOptions) -> int
```

C#: `UserInfo.UserInfoInterface.GetExternalUserInfoCount` returns `long`.

SDK: [EOS_UserInfo_GetExternalUserInfoCount](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-get-external-user-info-count)

Options: `GetExternalUserInfoCountOptions` ([EOS_UserInfo_GetExternalUserInfoCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-get-external-user-info-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

### get_local_platform_type

```gdscript
EOS.UserInfo.UserInfoInterface.get_local_platform_type(options: GetLocalPlatformTypeOptions = new()) -> OnlinePlatformType
```

C#: `UserInfo.UserInfoInterface.GetLocalPlatformType` returns `long`.

SDK: [EOS_UserInfo_GetLocalPlatformType](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-get-local-platform-type)

### query_user_info

```gdscript
EOS.UserInfo.UserInfoInterface.query_user_info(options: QueryUserInfoOptions) -> EOSGRequest
```

C#: `UserInfo.UserInfoInterface.QueryUserInfo` returns `Request<QueryUserInfoResult>`.

SDK: [EOS_UserInfo_QueryUserInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-query-user-info)

Options: `QueryUserInfoOptions` ([EOS_UserInfo_QueryUserInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-query-user-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `target_user_id` | String |

### query_user_info_by_display_name

```gdscript
EOS.UserInfo.UserInfoInterface.query_user_info_by_display_name(options: QueryUserInfoByDisplayNameOptions) -> EOSGRequest
```

C#: `UserInfo.UserInfoInterface.QueryUserInfoByDisplayName` returns `Request<QueryUserInfoByDisplayNameResult>`.

SDK: [EOS_UserInfo_QueryUserInfoByDisplayName](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-query-user-info-by-display-name)

Options: `QueryUserInfoByDisplayNameOptions` ([EOS_UserInfo_QueryUserInfoByDisplayNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-query-user-info-by-display-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `display_name` | String |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `target_user_id` | String |
| `display_name` | String |

### query_user_info_by_external_account

```gdscript
EOS.UserInfo.UserInfoInterface.query_user_info_by_external_account(options: QueryUserInfoByExternalAccountOptions) -> EOSGRequest
```

C#: `UserInfo.UserInfoInterface.QueryUserInfoByExternalAccount` returns `Request<QueryUserInfoByExternalAccountResult>`.

SDK: [EOS_UserInfo_QueryUserInfoByExternalAccount](https://dev.epicgames.com/docs/api-ref/functions/eos-user-info-query-user-info-by-external-account)

Options: `QueryUserInfoByExternalAccountOptions` ([EOS_UserInfo_QueryUserInfoByExternalAccountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-user-info-query-user-info-by-external-account-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `external_account_id` | String |  |
| `account_type` | ExternalAccountType |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `external_account_id` | String |
| `account_type` | int |
| `target_user_id` | String |
