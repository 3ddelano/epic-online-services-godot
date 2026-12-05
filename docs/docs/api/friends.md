---
title: Friends
---

# Friends

GDScript: `EOS.Friends`. C#: `EOSG.Friends`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HFriends](../heos/hfriends.md), [HPresence](../heos/hpresence.md). Guide: [Friends](../topics/friends.md), [Presence](../topics/presence.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### FriendsStatus

SDK: [EOS_EFriendsStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-friends-status)

| Name | Value |
| --- | --- |
| `NotFriends` | 0 |
| `InviteSent` | 1 |
| `InviteReceived` | 2 |
| `Friends` | 3 |

## Functions

### accept_invite

```gdscript
EOS.Friends.FriendsInterface.accept_invite(options: AcceptInviteOptions) -> EOSGRequest
```

C#: `Friends.FriendsInterface.AcceptInvite` returns `Request<AcceptInviteResult>`.

SDK: [EOS_Friends_AcceptInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-accept-invite)

Options: `AcceptInviteOptions` ([EOS_Friends_AcceptInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-accept-invite-options))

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

### add_notify_blocked_users_update

```gdscript
EOS.Friends.FriendsInterface.add_notify_blocked_users_update(options: AddNotifyBlockedUsersUpdateOptions = new()) -> int
```

C#: `Friends.FriendsInterface.AddNotifyBlockedUsersUpdate` returns `long`.

SDK: [EOS_Friends_AddNotifyBlockedUsersUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-add-notify-blocked-users-update)

Emits [`friends_interface_blocked_users_update`](#friends_interface_blocked_users_update) on each event until the returned id is passed to [`remove_notify_blocked_users_update()`](#remove_notify_blocked_users_update).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"friends_interface_blocked_users_update"`, to [`remove_notify_blocked_users_update()`](#remove_notify_blocked_users_update). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_friends_update

```gdscript
EOS.Friends.FriendsInterface.add_notify_friends_update(options: AddNotifyFriendsUpdateOptions = new()) -> int
```

C#: `Friends.FriendsInterface.AddNotifyFriendsUpdate` returns `long`.

SDK: [EOS_Friends_AddNotifyFriendsUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-add-notify-friends-update)

Emits [`friends_interface_friends_update`](#friends_interface_friends_update) on each event until the returned id is passed to [`remove_notify_friends_update()`](#remove_notify_friends_update).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"friends_interface_friends_update"`, to [`remove_notify_friends_update()`](#remove_notify_friends_update). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### get_all_blocked_users

```gdscript
EOS.Friends.FriendsInterface.get_all_blocked_users(options: GetAllBlockedUsersOptions) -> PackedStringArray
```

C#: `Friends.FriendsInterface.GetAllBlockedUsers` returns `string[]`.

SDK: [EOS_Friends_GetBlockedUserAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-blocked-user-at-index)

Calls `get_blocked_users_count`, then `get_blocked_user_at_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `GetAllBlockedUsersOptions` ([EOS_Friends_GetBlockedUserAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-blocked-user-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_all_friends

```gdscript
EOS.Friends.FriendsInterface.get_all_friends(options: GetAllFriendsOptions) -> PackedStringArray
```

C#: `Friends.FriendsInterface.GetAllFriends` returns `string[]`.

SDK: [EOS_Friends_GetFriendAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-friend-at-index)

Calls `get_friends_count`, then `get_friend_at_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `GetAllFriendsOptions` ([EOS_Friends_GetFriendAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-friend-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_blocked_user_at_index

```gdscript
EOS.Friends.FriendsInterface.get_blocked_user_at_index(options: GetBlockedUserAtIndexOptions) -> String
```

C#: `Friends.FriendsInterface.GetBlockedUserAtIndex` returns `string`.

SDK: [EOS_Friends_GetBlockedUserAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-blocked-user-at-index)

Options: `GetBlockedUserAtIndexOptions` ([EOS_Friends_GetBlockedUserAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-blocked-user-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

### get_blocked_users_count

```gdscript
EOS.Friends.FriendsInterface.get_blocked_users_count(options: GetBlockedUsersCountOptions) -> int
```

C#: `Friends.FriendsInterface.GetBlockedUsersCount` returns `long`.

SDK: [EOS_Friends_GetBlockedUsersCount](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-blocked-users-count)

Options: `GetBlockedUsersCountOptions` ([EOS_Friends_GetBlockedUsersCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-blocked-users-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_friend_at_index

```gdscript
EOS.Friends.FriendsInterface.get_friend_at_index(options: GetFriendAtIndexOptions) -> String
```

C#: `Friends.FriendsInterface.GetFriendAtIndex` returns `string`.

SDK: [EOS_Friends_GetFriendAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-friend-at-index)

Options: `GetFriendAtIndexOptions` ([EOS_Friends_GetFriendAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-friend-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

### get_friends_count

```gdscript
EOS.Friends.FriendsInterface.get_friends_count(options: GetFriendsCountOptions) -> int
```

C#: `Friends.FriendsInterface.GetFriendsCount` returns `long`.

SDK: [EOS_Friends_GetFriendsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-friends-count)

Options: `GetFriendsCountOptions` ([EOS_Friends_GetFriendsCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-friends-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_status

```gdscript
EOS.Friends.FriendsInterface.get_status(options: GetStatusOptions) -> FriendsStatus
```

C#: `Friends.FriendsInterface.GetStatus` returns `long`.

SDK: [EOS_Friends_GetStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-get-status)

Options: `GetStatusOptions` ([EOS_Friends_GetStatusOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-get-status-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String |  |

### query_friends

```gdscript
EOS.Friends.FriendsInterface.query_friends(options: QueryFriendsOptions) -> EOSGRequest
```

C#: `Friends.FriendsInterface.QueryFriends` returns `Request<QueryFriendsResult>`.

SDK: [EOS_Friends_QueryFriends](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-query-friends)

Options: `QueryFriendsOptions` ([EOS_Friends_QueryFriendsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-query-friends-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### reject_invite

```gdscript
EOS.Friends.FriendsInterface.reject_invite(options: RejectInviteOptions) -> EOSGRequest
```

C#: `Friends.FriendsInterface.RejectInvite` returns `Request<RejectInviteResult>`.

SDK: [EOS_Friends_RejectInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-reject-invite)

Options: `RejectInviteOptions` ([EOS_Friends_RejectInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-reject-invite-options))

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

### remove_notify_blocked_users_update

```gdscript
EOS.Friends.FriendsInterface.remove_notify_blocked_users_update(notification_id: int) -> void
```

C#: `Friends.FriendsInterface.RemoveNotifyBlockedUsersUpdate` returns `void`.

SDK: [EOS_Friends_RemoveNotifyBlockedUsersUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-remove-notify-blocked-users-update)

### remove_notify_friends_update

```gdscript
EOS.Friends.FriendsInterface.remove_notify_friends_update(notification_id: int) -> void
```

C#: `Friends.FriendsInterface.RemoveNotifyFriendsUpdate` returns `void`.

SDK: [EOS_Friends_RemoveNotifyFriendsUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-remove-notify-friends-update)

### send_invite

```gdscript
EOS.Friends.FriendsInterface.send_invite(options: SendInviteOptions) -> EOSGRequest
```

C#: `Friends.FriendsInterface.SendInvite` returns `Request<SendInviteResult>`.

SDK: [EOS_Friends_SendInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-send-invite)

Options: `SendInviteOptions` ([EOS_Friends_SendInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-friends-send-invite-options))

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

### friends_interface_blocked_users_update

Signal on [`IEOS`](./ieos.md). C#: event `Friends.FriendsInterface.BlockedUsersUpdate`.

SDK: [EOS_Friends_AddNotifyBlockedUsersUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-add-notify-blocked-users-update)

Subscribed when the platform is created, so connect to it without calling `add_notify_blocked_users_update()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["friends_interface_blocked_users_update"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `blocked` | bool |

### friends_interface_friends_update

Signal on [`IEOS`](./ieos.md). C#: event `Friends.FriendsInterface.FriendsUpdate`.

SDK: [EOS_Friends_AddNotifyFriendsUpdate](https://dev.epicgames.com/docs/api-ref/functions/eos-friends-add-notify-friends-update)

Subscribed when the platform is created, so connect to it without calling `add_notify_friends_update()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["friends_interface_friends_update"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `previous_status` | int |
| `current_status` | int |
