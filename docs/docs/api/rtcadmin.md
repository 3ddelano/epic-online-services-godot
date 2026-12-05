---
title: RTCAdmin
---

# RTCAdmin

GDScript: `EOS.RTCAdmin`. C#: `EOSG.RtcAdmin`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HLobbies](../heos/hlobbies.md). Guide: [Lobbies](../topics/lobbies.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Functions

### copy_user_token_by_index

```gdscript
EOS.RTCAdmin.RTCAdminInterface.copy_user_token_by_index(options: CopyUserTokenByIndexOptions) -> Dictionary
```

C#: `RtcAdmin.RtcAdminInterface.CopyUserTokenByIndex` returns `CopyUserTokenByIndexResult`.

SDK: [EOS_RTCAdmin_CopyUserTokenByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-admin-copy-user-token-by-index)

Options: `CopyUserTokenByIndexOptions` ([EOS_RTCAdmin_CopyUserTokenByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-copy-user-token-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `user_token_index` | int |  |
| `query_id` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `user_token` | [Dictionary (EOS_RTCAdmin_UserToken)](#eos_rtcadmin_usertoken) |

### copy_user_token_by_user_id

```gdscript
EOS.RTCAdmin.RTCAdminInterface.copy_user_token_by_user_id(options: CopyUserTokenByUserIdOptions) -> Dictionary
```

C#: `RtcAdmin.RtcAdminInterface.CopyUserTokenByUserId` returns `CopyUserTokenByUserIdResult`.

SDK: [EOS_RTCAdmin_CopyUserTokenByUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-admin-copy-user-token-by-user-id)

Options: `CopyUserTokenByUserIdOptions` ([EOS_RTCAdmin_CopyUserTokenByUserIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-copy-user-token-by-user-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |
| `query_id` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `user_token` | [Dictionary (EOS_RTCAdmin_UserToken)](#eos_rtcadmin_usertoken) |

### kick

```gdscript
EOS.RTCAdmin.RTCAdminInterface.kick(options: KickOptions) -> EOSGRequest
```

C#: `RtcAdmin.RtcAdminInterface.Kick` returns `Request<KickResult>`.

SDK: [EOS_RTCAdmin_Kick](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-admin-kick)

Options: `KickOptions` ([EOS_RTCAdmin_KickOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-kick-options))

| Field | Type | Notes |
| --- | --- | --- |
| `room_name` | String |  |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### query_join_room_token

```gdscript
EOS.RTCAdmin.RTCAdminInterface.query_join_room_token(options: QueryJoinRoomTokenOptions) -> EOSGRequest
```

C#: `RtcAdmin.RtcAdminInterface.QueryJoinRoomToken` returns `Request<QueryJoinRoomTokenResult>`.

SDK: [EOS_RTCAdmin_QueryJoinRoomToken](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-admin-query-join-room-token)

Options: `QueryJoinRoomTokenOptions` ([EOS_RTCAdmin_QueryJoinRoomTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-query-join-room-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `target_user_ids` | PackedStringArray |  |
| `target_user_ip_addresses` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `room_name` | String |
| `client_base_url` | String |
| `query_id` | int |
| `token_count` | int |

### set_participant_hard_mute

```gdscript
EOS.RTCAdmin.RTCAdminInterface.set_participant_hard_mute(options: SetParticipantHardMuteOptions) -> EOSGRequest
```

C#: `RtcAdmin.RtcAdminInterface.SetParticipantHardMute` returns `Request<SetParticipantHardMuteResult>`.

SDK: [EOS_RTCAdmin_SetParticipantHardMute](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-admin-set-participant-hard-mute)

Options: `SetParticipantHardMuteOptions` ([EOS_RTCAdmin_SetParticipantHardMuteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-set-participant-hard-mute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `room_name` | String |  |
| `target_user_id` | String |  |
| `mute` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_RTCAdmin_UserToken

SDK: [EOS_RTCAdmin_UserToken](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-admin-user-token)

| Key | Type |
| --- | --- |
| `product_user_id` | String |
| `token` | String |
