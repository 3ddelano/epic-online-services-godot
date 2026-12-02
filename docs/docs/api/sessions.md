---
title: Sessions
---

# Sessions

GDScript: `EOS.Sessions`. C#: `EOSG.Sessions`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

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

## Functions

### copy_active_session_details

```gdscript
EOS.Sessions.SessionsInterface.copy_active_session_details(options: CopyActiveSessionDetailsOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopyActiveSessionDetails` returns `CopyActiveSessionDetailsResult`.

SDK: [EOS_Sessions_CopyActiveSessionHandle](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-active-session-handle)

Options: `CopyActiveSessionDetailsOptions` ([EOS_Sessions_CopyActiveSessionHandleOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-active-session-handle-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `active_session` | EOSGActiveSession |

### copy_session_details_by_invite_id

```gdscript
EOS.Sessions.SessionsInterface.copy_session_details_by_invite_id(options: CopySessionDetailsByInviteIdOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionDetailsByInviteId` returns `CopySessionDetailsByInviteIdResult`.

SDK: [EOS_Sessions_CopySessionHandleByInviteId](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-by-invite-id)

Options: `CopySessionDetailsByInviteIdOptions` ([EOS_Sessions_CopySessionHandleByInviteIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-by-invite-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `invite_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `session_details` | EOSGSessionDetails |

### copy_session_details_by_ui_event_id

```gdscript
EOS.Sessions.SessionsInterface.copy_session_details_by_ui_event_id(options: CopySessionDetailsByUiEventIdOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionDetailsByUiEventId` returns `CopySessionDetailsByUiEventIdResult`.

SDK: [EOS_Sessions_CopySessionHandleByUiEventId](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-by-ui-event-id)

Options: `CopySessionDetailsByUiEventIdOptions` ([EOS_Sessions_CopySessionHandleByUiEventIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-by-ui-event-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `ui_event_id` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `session_details` | EOSGSessionDetails |

### copy_session_details_for_presence

```gdscript
EOS.Sessions.SessionsInterface.copy_session_details_for_presence(options: CopySessionDetailsForPresenceOptions) -> Dictionary
```

C#: `Sessions.SessionsInterface.CopySessionDetailsForPresence` returns `CopySessionDetailsForPresenceResult`.

SDK: [EOS_Sessions_CopySessionHandleForPresence](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-copy-session-handle-for-presence)

Options: `CopySessionDetailsForPresenceOptions` ([EOS_Sessions_CopySessionHandleForPresenceOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-copy-session-handle-for-presence-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `session_details` | EOSGSessionDetails |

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
| `allowed_platform_ids` | Array |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `session_modification` | EOSGSessionModification |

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
| `result_code` | Result |
| `session_search` | EOSGSessionSearch |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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
| `result_code` | Result |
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
| `session_details` | EOSGSessionDetails |  |
| `presence_enabled` | bool |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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
| `players_to_register` | Array |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `registered_players` | Array |
| `sanctioned_players` | Array |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |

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
| `players_to_unregister` | Array |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `unregistered_players` | Array |

### update_session

```gdscript
EOS.Sessions.SessionsInterface.update_session(options: UpdateSessionOptions) -> EOSGRequest
```

C#: `Sessions.SessionsInterface.UpdateSession` returns `Request<UpdateSessionResult>`.

SDK: [EOS_Sessions_UpdateSession](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-update-session)

Options: `UpdateSessionOptions` ([EOS_Sessions_UpdateSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sessions-update-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_modification` | EOSGSessionModification |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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
| `result_code` | Result |
| `session_modification` | EOSGSessionModification |

## Notifications

### sessions_interface_join_session_accepted_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.JoinSessionAccepted`.

SDK: [EOS_Sessions_AddNotifyJoinSessionAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-join-session-accepted)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |

### sessions_interface_leave_session_requested_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.LeaveSessionRequested`.

SDK: [EOS_Sessions_AddNotifyLeaveSessionRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-leave-session-requested)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `session_name` | String |

### sessions_interface_send_session_native_invite_requested_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.SendSessionNativeInviteRequested`.

SDK: [EOS_Sessions_AddNotifySendSessionNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-send-session-native-invite-requested)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |
| `target_native_account_type` | String |
| `target_user_native_account_id` | String |
| `session_id` | String |

### sessions_interface_session_invite_accepted_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.SessionInviteAccepted`.

SDK: [EOS_Sessions_AddNotifySessionInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-accepted)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `session_id` | String |
| `target_user_id` | String |
| `invite_id` | String |

### sessions_interface_session_invite_received_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.SessionInviteReceived`.

SDK: [EOS_Sessions_AddNotifySessionInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-received)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `invite_id` | String |

### sessions_interface_session_invite_rejected_callback

Signal on `IEOS`. C#: event `Sessions.SessionsInterface.SessionInviteRejected`.

SDK: [EOS_Sessions_AddNotifySessionInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-sessions-add-notify-session-invite-rejected)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `invite_id` | String |
| `target_user_id` | String |
| `session_id` | String |

## EOSGActiveSession

C#: `ActiveSession`. Released with [EOS_ActiveSession_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-release).

| Method | SDK |
| --- | --- |
| `copy_info() -> Dictionary` | [EOS_ActiveSession_CopyInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-copy-info) |
| `get_registered_player_by_index(player_index: int) -> String` | [EOS_ActiveSession_GetRegisteredPlayerByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-get-registered-player-by-index) |
| `get_registered_player_count() -> int` | [EOS_ActiveSession_GetRegisteredPlayerCount](https://dev.epicgames.com/docs/api-ref/functions/eos-active-session-get-registered-player-count) |

## EOSGSessionDetails

C#: `SessionDetails`. Released with [EOS_SessionDetails_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-release).

| Method | SDK |
| --- | --- |
| `copy_info() -> Dictionary` | [EOS_SessionDetails_CopyInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-info) |
| `copy_session_attribute_by_index(attr_index: int) -> Dictionary` | [EOS_SessionDetails_CopySessionAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-session-attribute-by-index) |
| `copy_session_attribute_by_key(attr_key: String) -> Dictionary` | [EOS_SessionDetails_CopySessionAttributeByKey](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-copy-session-attribute-by-key) |
| `get_session_attribute_count() -> int` | [EOS_SessionDetails_GetSessionAttributeCount](https://dev.epicgames.com/docs/api-ref/functions/eos-session-details-get-session-attribute-count) |

## EOSGSessionModification

C#: `SessionModification`. Released with [EOS_SessionModification_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-release).

| Method | SDK |
| --- | --- |
| `add_attribute(key: String, value: Variant, advertisement_type: SessionAttributeAdvertisementType) -> Result` | [EOS_SessionModification_AddAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-add-attribute) |
| `remove_attribute(key: String) -> Result` | [EOS_SessionModification_RemoveAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-remove-attribute) |
| `set_allowed_platform_ids(allowed_platform_ids: Array) -> Result` | [EOS_SessionModification_SetAllowedPlatformIds](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-allowed-platform-ids) |
| `set_bucket_id(bucket_id: String) -> Result` | [EOS_SessionModification_SetBucketId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-bucket-id) |
| `set_host_address(host_address: String) -> Result` | [EOS_SessionModification_SetHostAddress](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-host-address) |
| `set_invites_allowed(invites_allowed: bool) -> Result` | [EOS_SessionModification_SetInvitesAllowed](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-invites-allowed) |
| `set_join_in_progress_allowed(allow_join_in_progress: bool) -> Result` | [EOS_SessionModification_SetJoinInProgressAllowed](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-join-in-progress-allowed) |
| `set_max_players(max_players: int) -> Result` | [EOS_SessionModification_SetMaxPlayers](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-max-players) |
| `set_permission_level(permission_level: OnlineSessionPermissionLevel) -> Result` | [EOS_SessionModification_SetPermissionLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-session-modification-set-permission-level) |

## EOSGSessionSearch

C#: `SessionSearch`. Released with [EOS_SessionSearch_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-release).

| Method | SDK |
| --- | --- |
| `copy_search_result_by_index(session_index: int) -> Dictionary` | [EOS_SessionSearch_CopySearchResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-copy-search-result-by-index) |
| `find(local_user_id: String) -> EOSGRequest` | [EOS_SessionSearch_Find](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-find) |
| `get_search_result_count() -> int` | [EOS_SessionSearch_GetSearchResultCount](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-get-search-result-count) |
| `remove_parameter(key: String, comparison_op: ComparisonOp) -> Result` | [EOS_SessionSearch_RemoveParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-remove-parameter) |
| `set_max_results(max_search_results: int) -> Result` | [EOS_SessionSearch_SetMaxResults](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-max-results) |
| `set_parameter(key: String, value: Variant, comparison_op: ComparisonOp) -> Result` | [EOS_SessionSearch_SetParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-parameter) |
| `set_session_id(session_id: String) -> Result` | [EOS_SessionSearch_SetSessionId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-session-id) |
| `set_target_user_id(target_user_id: String) -> Result` | [EOS_SessionSearch_SetTargetUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-session-search-set-target-user-id) |
