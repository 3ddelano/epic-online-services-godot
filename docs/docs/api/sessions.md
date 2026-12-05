---
title: Sessions
---

# Sessions

GDScript: `EOS.Sessions`. C#: `EOSG.Sessions`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HSessions](../heos/hsessions.md). Guide: [Sessions](../topics/sessions.md), [Dedicated servers](../topics/dedicated-servers.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### OnlineSessionPermissionLevel

SDK: [EOS_EOnlineSessionPermissionLevel](https://dev.epicgames.com/docs/api-ref/enums/eos-e-online-session-permission-level)

| Name | Value |
| --- | --- |
| `PublicAdvertised` | 0 |
| `JoinViaPresence` | 1 |
| `InviteOnly` | 2 |

### OnlineSessionState

SDK: [EOS_EOnlineSessionState](https://dev.epicgames.com/docs/api-ref/enums/eos-e-online-session-state)

| Name | Value |
| --- | --- |
| `NoSession` | 0 |
| `Creating` | 1 |
| `Pending` | 2 |
| `Starting` | 3 |
| `InProgress` | 4 |
| `Ending` | 5 |
| `Ended` | 6 |
| `Destroying` | 7 |

### SessionAttributeAdvertisementType

SDK: [EOS_ESessionAttributeAdvertisementType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-session-attribute-advertisement-type)

| Name | Value |
| --- | --- |
| `DontAdvertise` | 0 |
| `Advertise` | 1 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `SEARCH_BUCKET_ID` | String | `"bucket"` |
| `SEARCH_EMPTY_SERVERS_ONLY` | String | `"emptyonly"` |
| `SEARCH_NONEMPTY_SERVERS_ONLY` | String | `"nonemptyonly"` |
| `SEARCH_MINSLOTSAVAILABLE` | String | `"minslotsavailable"` |

## Functions

### add_notify_join_session_accepted

```gdscript
EOS.Sessions.SessionsInterface.add_notify_join_session_accepted(options: AddNotifyJoinSessionAcceptedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifyJoinSessionAccepted` returns `long`.

SDK: [EOS_Sessions_AddNotifyJoinSessionAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-join-session-accepted)

Emits [`sessions_interface_join_session_accepted`](#sessions_interface_join_session_accepted) on each event until the returned id is passed to [`remove_notify_join_session_accepted()`](#remove_notify_join_session_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_join_session_accepted"`, to [`remove_notify_join_session_accepted()`](#remove_notify_join_session_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_leave_session_requested

```gdscript
EOS.Sessions.SessionsInterface.add_notify_leave_session_requested(options: AddNotifyLeaveSessionRequestedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifyLeaveSessionRequested` returns `long`.

SDK: [EOS_Sessions_AddNotifyLeaveSessionRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-leave-session-requested)

Emits [`sessions_interface_leave_session_requested`](#sessions_interface_leave_session_requested) on each event until the returned id is passed to [`remove_notify_leave_session_requested()`](#remove_notify_leave_session_requested).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_leave_session_requested"`, to [`remove_notify_leave_session_requested()`](#remove_notify_leave_session_requested). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_send_session_native_invite_requested

```gdscript
EOS.Sessions.SessionsInterface.add_notify_send_session_native_invite_requested(options: AddNotifySendSessionNativeInviteRequestedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifySendSessionNativeInviteRequested` returns `long`.

SDK: [EOS_Sessions_AddNotifySendSessionNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-send-session-native-invite-requested)

Emits [`sessions_interface_send_session_native_invite_requested`](#sessions_interface_send_session_native_invite_requested) on each event until the returned id is passed to [`remove_notify_send_session_native_invite_requested()`](#remove_notify_send_session_native_invite_requested).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_send_session_native_invite_requested"`, to [`remove_notify_send_session_native_invite_requested()`](#remove_notify_send_session_native_invite_requested). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_session_invite_accepted

```gdscript
EOS.Sessions.SessionsInterface.add_notify_session_invite_accepted(options: AddNotifySessionInviteAcceptedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifySessionInviteAccepted` returns `long`.

SDK: [EOS_Sessions_AddNotifySessionInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-accepted)

Emits [`sessions_interface_session_invite_accepted`](#sessions_interface_session_invite_accepted) on each event until the returned id is passed to [`remove_notify_session_invite_accepted()`](#remove_notify_session_invite_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_session_invite_accepted"`, to [`remove_notify_session_invite_accepted()`](#remove_notify_session_invite_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_session_invite_received

```gdscript
EOS.Sessions.SessionsInterface.add_notify_session_invite_received(options: AddNotifySessionInviteReceivedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifySessionInviteReceived` returns `long`.

SDK: [EOS_Sessions_AddNotifySessionInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-received)

Emits [`sessions_interface_session_invite_received`](#sessions_interface_session_invite_received) on each event until the returned id is passed to [`remove_notify_session_invite_received()`](#remove_notify_session_invite_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_session_invite_received"`, to [`remove_notify_session_invite_received()`](#remove_notify_session_invite_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_session_invite_rejected

```gdscript
EOS.Sessions.SessionsInterface.add_notify_session_invite_rejected(options: AddNotifySessionInviteRejectedOptions = new()) -> int
```

C#: `Sessions.SessionsInterface.AddNotifySessionInviteRejected` returns `long`.

SDK: [EOS_Sessions_AddNotifySessionInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-rejected)

Emits [`sessions_interface_session_invite_rejected`](#sessions_interface_session_invite_rejected) on each event until the returned id is passed to [`remove_notify_session_invite_rejected()`](#remove_notify_session_invite_rejected).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"sessions_interface_session_invite_rejected"`, to [`remove_notify_session_invite_rejected()`](#remove_notify_session_invite_rejected). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_active_session_handle

```gdscript
EOS.Sessions.SessionsInterface.copy_active_session_handle(options: CopyActiveSessionHandleOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopyActiveSessionHandle` returns `CopyActiveSessionHandleResult`.

SDK: [EOS_Sessions_CopyActiveSessionHandle](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-active-session-handle)

Options: `CopyActiveSessionHandleOptions` ([EOS_Sessions_CopyActiveSessionHandleOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-active-session-handle-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `active_session` | [EOSGActiveSession](#eosgactivesession) |

### copy_session_handle_by_invite_id

```gdscript
EOS.Sessions.SessionsInterface.copy_session_handle_by_invite_id(options: CopySessionHandleByInviteIdOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionHandleByInviteId` returns `CopySessionHandleByInviteIdResult`.

SDK: [EOS_Sessions_CopySessionHandleByInviteId](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-by-invite-id)

Options: `CopySessionHandleByInviteIdOptions` ([EOS_Sessions_CopySessionHandleByInviteIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-by-invite-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `invite_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_details` | [EOSGSessionDetails](#eosgsessiondetails) |

### copy_session_handle_by_ui_event_id

```gdscript
EOS.Sessions.SessionsInterface.copy_session_handle_by_ui_event_id(options: CopySessionHandleByUiEventIdOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionHandleByUiEventId` returns `CopySessionHandleByUiEventIdResult`.

SDK: [EOS_Sessions_CopySessionHandleByUiEventId](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-by-ui-event-id)

Options: `CopySessionHandleByUiEventIdOptions` ([EOS_Sessions_CopySessionHandleByUiEventIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-by-ui-event-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `ui_event_id` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_details` | [EOSGSessionDetails](#eosgsessiondetails) |

### copy_session_handle_for_presence

```gdscript
EOS.Sessions.SessionsInterface.copy_session_handle_for_presence(options: CopySessionHandleForPresenceOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionHandleForPresence` returns `CopySessionHandleForPresenceResult`.

SDK: [EOS_Sessions_CopySessionHandleForPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-for-presence)

Options: `CopySessionHandleForPresenceOptions` ([EOS_Sessions_CopySessionHandleForPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-for-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_details` | [EOSGSessionDetails](#eosgsessiondetails) |

### create_session_modification

```gdscript
EOS.Sessions.SessionsInterface.create_session_modification(options: CreateSessionModificationOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CreateSessionModification` returns `CreateSessionModificationResult`.

SDK: [EOS_Sessions_CreateSessionModification](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-create-session-modification)

Options: `CreateSessionModificationOptions` ([EOS_Sessions_CreateSessionModificationOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-create-session-modification-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user, optional |
| `session_name` | String |  |
| `bucket_id` | String |  |
| `max_players` | int |  |
| `presence_enabled` | bool |  |
| `session_id` | String | optional |
| `sanctions_enabled` | bool |  |
| `allowed_platform_ids` | PackedInt64Array |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_modification` | [EOSGSessionModification](#eosgsessionmodification) |

### create_session_search

```gdscript
EOS.Sessions.SessionsInterface.create_session_search(options: CreateSessionSearchOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CreateSessionSearch` returns `CreateSessionSearchResult`.

SDK: [EOS_Sessions_CreateSessionSearch](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-create-session-search)

Options: `CreateSessionSearchOptions` ([EOS_Sessions_CreateSessionSearchOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-create-session-search-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_search_results` | int | defaults to 10 |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_search` | [EOSGSessionSearch](#eosgsessionsearch) |

### destroy_session

```gdscript
EOS.Sessions.SessionsInterface.destroy_session(options: DestroySessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.DestroySession` returns `Request<DestroySessionResult>`.

SDK: [EOS_Sessions_DestroySession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-destroy-session)

Options: `DestroySessionOptions` ([EOS_Sessions_DestroySessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-destroy-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### dump_session_state

```gdscript
EOS.Sessions.SessionsInterface.dump_session_state(options: DumpSessionStateOptions) -> Result
```

C#: `Sessions.SessionsInterface.DumpSessionState` returns `Result`.

SDK: [EOS_Sessions_DumpSessionState](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-dump-session-state)

Options: `DumpSessionStateOptions` ([EOS_Sessions_DumpSessionStateOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-dump-session-state-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

### end_session

```gdscript
EOS.Sessions.SessionsInterface.end_session(options: EndSessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.EndSession` returns `Request<EndSessionResult>`.

SDK: [EOS_Sessions_EndSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-end-session)

Options: `EndSessionOptions` ([EOS_Sessions_EndSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-end-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### get_all_invite_ids

```gdscript
EOS.Sessions.SessionsInterface.get_all_invite_ids(options: GetAllInviteIdsOptions) -> PackedStringArray
```

C#: `Sessions.SessionsInterface.GetAllInviteIds` returns `string[]`.

SDK: [EOS_Sessions_GetInviteIdByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-get-invite-id-by-index)

Calls `get_invite_count`, then `get_invite_id_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `GetAllInviteIdsOptions` ([EOS_Sessions_GetInviteIdByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-get-invite-id-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_invite_count

```gdscript
EOS.Sessions.SessionsInterface.get_invite_count(options: GetInviteCountOptions) -> int
```

C#: `Sessions.SessionsInterface.GetInviteCount` returns `long`.

SDK: [EOS_Sessions_GetInviteCount](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-get-invite-count)

Options: `GetInviteCountOptions` ([EOS_Sessions_GetInviteCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-get-invite-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_invite_id_by_index

```gdscript
EOS.Sessions.SessionsInterface.get_invite_id_by_index(options: GetInviteIdByIndexOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.GetInviteIdByIndex` returns `GetInviteIdByIndexResult`.

SDK: [EOS_Sessions_GetInviteIdByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-get-invite-id-by-index)

Options: `GetInviteIdByIndexOptions` ([EOS_Sessions_GetInviteIdByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-get-invite-id-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `invite_id` | String |

### is_user_in_session

```gdscript
EOS.Sessions.SessionsInterface.is_user_in_session(options: IsUserInSessionOptions) -> Result
```

C#: `Sessions.SessionsInterface.IsUserInSession` returns `Result`.

SDK: [EOS_Sessions_IsUserInSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-is-user-in-session)

Options: `IsUserInSessionOptions` ([EOS_Sessions_IsUserInSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-is-user-in-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |
| `target_user_id` | String | defaults to the local user |

### join_session

```gdscript
EOS.Sessions.SessionsInterface.join_session(options: JoinSessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.JoinSession` returns `Request<JoinSessionResult>`.

SDK: [EOS_Sessions_JoinSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-join-session)

Options: `JoinSessionOptions` ([EOS_Sessions_JoinSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-join-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `session_name` | String |  |
| `session_details` | [EOSGSessionDetails](#eosgsessiondetails) |  |
| `presence_enabled` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### query_invites

```gdscript
EOS.Sessions.SessionsInterface.query_invites(options: QueryInvitesOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.QueryInvites` returns `Request<QueryInvitesResult>`.

SDK: [EOS_Sessions_QueryInvites](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-query-invites)

Options: `QueryInvitesOptions` ([EOS_Sessions_QueryInvitesOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-query-invites-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### register_players

```gdscript
EOS.Sessions.SessionsInterface.register_players(options: RegisterPlayersOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.RegisterPlayers` returns `Request<RegisterPlayersResult>`.

SDK: [EOS_Sessions_RegisterPlayers](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-register-players)

Options: `RegisterPlayersOptions` ([EOS_Sessions_RegisterPlayersOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-register-players-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |
| `players_to_register` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `registered_players` | Array of String |
| `sanctioned_players` | Array of String |

### reject_invite

```gdscript
EOS.Sessions.SessionsInterface.reject_invite(options: RejectInviteOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.RejectInvite` returns `Request<RejectInviteResult>`.

SDK: [EOS_Sessions_RejectInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-reject-invite)

Options: `RejectInviteOptions` ([EOS_Sessions_RejectInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-reject-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `invite_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### remove_notify_join_session_accepted

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_join_session_accepted(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifyJoinSessionAccepted` returns `void`.

SDK: [EOS_Sessions_RemoveNotifyJoinSessionAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-join-session-accepted)

### remove_notify_leave_session_requested

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_leave_session_requested(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifyLeaveSessionRequested` returns `void`.

SDK: [EOS_Sessions_RemoveNotifyLeaveSessionRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-leave-session-requested)

### remove_notify_send_session_native_invite_requested

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_send_session_native_invite_requested(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifySendSessionNativeInviteRequested` returns `void`.

SDK: [EOS_Sessions_RemoveNotifySendSessionNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-send-session-native-invite-requested)

### remove_notify_session_invite_accepted

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_session_invite_accepted(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifySessionInviteAccepted` returns `void`.

SDK: [EOS_Sessions_RemoveNotifySessionInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-session-invite-accepted)

### remove_notify_session_invite_received

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_session_invite_received(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifySessionInviteReceived` returns `void`.

SDK: [EOS_Sessions_RemoveNotifySessionInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-session-invite-received)

### remove_notify_session_invite_rejected

```gdscript
EOS.Sessions.SessionsInterface.remove_notify_session_invite_rejected(notification_id: int) -> void
```

C#: `Sessions.SessionsInterface.RemoveNotifySessionInviteRejected` returns `void`.

SDK: [EOS_Sessions_RemoveNotifySessionInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-remove-notify-session-invite-rejected)

### send_invite

```gdscript
EOS.Sessions.SessionsInterface.send_invite(options: SendInviteOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.SendInvite` returns `Request<SendInviteResult>`.

SDK: [EOS_Sessions_SendInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-send-invite)

Options: `SendInviteOptions` ([EOS_Sessions_SendInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-send-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `session_name` | String |  |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### start_session

```gdscript
EOS.Sessions.SessionsInterface.start_session(options: StartSessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.StartSession` returns `Request<StartSessionResult>`.

SDK: [EOS_Sessions_StartSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-start-session)

Options: `StartSessionOptions` ([EOS_Sessions_StartSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-start-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### unregister_players

```gdscript
EOS.Sessions.SessionsInterface.unregister_players(options: UnregisterPlayersOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.UnregisterPlayers` returns `Request<UnregisterPlayersResult>`.

SDK: [EOS_Sessions_UnregisterPlayers](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-unregister-players)

Options: `UnregisterPlayersOptions` ([EOS_Sessions_UnregisterPlayersOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-unregister-players-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |
| `players_to_unregister` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `unregistered_players` | Array of String |

### update_session

```gdscript
EOS.Sessions.SessionsInterface.update_session(options: UpdateSessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.UpdateSession` returns `Request<UpdateSessionResult>`.

SDK: [EOS_Sessions_UpdateSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-update-session)

Options: `UpdateSessionOptions` ([EOS_Sessions_UpdateSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-update-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_modification` | [EOSGSessionModification](#eosgsessionmodification) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_name` | String |
| `session_id` | String |

### update_session_modification

```gdscript
EOS.Sessions.SessionsInterface.update_session_modification(options: UpdateSessionModificationOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.UpdateSessionModification` returns `UpdateSessionModificationResult`.

SDK: [EOS_Sessions_UpdateSessionModification](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-update-session-modification)

Options: `UpdateSessionModificationOptions` ([EOS_Sessions_UpdateSessionModificationOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-update-session-modification-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_modification` | [EOSGSessionModification](#eosgsessionmodification) |

## Notifications

### sessions_interface_join_session_accepted

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.JoinSessionAccepted`.

SDK: [EOS_Sessions_AddNotifyJoinSessionAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-join-session-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_join_session_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_join_session_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |

### sessions_interface_leave_session_requested

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.LeaveSessionRequested`.

SDK: [EOS_Sessions_AddNotifyLeaveSessionRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-leave-session-requested)

Subscribed when the platform is created, so connect to it without calling `add_notify_leave_session_requested()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_leave_session_requested"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `session_name` | String |

### sessions_interface_send_session_native_invite_requested

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.SendSessionNativeInviteRequested`.

SDK: [EOS_Sessions_AddNotifySendSessionNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-send-session-native-invite-requested)

Subscribed when the platform is created, so connect to it without calling `add_notify_send_session_native_invite_requested()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_send_session_native_invite_requested"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |
| `target_native_account_type` | String |
| `target_user_native_account_id` | String |
| `session_id` | String |

### sessions_interface_session_invite_accepted

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.SessionInviteAccepted`.

SDK: [EOS_Sessions_AddNotifySessionInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_session_invite_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_session_invite_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `session_id` | String |
| `target_user_id` | String |
| `invite_id` | String |

### sessions_interface_session_invite_received

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.SessionInviteReceived`.

SDK: [EOS_Sessions_AddNotifySessionInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_session_invite_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_session_invite_received"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `invite_id` | String |

### sessions_interface_session_invite_rejected

Signal on [`IEOS`](./ieos.md). C#: event `Sessions.SessionsInterface.SessionInviteRejected`.

SDK: [EOS_Sessions_AddNotifySessionInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-rejected)

Subscribed when the platform is created, so connect to it without calling `add_notify_session_invite_rejected()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["sessions_interface_session_invite_rejected"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `invite_id` | String |
| `target_user_id` | String |
| `session_id` | String |

## EOSGActiveSession

C#: `ActiveSession`. Released with [EOS_ActiveSession_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-release).

### EOSGActiveSession.copy_info

```gdscript
copy_info(options: EOS.Sessions.ActiveSessionCopyInfoOptions = null) -> Dictionary
```

C#: `ActiveSession.CopyInfo` returns `ActiveSessionCopyInfoResult`.

SDK: [EOS_ActiveSession_CopyInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-copy-info)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `active_session_info` | [Dictionary (EOS_ActiveSession_Info)](#eos_activesession_info) |

### EOSGActiveSession.get_all_registered_players

```gdscript
get_all_registered_players(options: EOS.Sessions.ActiveSessionGetAllRegisteredPlayersOptions = null) -> PackedStringArray
```

C#: `ActiveSession.GetAllRegisteredPlayers` returns `string[]`.

SDK: [EOS_ActiveSession_GetRegisteredPlayerByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-get-registered-player-by-index)

Calls `EOSGActiveSession.get_registered_player_count`, then `EOSGActiveSession.get_registered_player_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

### EOSGActiveSession.get_registered_player_by_index

```gdscript
get_registered_player_by_index(options: EOS.Sessions.ActiveSessionGetRegisteredPlayerByIndexOptions) -> String
```

C#: `ActiveSession.GetRegisteredPlayerByIndex` returns `string`.

SDK: [EOS_ActiveSession_GetRegisteredPlayerByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-get-registered-player-by-index)

Options: `ActiveSessionGetRegisteredPlayerByIndexOptions` ([EOS_ActiveSession_GetRegisteredPlayerByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-active-session-get-registered-player-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `player_index` | int |  |

### EOSGActiveSession.get_registered_player_count

```gdscript
get_registered_player_count(options: EOS.Sessions.ActiveSessionGetRegisteredPlayerCountOptions = null) -> int
```

C#: `ActiveSession.GetRegisteredPlayerCount` returns `long`.

SDK: [EOS_ActiveSession_GetRegisteredPlayerCount](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-get-registered-player-count)

## EOSGSessionDetails

C#: `SessionDetails`. Released with [EOS_SessionDetails_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-release).

### EOSGSessionDetails.copy_all_session_attributes

```gdscript
copy_all_session_attributes(options: EOS.Sessions.SessionDetailsCopyAllSessionAttributesOptions = null) -> Array[Dictionary]
```

C#: `SessionDetails.CopyAllSessionAttributes` returns `SessionDetailsAttribute[]`.

SDK: [EOS_SessionDetails_CopySessionAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-session-attribute-by-index)

Calls `EOSGSessionDetails.get_session_attribute_count`, then `EOSGSessionDetails.copy_session_attribute_by_index` for each index, and returns every item, each a [Dictionary (EOS_SessionDetails_Attribute)](#eos_sessiondetails_attribute). An item the SDK fails to copy is left out with a warning.

### EOSGSessionDetails.copy_info

```gdscript
copy_info(options: EOS.Sessions.SessionDetailsCopyInfoOptions = null) -> Dictionary
```

C#: `SessionDetails.CopyInfo` returns `SessionDetailsCopyInfoResult`.

SDK: [EOS_SessionDetails_CopyInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-info)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_info` | [Dictionary (EOS_SessionDetails_Info)](#eos_sessiondetails_info) |

### EOSGSessionDetails.copy_session_attribute_by_index

```gdscript
copy_session_attribute_by_index(options: EOS.Sessions.SessionDetailsCopySessionAttributeByIndexOptions) -> Dictionary
```

C#: `SessionDetails.CopySessionAttributeByIndex` returns `SessionDetailsCopySessionAttributeByIndexResult`.

SDK: [EOS_SessionDetails_CopySessionAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-session-attribute-by-index)

Options: `SessionDetailsCopySessionAttributeByIndexOptions` ([EOS_SessionDetails_CopySessionAttributeByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-details-copy-session-attribute-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `attr_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_attribute` | [Dictionary (EOS_SessionDetails_Attribute)](#eos_sessiondetails_attribute) |

### EOSGSessionDetails.copy_session_attribute_by_key

```gdscript
copy_session_attribute_by_key(options: EOS.Sessions.SessionDetailsCopySessionAttributeByKeyOptions) -> Dictionary
```

C#: `SessionDetails.CopySessionAttributeByKey` returns `SessionDetailsCopySessionAttributeByKeyResult`.

SDK: [EOS_SessionDetails_CopySessionAttributeByKey](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-session-attribute-by-key)

Options: `SessionDetailsCopySessionAttributeByKeyOptions` ([EOS_SessionDetails_CopySessionAttributeByKeyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-details-copy-session-attribute-by-key-options))

| Field | Type | Notes |
| --- | --- | --- |
| `attr_key` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_attribute` | [Dictionary (EOS_SessionDetails_Attribute)](#eos_sessiondetails_attribute) |

### EOSGSessionDetails.get_session_attribute_count

```gdscript
get_session_attribute_count(options: EOS.Sessions.SessionDetailsGetSessionAttributeCountOptions = null) -> int
```

C#: `SessionDetails.GetSessionAttributeCount` returns `long`.

SDK: [EOS_SessionDetails_GetSessionAttributeCount](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-get-session-attribute-count)

## EOSGSessionModification

C#: `SessionModification`. Released with [EOS_SessionModification_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-release).

### EOSGSessionModification.add_attribute

```gdscript
add_attribute(options: EOS.Sessions.SessionModificationAddAttributeOptions) -> Result
```

C#: `SessionModification.AddAttribute` returns `Result`.

SDK: [EOS_SessionModification_AddAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-add-attribute)

Options: `SessionModificationAddAttributeOptions` ([EOS_SessionModification_AddAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-add-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `advertisement_type` | [SessionAttributeAdvertisementType](#sessionattributeadvertisementtype) |  |

### EOSGSessionModification.remove_attribute

```gdscript
remove_attribute(options: EOS.Sessions.SessionModificationRemoveAttributeOptions) -> Result
```

C#: `SessionModification.RemoveAttribute` returns `Result`.

SDK: [EOS_SessionModification_RemoveAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-remove-attribute)

Options: `SessionModificationRemoveAttributeOptions` ([EOS_SessionModification_RemoveAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-remove-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |

### EOSGSessionModification.set_allowed_platform_ids

```gdscript
set_allowed_platform_ids(options: EOS.Sessions.SessionModificationSetAllowedPlatformIdsOptions) -> Result
```

C#: `SessionModification.SetAllowedPlatformIds` returns `Result`.

SDK: [EOS_SessionModification_SetAllowedPlatformIds](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-allowed-platform-ids)

Options: `SessionModificationSetAllowedPlatformIdsOptions` ([EOS_SessionModification_SetAllowedPlatformIdsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-allowed-platform-ids-options))

| Field | Type | Notes |
| --- | --- | --- |
| `allowed_platform_ids` | PackedInt64Array |  |

### EOSGSessionModification.set_bucket_id

```gdscript
set_bucket_id(options: EOS.Sessions.SessionModificationSetBucketIdOptions) -> Result
```

C#: `SessionModification.SetBucketId` returns `Result`.

SDK: [EOS_SessionModification_SetBucketId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-bucket-id)

Options: `SessionModificationSetBucketIdOptions` ([EOS_SessionModification_SetBucketIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-bucket-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `bucket_id` | String |  |

### EOSGSessionModification.set_host_address

```gdscript
set_host_address(options: EOS.Sessions.SessionModificationSetHostAddressOptions) -> Result
```

C#: `SessionModification.SetHostAddress` returns `Result`.

SDK: [EOS_SessionModification_SetHostAddress](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-host-address)

Options: `SessionModificationSetHostAddressOptions` ([EOS_SessionModification_SetHostAddressOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-host-address-options))

| Field | Type | Notes |
| --- | --- | --- |
| `host_address` | String |  |

### EOSGSessionModification.set_invites_allowed

```gdscript
set_invites_allowed(options: EOS.Sessions.SessionModificationSetInvitesAllowedOptions) -> Result
```

C#: `SessionModification.SetInvitesAllowed` returns `Result`.

SDK: [EOS_SessionModification_SetInvitesAllowed](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-invites-allowed)

Options: `SessionModificationSetInvitesAllowedOptions` ([EOS_SessionModification_SetInvitesAllowedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-invites-allowed-options))

| Field | Type | Notes |
| --- | --- | --- |
| `invites_allowed` | bool |  |

### EOSGSessionModification.set_join_in_progress_allowed

```gdscript
set_join_in_progress_allowed(options: EOS.Sessions.SessionModificationSetJoinInProgressAllowedOptions) -> Result
```

C#: `SessionModification.SetJoinInProgressAllowed` returns `Result`.

SDK: [EOS_SessionModification_SetJoinInProgressAllowed](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-join-in-progress-allowed)

Options: `SessionModificationSetJoinInProgressAllowedOptions` ([EOS_SessionModification_SetJoinInProgressAllowedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-join-in-progress-allowed-options))

| Field | Type | Notes |
| --- | --- | --- |
| `allow_join_in_progress` | bool |  |

### EOSGSessionModification.set_max_players

```gdscript
set_max_players(options: EOS.Sessions.SessionModificationSetMaxPlayersOptions) -> Result
```

C#: `SessionModification.SetMaxPlayers` returns `Result`.

SDK: [EOS_SessionModification_SetMaxPlayers](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-max-players)

Options: `SessionModificationSetMaxPlayersOptions` ([EOS_SessionModification_SetMaxPlayersOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-max-players-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_players` | int |  |

### EOSGSessionModification.set_permission_level

```gdscript
set_permission_level(options: EOS.Sessions.SessionModificationSetPermissionLevelOptions) -> Result
```

C#: `SessionModification.SetPermissionLevel` returns `Result`.

SDK: [EOS_SessionModification_SetPermissionLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-permission-level)

Options: `SessionModificationSetPermissionLevelOptions` ([EOS_SessionModification_SetPermissionLevelOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-modification-set-permission-level-options))

| Field | Type | Notes |
| --- | --- | --- |
| `permission_level` | [OnlineSessionPermissionLevel](#onlinesessionpermissionlevel) |  |

## EOSGSessionSearch

C#: `SessionSearch`. Released with [EOS_SessionSearch_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-release).

### EOSGSessionSearch.copy_all_search_results

```gdscript
copy_all_search_results(options: EOS.Sessions.SessionSearchCopyAllSearchResultsOptions = null) -> Array[EOSGSessionDetails]
```

C#: `SessionSearch.CopyAllSearchResults` returns `SessionDetails[]`.

SDK: [EOS_SessionSearch_CopySearchResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-copy-search-result-by-index)

Calls `EOSGSessionSearch.get_search_result_count`, then `EOSGSessionSearch.copy_search_result_by_index` for each index, and returns every item, each a [EOSGSessionDetails](#eosgsessiondetails). An item the SDK fails to copy is left out with a warning.

### EOSGSessionSearch.copy_search_result_by_index

```gdscript
copy_search_result_by_index(options: EOS.Sessions.SessionSearchCopySearchResultByIndexOptions) -> Dictionary
```

C#: `SessionSearch.CopySearchResultByIndex` returns `SessionSearchCopySearchResultByIndexResult`.

SDK: [EOS_SessionSearch_CopySearchResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-copy-search-result-by-index)

Options: `SessionSearchCopySearchResultByIndexOptions` ([EOS_SessionSearch_CopySearchResultByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-copy-search-result-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `session_details` | [EOSGSessionDetails](#eosgsessiondetails) |

### EOSGSessionSearch.find

```gdscript
find(options: EOS.Sessions.SessionSearchFindOptions) -> EOSGRequest
```

C#: `SessionSearch.Find` returns `Request<SessionSearchFindResult>`.

SDK: [EOS_SessionSearch_Find](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-find)

Options: `SessionSearchFindOptions` ([EOS_SessionSearch_FindOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-find-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### EOSGSessionSearch.get_search_result_count

```gdscript
get_search_result_count(options: EOS.Sessions.SessionSearchGetSearchResultCountOptions = null) -> int
```

C#: `SessionSearch.GetSearchResultCount` returns `long`.

SDK: [EOS_SessionSearch_GetSearchResultCount](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-get-search-result-count)

### EOSGSessionSearch.remove_parameter

```gdscript
remove_parameter(options: EOS.Sessions.SessionSearchRemoveParameterOptions) -> Result
```

C#: `SessionSearch.RemoveParameter` returns `Result`.

SDK: [EOS_SessionSearch_RemoveParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-remove-parameter)

Options: `SessionSearchRemoveParameterOptions` ([EOS_SessionSearch_RemoveParameterOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-remove-parameter-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `comparison_op` | [ComparisonOp](./enums.md#comparisonop) |  |

### EOSGSessionSearch.set_max_results

```gdscript
set_max_results(options: EOS.Sessions.SessionSearchSetMaxResultsOptions) -> Result
```

C#: `SessionSearch.SetMaxResults` returns `Result`.

SDK: [EOS_SessionSearch_SetMaxResults](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-max-results)

Options: `SessionSearchSetMaxResultsOptions` ([EOS_SessionSearch_SetMaxResultsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-set-max-results-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_search_results` | int |  |

### EOSGSessionSearch.set_parameter

```gdscript
set_parameter(options: EOS.Sessions.SessionSearchSetParameterOptions) -> Result
```

C#: `SessionSearch.SetParameter` returns `Result`.

SDK: [EOS_SessionSearch_SetParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-parameter)

Options: `SessionSearchSetParameterOptions` ([EOS_SessionSearch_SetParameterOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-set-parameter-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `comparison_op` | [ComparisonOp](./enums.md#comparisonop) |  |

### EOSGSessionSearch.set_session_id

```gdscript
set_session_id(options: EOS.Sessions.SessionSearchSetSessionIdOptions) -> Result
```

C#: `SessionSearch.SetSessionId` returns `Result`.

SDK: [EOS_SessionSearch_SetSessionId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-session-id)

Options: `SessionSearchSetSessionIdOptions` ([EOS_SessionSearch_SetSessionIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-set-session-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_id` | String |  |

### EOSGSessionSearch.set_target_user_id

```gdscript
set_target_user_id(options: EOS.Sessions.SessionSearchSetTargetUserIdOptions) -> Result
```

C#: `SessionSearch.SetTargetUserId` returns `Result`.

SDK: [EOS_SessionSearch_SetTargetUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-target-user-id)

Options: `SessionSearchSetTargetUserIdOptions` ([EOS_SessionSearch_SetTargetUserIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-session-search-set-target-user-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_ActiveSession_Info

SDK: [EOS_ActiveSession_Info](https://dev.epicgames.com/docs/api-ref/structs/eos-active-session-info)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `session_name` | String |
| `state` | [OnlineSessionState](#onlinesessionstate) |
| `session_details` | [Dictionary (EOS_SessionDetails_Info)](#eos_sessiondetails_info) |

### EOS_SessionDetails_Attribute

SDK: [EOS_SessionDetails_Attribute](https://dev.epicgames.com/docs/api-ref/structs/eos-session-details-attribute)

| Key | Type |
| --- | --- |
| `data` | [Dictionary (EOS_Sessions_AttributeData)](#eos_sessions_attributedata) |
| `advertisement_type` | [SessionAttributeAdvertisementType](#sessionattributeadvertisementtype) |

### EOS_SessionDetails_Info

SDK: [EOS_SessionDetails_Info](https://dev.epicgames.com/docs/api-ref/structs/eos-session-details-info)

| Key | Type |
| --- | --- |
| `session_id` | String |
| `host_address` | String |
| `num_open_public_connections` | int |
| `settings` | [Dictionary (EOS_SessionDetails_Settings)](#eos_sessiondetails_settings) |
| `owner_user_id` | String |
| `owner_server_client_id` | String |

### EOS_SessionDetails_Settings

SDK: [EOS_SessionDetails_Settings](https://dev.epicgames.com/docs/api-ref/structs/eos-session-details-settings)

| Key | Type |
| --- | --- |
| `bucket_id` | String |
| `num_public_connections` | int |
| `allow_join_in_progress` | bool |
| `permission_level` | [OnlineSessionPermissionLevel](#onlinesessionpermissionlevel) |
| `invites_allowed` | bool |
| `sanctions_enabled` | bool |
| `allowed_platform_ids` | Array of int |

### EOS_Sessions_AttributeData

SDK: [EOS_Sessions_AttributeData](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-attribute-data)

| Key | Type |
| --- | --- |
| `key` | String |
| `value` | Variant |
