---
title: Lobby
---

# Lobby

GDScript: `EOS.Lobby`. C#: `EOSG.Lobby`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HLobbies](../heos/hlobbies.md). Guide: [Lobbies](../topics/lobbies.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### LobbyAttributeVisibility

SDK: [EOS_ELobbyAttributeVisibility](https://dev.epicgames.com/docs/api-ref/enums/eos-e-lobby-attribute-visibility)

| Name | Value |
| --- | --- |
| `Public` | 0 |
| `Private` | 1 |

### LobbyMemberStatus

SDK: [EOS_ELobbyMemberStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-lobby-member-status)

| Name | Value |
| --- | --- |
| `Joined` | 0 |
| `Left` | 1 |
| `Disconnected` | 2 |
| `Kicked` | 3 |
| `Promoted` | 4 |
| `Closed` | 5 |

### LobbyRTCRoomJoinActionType

SDK: [EOS_ELobbyRTCRoomJoinActionType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-lobby-rtc-room-join-action-type)

| Name | Value |
| --- | --- |
| `AutomaticJoin` | 0 |
| `ManualJoin` | 1 |

### LobbyPermissionLevel

SDK: [EOS_ELobbyPermissionLevel](https://dev.epicgames.com/docs/api-ref/enums/eos-e-lobby-permission-level)

| Name | Value |
| --- | --- |
| `PublicAdvertised` | 0 |
| `JoinViaPresence` | 1 |
| `InviteOnly` | 2 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `SEARCH_BUCKET_ID` | String | `"bucket"` |
| `SEARCH_MINCURRENT_MEMBERS` | String | `"mincurrentmembers"` |
| `SEARCH_MINSLOTSAVAILABLE` | String | `"minslotsavailable"` |

## Functions

### add_notify_join_lobby_accepted

```gdscript
EOS.Lobby.LobbyInterface.add_notify_join_lobby_accepted(options: AddNotifyJoinLobbyAcceptedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyJoinLobbyAccepted` returns `long`.

SDK: [EOS_Lobby_AddNotifyJoinLobbyAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-join-lobby-accepted)

Emits [`lobby_interface_join_lobby_accepted`](#lobby_interface_join_lobby_accepted) on each event until the returned id is passed to [`remove_notify_join_lobby_accepted()`](#remove_notify_join_lobby_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_join_lobby_accepted"`, to [`remove_notify_join_lobby_accepted()`](#remove_notify_join_lobby_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_leave_lobby_requested

```gdscript
EOS.Lobby.LobbyInterface.add_notify_leave_lobby_requested(options: AddNotifyLeaveLobbyRequestedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLeaveLobbyRequested` returns `long`.

SDK: [EOS_Lobby_AddNotifyLeaveLobbyRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-leave-lobby-requested)

Emits [`lobby_interface_leave_lobby_requested`](#lobby_interface_leave_lobby_requested) on each event until the returned id is passed to [`remove_notify_leave_lobby_requested()`](#remove_notify_leave_lobby_requested).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_leave_lobby_requested"`, to [`remove_notify_leave_lobby_requested()`](#remove_notify_leave_lobby_requested). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_invite_accepted

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_invite_accepted(options: AddNotifyLobbyInviteAcceptedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyInviteAccepted` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-accepted)

Emits [`lobby_interface_lobby_invite_accepted`](#lobby_interface_lobby_invite_accepted) on each event until the returned id is passed to [`remove_notify_lobby_invite_accepted()`](#remove_notify_lobby_invite_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_invite_accepted"`, to [`remove_notify_lobby_invite_accepted()`](#remove_notify_lobby_invite_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_invite_received

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_invite_received(options: AddNotifyLobbyInviteReceivedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyInviteReceived` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-received)

An invite sent within about 0.25 s of this user's sign-in is stored but not notified, so call [`query_invites()`](#query_invites) after sign-in.

Emits [`lobby_interface_lobby_invite_received`](#lobby_interface_lobby_invite_received) on each event until the returned id is passed to [`remove_notify_lobby_invite_received()`](#remove_notify_lobby_invite_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_invite_received"`, to [`remove_notify_lobby_invite_received()`](#remove_notify_lobby_invite_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_invite_rejected

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_invite_rejected(options: AddNotifyLobbyInviteRejectedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyInviteRejected` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-rejected)

Emits [`lobby_interface_lobby_invite_rejected`](#lobby_interface_lobby_invite_rejected) on each event until the returned id is passed to [`remove_notify_lobby_invite_rejected()`](#remove_notify_lobby_invite_rejected).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_invite_rejected"`, to [`remove_notify_lobby_invite_rejected()`](#remove_notify_lobby_invite_rejected). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_member_status_received

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_member_status_received(options: AddNotifyLobbyMemberStatusReceivedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyMemberStatusReceived` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyMemberStatusReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-member-status-received)

Emits [`lobby_interface_lobby_member_status_received`](#lobby_interface_lobby_member_status_received) on each event until the returned id is passed to [`remove_notify_lobby_member_status_received()`](#remove_notify_lobby_member_status_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_member_status_received"`, to [`remove_notify_lobby_member_status_received()`](#remove_notify_lobby_member_status_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_member_update_received

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_member_update_received(options: AddNotifyLobbyMemberUpdateReceivedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyMemberUpdateReceived` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyMemberUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-member-update-received)

Emits [`lobby_interface_lobby_member_update_received`](#lobby_interface_lobby_member_update_received) on each event until the returned id is passed to [`remove_notify_lobby_member_update_received()`](#remove_notify_lobby_member_update_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_member_update_received"`, to [`remove_notify_lobby_member_update_received()`](#remove_notify_lobby_member_update_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_lobby_update_received

```gdscript
EOS.Lobby.LobbyInterface.add_notify_lobby_update_received(options: AddNotifyLobbyUpdateReceivedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyLobbyUpdateReceived` returns `long`.

SDK: [EOS_Lobby_AddNotifyLobbyUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-update-received)

Emits [`lobby_interface_lobby_update_received`](#lobby_interface_lobby_update_received) on each event until the returned id is passed to [`remove_notify_lobby_update_received()`](#remove_notify_lobby_update_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_lobby_update_received"`, to [`remove_notify_lobby_update_received()`](#remove_notify_lobby_update_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_rtc_room_connection_changed

```gdscript
EOS.Lobby.LobbyInterface.add_notify_rtc_room_connection_changed(options: AddNotifyRTCRoomConnectionChangedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifyRtcRoomConnectionChanged` returns `long`.

SDK: [EOS_Lobby_AddNotifyRTCRoomConnectionChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-rtc-room-connection-changed)

Emits [`lobby_interface_rtc_room_connection_changed`](#lobby_interface_rtc_room_connection_changed) on each event until the returned id is passed to [`remove_notify_rtc_room_connection_changed()`](#remove_notify_rtc_room_connection_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_rtc_room_connection_changed"`, to [`remove_notify_rtc_room_connection_changed()`](#remove_notify_rtc_room_connection_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_send_lobby_native_invite_requested

```gdscript
EOS.Lobby.LobbyInterface.add_notify_send_lobby_native_invite_requested(options: AddNotifySendLobbyNativeInviteRequestedOptions = new()) -> int
```

C#: `Lobby.LobbyInterface.AddNotifySendLobbyNativeInviteRequested` returns `long`.

SDK: [EOS_Lobby_AddNotifySendLobbyNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-send-lobby-native-invite-requested)

Emits [`lobby_interface_send_lobby_native_invite_requested`](#lobby_interface_send_lobby_native_invite_requested) on each event until the returned id is passed to [`remove_notify_send_lobby_native_invite_requested()`](#remove_notify_send_lobby_native_invite_requested).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"lobby_interface_send_lobby_native_invite_requested"`, to [`remove_notify_send_lobby_native_invite_requested()`](#remove_notify_send_lobby_native_invite_requested). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_lobby_details_handle

```gdscript
EOS.Lobby.LobbyInterface.copy_lobby_details_handle(options: CopyLobbyDetailsHandleOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.CopyLobbyDetailsHandle` returns `CopyLobbyDetailsHandleResult`.

SDK: [EOS_Lobby_CopyLobbyDetailsHandle](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-copy-lobby-details-handle)

Options: `CopyLobbyDetailsHandleOptions` ([EOS_Lobby_CopyLobbyDetailsHandleOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-copy-lobby-details-handle-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details` | [EOSGLobbyDetails](#eosglobbydetails) |

### copy_lobby_details_handle_by_invite_id

```gdscript
EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(options: CopyLobbyDetailsHandleByInviteIdOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.CopyLobbyDetailsHandleByInviteId` returns `CopyLobbyDetailsHandleByInviteIdResult`.

SDK: [EOS_Lobby_CopyLobbyDetailsHandleByInviteId](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-copy-lobby-details-handle-by-invite-id)

Options: `CopyLobbyDetailsHandleByInviteIdOptions` ([EOS_Lobby_CopyLobbyDetailsHandleByInviteIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-copy-lobby-details-handle-by-invite-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `invite_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details` | [EOSGLobbyDetails](#eosglobbydetails) |

### copy_lobby_details_handle_by_ui_event_id

```gdscript
EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_ui_event_id(options: CopyLobbyDetailsHandleByUiEventIdOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.CopyLobbyDetailsHandleByUiEventId` returns `CopyLobbyDetailsHandleByUiEventIdResult`.

SDK: [EOS_Lobby_CopyLobbyDetailsHandleByUiEventId](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-copy-lobby-details-handle-by-ui-event-id)

Options: `CopyLobbyDetailsHandleByUiEventIdOptions` ([EOS_Lobby_CopyLobbyDetailsHandleByUiEventIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-copy-lobby-details-handle-by-ui-event-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `ui_event_id` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details` | [EOSGLobbyDetails](#eosglobbydetails) |

### create_lobby

```gdscript
EOS.Lobby.LobbyInterface.create_lobby(options: CreateLobbyOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.CreateLobby` returns `Request<CreateLobbyResult>`.

SDK: [EOS_Lobby_CreateLobby](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-create-lobby)

Options: `CreateLobbyOptions` ([EOS_Lobby_CreateLobbyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-create-lobby-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `max_lobby_members` | int |  |
| `permission_level` | [LobbyPermissionLevel](#lobbypermissionlevel) |  |
| `presence_enabled` | bool |  |
| `allow_invites` | bool |  |
| `bucket_id` | String |  |
| `disable_host_migration` | bool |  |
| `enable_rtc_room` | bool |  |
| `local_rtc_options` | [Dictionary (EOS_Lobby_LocalRTCOptions)](#eos_lobby_localrtcoptions) | optional |
| `lobby_id` | String | optional |
| `enable_join_by_id` | bool |  |
| `rejoin_after_kick_requires_invite` | bool |  |
| `crossplay_opt_out` | bool |  |
| `rtc_room_join_action_type` | [LobbyRTCRoomJoinActionType](#lobbyrtcroomjoinactiontype) |  |
| `allowed_platform_ids` | PackedInt64Array |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### create_lobby_search

```gdscript
EOS.Lobby.LobbyInterface.create_lobby_search(options: CreateLobbySearchOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.CreateLobbySearch` returns `CreateLobbySearchResult`.

SDK: [EOS_Lobby_CreateLobbySearch](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-create-lobby-search)

Options: `CreateLobbySearchOptions` ([EOS_Lobby_CreateLobbySearchOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-create-lobby-search-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_results` | int | defaults to 10 |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_search` | [EOSGLobbySearch](#eosglobbysearch) |

### destroy_lobby

```gdscript
EOS.Lobby.LobbyInterface.destroy_lobby(options: DestroyLobbyOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.DestroyLobby` returns `Request<DestroyLobbyResult>`.

SDK: [EOS_Lobby_DestroyLobby](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-destroy-lobby)

Options: `DestroyLobbyOptions` ([EOS_Lobby_DestroyLobbyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-destroy-lobby-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### get_all_invite_ids

```gdscript
EOS.Lobby.LobbyInterface.get_all_invite_ids(options: GetAllInviteIdsOptions) -> PackedStringArray
```

C#: `Lobby.LobbyInterface.GetAllInviteIds` returns `string[]`.

SDK: [EOS_Lobby_GetInviteIdByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-get-invite-id-by-index)

Calls `get_invite_count`, then `get_invite_id_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `GetAllInviteIdsOptions` ([EOS_Lobby_GetInviteIdByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-get-invite-id-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_connect_string

```gdscript
EOS.Lobby.LobbyInterface.get_connect_string(options: GetConnectStringOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.GetConnectString` returns `GetConnectStringResult`.

SDK: [EOS_Lobby_GetConnectString](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-get-connect-string)

Options: `GetConnectStringOptions` ([EOS_Lobby_GetConnectStringOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-get-connect-string-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `connect_string` | String |

### get_invite_count

```gdscript
EOS.Lobby.LobbyInterface.get_invite_count(options: GetInviteCountOptions) -> int
```

C#: `Lobby.LobbyInterface.GetInviteCount` returns `long`.

SDK: [EOS_Lobby_GetInviteCount](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-get-invite-count)

Options: `GetInviteCountOptions` ([EOS_Lobby_GetInviteCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-get-invite-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_invite_id_by_index

```gdscript
EOS.Lobby.LobbyInterface.get_invite_id_by_index(options: GetInviteIdByIndexOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.GetInviteIdByIndex` returns `GetInviteIdByIndexResult`.

SDK: [EOS_Lobby_GetInviteIdByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-get-invite-id-by-index)

Options: `GetInviteIdByIndexOptions` ([EOS_Lobby_GetInviteIdByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-get-invite-id-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `invite_id` | String |

### get_rtc_room_name

```gdscript
EOS.Lobby.LobbyInterface.get_rtc_room_name(options: GetRTCRoomNameOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.GetRtcRoomName` returns `GetRtcRoomNameResult`.

SDK: [EOS_Lobby_GetRTCRoomName](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-get-rtc-room-name)

Options: `GetRTCRoomNameOptions` ([EOS_Lobby_GetRTCRoomNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-get-rtc-room-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `rtc_room_name` | String |

### hard_mute_member

```gdscript
EOS.Lobby.LobbyInterface.hard_mute_member(options: HardMuteMemberOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.HardMuteMember` returns `Request<HardMuteMemberResult>`.

SDK: [EOS_Lobby_HardMuteMember](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-hard-mute-member)

Options: `HardMuteMemberOptions` ([EOS_Lobby_HardMuteMemberOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-hard-mute-member-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `target_user_id` | String |  |
| `hard_mute` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |
| `target_user_id` | String |

### is_rtc_room_connected

```gdscript
EOS.Lobby.LobbyInterface.is_rtc_room_connected(options: IsRTCRoomConnectedOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.IsRtcRoomConnected` returns `IsRtcRoomConnectedResult`.

SDK: [EOS_Lobby_IsRTCRoomConnected](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-is-rtc-room-connected)

Options: `IsRTCRoomConnectedOptions` ([EOS_Lobby_IsRTCRoomConnectedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-is-rtc-room-connected-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `is_connected` | bool |

### join_lobby

```gdscript
EOS.Lobby.LobbyInterface.join_lobby(options: JoinLobbyOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.JoinLobby` returns `Request<JoinLobbyResult>`.

SDK: [EOS_Lobby_JoinLobby](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-join-lobby)

Options: `JoinLobbyOptions` ([EOS_Lobby_JoinLobbyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-join-lobby-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_details` | [EOSGLobbyDetails](#eosglobbydetails) |  |
| `presence_enabled` | bool |  |
| `local_rtc_options` | [Dictionary (EOS_Lobby_LocalRTCOptions)](#eos_lobby_localrtcoptions) | optional |
| `crossplay_opt_out` | bool |  |
| `rtc_room_join_action_type` | [LobbyRTCRoomJoinActionType](#lobbyrtcroomjoinactiontype) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### join_lobby_by_id

```gdscript
EOS.Lobby.LobbyInterface.join_lobby_by_id(options: JoinLobbyByIdOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.JoinLobbyById` returns `Request<JoinLobbyByIdResult>`.

SDK: [EOS_Lobby_JoinLobbyById](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-join-lobby-by-id)

Options: `JoinLobbyByIdOptions` ([EOS_Lobby_JoinLobbyByIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-join-lobby-by-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `presence_enabled` | bool |  |
| `local_rtc_options` | [Dictionary (EOS_Lobby_LocalRTCOptions)](#eos_lobby_localrtcoptions) | optional |
| `crossplay_opt_out` | bool |  |
| `rtc_room_join_action_type` | [LobbyRTCRoomJoinActionType](#lobbyrtcroomjoinactiontype) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### join_rtc_room

```gdscript
EOS.Lobby.LobbyInterface.join_rtc_room(options: JoinRTCRoomOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.JoinRtcRoom` returns `Request<JoinRtcRoomResult>`.

SDK: [EOS_Lobby_JoinRTCRoom](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-join-rtc-room)

Options: `JoinRTCRoomOptions` ([EOS_Lobby_JoinRTCRoomOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-join-rtc-room-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `local_rtc_options` | [Dictionary (EOS_Lobby_LocalRTCOptions)](#eos_lobby_localrtcoptions) | optional |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### kick_member

```gdscript
EOS.Lobby.LobbyInterface.kick_member(options: KickMemberOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.KickMember` returns `Request<KickMemberResult>`.

SDK: [EOS_Lobby_KickMember](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-kick-member)

Options: `KickMemberOptions` ([EOS_Lobby_KickMemberOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-kick-member-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### leave_lobby

```gdscript
EOS.Lobby.LobbyInterface.leave_lobby(options: LeaveLobbyOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.LeaveLobby` returns `Request<LeaveLobbyResult>`.

SDK: [EOS_Lobby_LeaveLobby](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-leave-lobby)

Options: `LeaveLobbyOptions` ([EOS_Lobby_LeaveLobbyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-leave-lobby-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### leave_rtc_room

```gdscript
EOS.Lobby.LobbyInterface.leave_rtc_room(options: LeaveRTCRoomOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.LeaveRtcRoom` returns `Request<LeaveRtcRoomResult>`.

SDK: [EOS_Lobby_LeaveRTCRoom](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-leave-rtc-room)

Options: `LeaveRTCRoomOptions` ([EOS_Lobby_LeaveRTCRoomOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-leave-rtc-room-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### parse_connect_string

```gdscript
EOS.Lobby.LobbyInterface.parse_connect_string(options: ParseConnectStringOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.ParseConnectString` returns `ParseConnectStringResult`.

SDK: [EOS_Lobby_ParseConnectString](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-parse-connect-string)

Options: `ParseConnectStringOptions` ([EOS_Lobby_ParseConnectStringOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-parse-connect-string-options))

| Field | Type | Notes |
| --- | --- | --- |
| `connect_string` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### promote_member

```gdscript
EOS.Lobby.LobbyInterface.promote_member(options: PromoteMemberOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.PromoteMember` returns `Request<PromoteMemberResult>`.

SDK: [EOS_Lobby_PromoteMember](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-promote-member)

Options: `PromoteMemberOptions` ([EOS_Lobby_PromoteMemberOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-promote-member-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### query_invites

```gdscript
EOS.Lobby.LobbyInterface.query_invites(options: QueryInvitesOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.QueryInvites` returns `Request<QueryInvitesResult>`.

SDK: [EOS_Lobby_QueryInvites](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-query-invites)

Call after sign-in: invites sent before it or within about 0.25 s of it are stored without emitting [`lobby_interface_lobby_invite_received`](#lobby_interface_lobby_invite_received).

Options: `QueryInvitesOptions` ([EOS_Lobby_QueryInvitesOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-query-invites-options))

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
EOS.Lobby.LobbyInterface.reject_invite(options: RejectInviteOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.RejectInvite` returns `Request<RejectInviteResult>`.

SDK: [EOS_Lobby_RejectInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-reject-invite)

Options: `RejectInviteOptions` ([EOS_Lobby_RejectInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-reject-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `invite_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `invite_id` | String |

### remove_notify_join_lobby_accepted

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_join_lobby_accepted(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyJoinLobbyAccepted` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyJoinLobbyAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-join-lobby-accepted)

### remove_notify_leave_lobby_requested

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_leave_lobby_requested(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLeaveLobbyRequested` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLeaveLobbyRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-leave-lobby-requested)

### remove_notify_lobby_invite_accepted

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_invite_accepted(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyInviteAccepted` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-invite-accepted)

### remove_notify_lobby_invite_received

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_invite_received(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyInviteReceived` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-invite-received)

### remove_notify_lobby_invite_rejected

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_invite_rejected(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyInviteRejected` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-invite-rejected)

### remove_notify_lobby_member_status_received

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_member_status_received(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyMemberStatusReceived` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyMemberStatusReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-member-status-received)

### remove_notify_lobby_member_update_received

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_member_update_received(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyMemberUpdateReceived` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyMemberUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-member-update-received)

### remove_notify_lobby_update_received

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_lobby_update_received(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyLobbyUpdateReceived` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyLobbyUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-lobby-update-received)

### remove_notify_rtc_room_connection_changed

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_rtc_room_connection_changed(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifyRtcRoomConnectionChanged` returns `void`.

SDK: [EOS_Lobby_RemoveNotifyRTCRoomConnectionChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-rtc-room-connection-changed)

### remove_notify_send_lobby_native_invite_requested

```gdscript
EOS.Lobby.LobbyInterface.remove_notify_send_lobby_native_invite_requested(notification_id: int) -> void
```

C#: `Lobby.LobbyInterface.RemoveNotifySendLobbyNativeInviteRequested` returns `void`.

SDK: [EOS_Lobby_RemoveNotifySendLobbyNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-remove-notify-send-lobby-native-invite-requested)

### send_invite

```gdscript
EOS.Lobby.LobbyInterface.send_invite(options: SendInviteOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.SendInvite` returns `Request<SendInviteResult>`.

SDK: [EOS_Lobby_SendInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-send-invite)

Options: `SendInviteOptions` ([EOS_Lobby_SendInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-send-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |
| `target_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### update_lobby

```gdscript
EOS.Lobby.LobbyInterface.update_lobby(options: UpdateLobbyOptions) -> EOSGRequest
```

C#: `Lobby.LobbyInterface.UpdateLobby` returns `Request<UpdateLobbyResult>`.

SDK: [EOS_Lobby_UpdateLobby](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-update-lobby)

Options: `UpdateLobbyOptions` ([EOS_Lobby_UpdateLobbyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-update-lobby-options))

| Field | Type | Notes |
| --- | --- | --- |
| `lobby_modification` | [EOSGLobbyModification](#eosglobbymodification) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_id` | String |

### update_lobby_modification

```gdscript
EOS.Lobby.LobbyInterface.update_lobby_modification(options: UpdateLobbyModificationOptions) -> Dictionary
```

C#: `Lobby.LobbyInterface.UpdateLobbyModification` returns `UpdateLobbyModificationResult`.

SDK: [EOS_Lobby_UpdateLobbyModification](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-update-lobby-modification)

Options: `UpdateLobbyModificationOptions` ([EOS_Lobby_UpdateLobbyModificationOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-update-lobby-modification-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `lobby_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_modification` | [EOSGLobbyModification](#eosglobbymodification) |

## Notifications

### lobby_interface_join_lobby_accepted

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.JoinLobbyAccepted`.

SDK: [EOS_Lobby_AddNotifyJoinLobbyAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-join-lobby-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_join_lobby_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_join_lobby_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |

### lobby_interface_leave_lobby_requested

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LeaveLobbyRequested`.

SDK: [EOS_Lobby_AddNotifyLeaveLobbyRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-leave-lobby-requested)

Subscribed when the platform is created, so connect to it without calling `add_notify_leave_lobby_requested()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_leave_lobby_requested"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `lobby_id` | String |

### lobby_interface_lobby_invite_accepted

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyInviteAccepted`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_invite_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_invite_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `invite_id` | String |
| `target_user_id` | String |
| `lobby_id` | String |

### lobby_interface_lobby_invite_received

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyInviteReceived`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-received)

An invite sent within about 0.25 s of this user's sign-in is stored but not notified, so call [`query_invites()`](#query_invites) after sign-in.

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_invite_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_invite_received"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `invite_id` | String |
| `target_user_id` | String |

### lobby_interface_lobby_invite_rejected

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyInviteRejected`.

SDK: [EOS_Lobby_AddNotifyLobbyInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-invite-rejected)

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_invite_rejected()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_invite_rejected"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `invite_id` | String |
| `target_user_id` | String |
| `lobby_id` | String |

### lobby_interface_lobby_member_status_received

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyMemberStatusReceived`.

SDK: [EOS_Lobby_AddNotifyLobbyMemberStatusReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-member-status-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_member_status_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_member_status_received"]`.

| Key | Type |
| --- | --- |
| `lobby_id` | String |
| `target_user_id` | String |
| `current_status` | int |

### lobby_interface_lobby_member_update_received

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyMemberUpdateReceived`.

SDK: [EOS_Lobby_AddNotifyLobbyMemberUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-member-update-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_member_update_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_member_update_received"]`.

| Key | Type |
| --- | --- |
| `lobby_id` | String |
| `target_user_id` | String |

### lobby_interface_lobby_update_received

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.LobbyUpdateReceived`.

SDK: [EOS_Lobby_AddNotifyLobbyUpdateReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-lobby-update-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_lobby_update_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_lobby_update_received"]`.

| Key | Type |
| --- | --- |
| `lobby_id` | String |

### lobby_interface_rtc_room_connection_changed

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.RtcRoomConnectionChanged`.

SDK: [EOS_Lobby_AddNotifyRTCRoomConnectionChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-rtc-room-connection-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_rtc_room_connection_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_rtc_room_connection_changed"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `lobby_id` | String |
| `is_connected` | bool |
| `disconnect_reason` | [Result](./enums.md#result) |

### lobby_interface_send_lobby_native_invite_requested

Signal on [`IEOS`](./ieos.md). C#: event `Lobby.LobbyInterface.SendLobbyNativeInviteRequested`.

SDK: [EOS_Lobby_AddNotifySendLobbyNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-add-notify-send-lobby-native-invite-requested)

Subscribed when the platform is created, so connect to it without calling `add_notify_send_lobby_native_invite_requested()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["lobby_interface_send_lobby_native_invite_requested"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |
| `target_native_account_type` | String |
| `target_user_native_account_id` | String |
| `lobby_id` | String |

## EOSGLobbyDetails

C#: `LobbyDetails`. Released with [EOS_LobbyDetails_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-release).

### EOSGLobbyDetails.copy_all_attributes

```gdscript
copy_all_attributes(options: EOS.Lobby.LobbyDetailsCopyAllAttributesOptions = null) -> Array[Dictionary]
```

C#: `LobbyDetails.CopyAllAttributes` returns `Attribute[]`.

SDK: [EOS_LobbyDetails_CopyAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-attribute-by-index)

Calls `EOSGLobbyDetails.get_attribute_count`, then `EOSGLobbyDetails.copy_attribute_by_index` for each index, and returns every item, each a [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute). An item the SDK fails to copy is left out with a warning.

### EOSGLobbyDetails.copy_all_member_attributes

```gdscript
copy_all_member_attributes(options: EOS.Lobby.LobbyDetailsCopyAllMemberAttributesOptions) -> Array[Dictionary]
```

C#: `LobbyDetails.CopyAllMemberAttributes` returns `Attribute[]`.

SDK: [EOS_LobbyDetails_CopyMemberAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-member-attribute-by-index)

Calls `EOSGLobbyDetails.get_member_attribute_count`, then `EOSGLobbyDetails.copy_member_attribute_by_index` for each index, and returns every item, each a [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute). An item the SDK fails to copy is left out with a warning.

Options: `LobbyDetailsCopyAllMemberAttributesOptions` ([EOS_LobbyDetails_CopyMemberAttributeByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-member-attribute-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |

### EOSGLobbyDetails.copy_attribute_by_index

```gdscript
copy_attribute_by_index(options: EOS.Lobby.LobbyDetailsCopyAttributeByIndexOptions) -> Dictionary
```

C#: `LobbyDetails.CopyAttributeByIndex` returns `LobbyDetailsCopyAttributeByIndexResult`.

SDK: [EOS_LobbyDetails_CopyAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-attribute-by-index)

Options: `LobbyDetailsCopyAttributeByIndexOptions` ([EOS_LobbyDetails_CopyAttributeByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-attribute-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `attr_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `attribute` | [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute) |

### EOSGLobbyDetails.copy_attribute_by_key

```gdscript
copy_attribute_by_key(options: EOS.Lobby.LobbyDetailsCopyAttributeByKeyOptions) -> Dictionary
```

C#: `LobbyDetails.CopyAttributeByKey` returns `LobbyDetailsCopyAttributeByKeyResult`.

SDK: [EOS_LobbyDetails_CopyAttributeByKey](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-attribute-by-key)

Options: `LobbyDetailsCopyAttributeByKeyOptions` ([EOS_LobbyDetails_CopyAttributeByKeyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-attribute-by-key-options))

| Field | Type | Notes |
| --- | --- | --- |
| `attr_key` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `attribute` | [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute) |

### EOSGLobbyDetails.copy_info

```gdscript
copy_info(options: EOS.Lobby.LobbyDetailsCopyInfoOptions = null) -> Dictionary
```

C#: `LobbyDetails.CopyInfo` returns `LobbyDetailsCopyInfoResult`.

SDK: [EOS_LobbyDetails_CopyInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-info)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details_info` | [Dictionary (EOS_LobbyDetails_Info)](#eos_lobbydetails_info) |

### EOSGLobbyDetails.copy_member_attribute_by_index

```gdscript
copy_member_attribute_by_index(options: EOS.Lobby.LobbyDetailsCopyMemberAttributeByIndexOptions) -> Dictionary
```

C#: `LobbyDetails.CopyMemberAttributeByIndex` returns `LobbyDetailsCopyMemberAttributeByIndexResult`.

SDK: [EOS_LobbyDetails_CopyMemberAttributeByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-member-attribute-by-index)

Options: `LobbyDetailsCopyMemberAttributeByIndexOptions` ([EOS_LobbyDetails_CopyMemberAttributeByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-member-attribute-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |
| `attr_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `attribute` | [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute) |

### EOSGLobbyDetails.copy_member_attribute_by_key

```gdscript
copy_member_attribute_by_key(options: EOS.Lobby.LobbyDetailsCopyMemberAttributeByKeyOptions) -> Dictionary
```

C#: `LobbyDetails.CopyMemberAttributeByKey` returns `LobbyDetailsCopyMemberAttributeByKeyResult`.

SDK: [EOS_LobbyDetails_CopyMemberAttributeByKey](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-member-attribute-by-key)

Options: `LobbyDetailsCopyMemberAttributeByKeyOptions` ([EOS_LobbyDetails_CopyMemberAttributeByKeyOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-member-attribute-by-key-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |
| `attr_key` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `attribute` | [Dictionary (EOS_Lobby_Attribute)](#eos_lobby_attribute) |

### EOSGLobbyDetails.copy_member_info

```gdscript
copy_member_info(options: EOS.Lobby.LobbyDetailsCopyMemberInfoOptions) -> Dictionary
```

C#: `LobbyDetails.CopyMemberInfo` returns `LobbyDetailsCopyMemberInfoResult`.

SDK: [EOS_LobbyDetails_CopyMemberInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-copy-member-info)

Options: `LobbyDetailsCopyMemberInfoOptions` ([EOS_LobbyDetails_CopyMemberInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-copy-member-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details_member_info` | [Dictionary (EOS_LobbyDetails_MemberInfo)](#eos_lobbydetails_memberinfo) |

### EOSGLobbyDetails.get_all_members

```gdscript
get_all_members(options: EOS.Lobby.LobbyDetailsGetAllMembersOptions = null) -> PackedStringArray
```

C#: `LobbyDetails.GetAllMembers` returns `string[]`.

SDK: [EOS_LobbyDetails_GetMemberByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-member-by-index)

Calls `EOSGLobbyDetails.get_member_count`, then `EOSGLobbyDetails.get_member_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

### EOSGLobbyDetails.get_attribute_count

```gdscript
get_attribute_count(options: EOS.Lobby.LobbyDetailsGetAttributeCountOptions = null) -> int
```

C#: `LobbyDetails.GetAttributeCount` returns `long`.

SDK: [EOS_LobbyDetails_GetAttributeCount](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-attribute-count)

### EOSGLobbyDetails.get_lobby_owner

```gdscript
get_lobby_owner(options: EOS.Lobby.LobbyDetailsGetLobbyOwnerOptions = null) -> String
```

C#: `LobbyDetails.GetLobbyOwner` returns `string`.

SDK: [EOS_LobbyDetails_GetLobbyOwner](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-lobby-owner)

### EOSGLobbyDetails.get_member_attribute_count

```gdscript
get_member_attribute_count(options: EOS.Lobby.LobbyDetailsGetMemberAttributeCountOptions) -> int
```

C#: `LobbyDetails.GetMemberAttributeCount` returns `long`.

SDK: [EOS_LobbyDetails_GetMemberAttributeCount](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-member-attribute-count)

Options: `LobbyDetailsGetMemberAttributeCountOptions` ([EOS_LobbyDetails_GetMemberAttributeCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-get-member-attribute-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |

### EOSGLobbyDetails.get_member_by_index

```gdscript
get_member_by_index(options: EOS.Lobby.LobbyDetailsGetMemberByIndexOptions) -> String
```

C#: `LobbyDetails.GetMemberByIndex` returns `string`.

SDK: [EOS_LobbyDetails_GetMemberByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-member-by-index)

Options: `LobbyDetailsGetMemberByIndexOptions` ([EOS_LobbyDetails_GetMemberByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-get-member-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `member_index` | int |  |

### EOSGLobbyDetails.get_member_count

```gdscript
get_member_count(options: EOS.Lobby.LobbyDetailsGetMemberCountOptions = null) -> int
```

C#: `LobbyDetails.GetMemberCount` returns `long`.

SDK: [EOS_LobbyDetails_GetMemberCount](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-details-get-member-count)

## EOSGLobbyModification

C#: `LobbyModification`. Released with [EOS_LobbyModification_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-release).

### EOSGLobbyModification.add_attribute

```gdscript
add_attribute(options: EOS.Lobby.LobbyModificationAddAttributeOptions) -> Result
```

C#: `LobbyModification.AddAttribute` returns `Result`.

SDK: [EOS_LobbyModification_AddAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-add-attribute)

Options: `LobbyModificationAddAttributeOptions` ([EOS_LobbyModification_AddAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-add-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `visibility` | [LobbyAttributeVisibility](#lobbyattributevisibility) |  |

### EOSGLobbyModification.add_member_attribute

```gdscript
add_member_attribute(options: EOS.Lobby.LobbyModificationAddMemberAttributeOptions) -> Result
```

C#: `LobbyModification.AddMemberAttribute` returns `Result`.

SDK: [EOS_LobbyModification_AddMemberAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-add-member-attribute)

Options: `LobbyModificationAddMemberAttributeOptions` ([EOS_LobbyModification_AddMemberAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-add-member-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `visibility` | [LobbyAttributeVisibility](#lobbyattributevisibility) |  |

### EOSGLobbyModification.remove_attribute

```gdscript
remove_attribute(options: EOS.Lobby.LobbyModificationRemoveAttributeOptions) -> Result
```

C#: `LobbyModification.RemoveAttribute` returns `Result`.

SDK: [EOS_LobbyModification_RemoveAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-remove-attribute)

Options: `LobbyModificationRemoveAttributeOptions` ([EOS_LobbyModification_RemoveAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-remove-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |

### EOSGLobbyModification.remove_member_attribute

```gdscript
remove_member_attribute(options: EOS.Lobby.LobbyModificationRemoveMemberAttributeOptions) -> Result
```

C#: `LobbyModification.RemoveMemberAttribute` returns `Result`.

SDK: [EOS_LobbyModification_RemoveMemberAttribute](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-remove-member-attribute)

Options: `LobbyModificationRemoveMemberAttributeOptions` ([EOS_LobbyModification_RemoveMemberAttributeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-remove-member-attribute-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |

### EOSGLobbyModification.set_allowed_platform_ids

```gdscript
set_allowed_platform_ids(options: EOS.Lobby.LobbyModificationSetAllowedPlatformIdsOptions) -> Result
```

C#: `LobbyModification.SetAllowedPlatformIds` returns `Result`.

SDK: [EOS_LobbyModification_SetAllowedPlatformIds](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-set-allowed-platform-ids)

Options: `LobbyModificationSetAllowedPlatformIdsOptions` ([EOS_LobbyModification_SetAllowedPlatformIdsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-set-allowed-platform-ids-options))

| Field | Type | Notes |
| --- | --- | --- |
| `allowed_platform_ids` | PackedInt64Array |  |

### EOSGLobbyModification.set_bucket_id

```gdscript
set_bucket_id(options: EOS.Lobby.LobbyModificationSetBucketIdOptions) -> Result
```

C#: `LobbyModification.SetBucketId` returns `Result`.

SDK: [EOS_LobbyModification_SetBucketId](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-set-bucket-id)

Options: `LobbyModificationSetBucketIdOptions` ([EOS_LobbyModification_SetBucketIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-set-bucket-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `bucket_id` | String |  |

### EOSGLobbyModification.set_invites_allowed

```gdscript
set_invites_allowed(options: EOS.Lobby.LobbyModificationSetInvitesAllowedOptions) -> Result
```

C#: `LobbyModification.SetInvitesAllowed` returns `Result`.

SDK: [EOS_LobbyModification_SetInvitesAllowed](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-set-invites-allowed)

Options: `LobbyModificationSetInvitesAllowedOptions` ([EOS_LobbyModification_SetInvitesAllowedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-set-invites-allowed-options))

| Field | Type | Notes |
| --- | --- | --- |
| `invites_allowed` | bool |  |

### EOSGLobbyModification.set_max_members

```gdscript
set_max_members(options: EOS.Lobby.LobbyModificationSetMaxMembersOptions) -> Result
```

C#: `LobbyModification.SetMaxMembers` returns `Result`.

SDK: [EOS_LobbyModification_SetMaxMembers](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-set-max-members)

Options: `LobbyModificationSetMaxMembersOptions` ([EOS_LobbyModification_SetMaxMembersOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-set-max-members-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_members` | int |  |

### EOSGLobbyModification.set_permission_level

```gdscript
set_permission_level(options: EOS.Lobby.LobbyModificationSetPermissionLevelOptions) -> Result
```

C#: `LobbyModification.SetPermissionLevel` returns `Result`.

SDK: [EOS_LobbyModification_SetPermissionLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-modification-set-permission-level)

Options: `LobbyModificationSetPermissionLevelOptions` ([EOS_LobbyModification_SetPermissionLevelOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-modification-set-permission-level-options))

| Field | Type | Notes |
| --- | --- | --- |
| `permission_level` | [LobbyPermissionLevel](#lobbypermissionlevel) |  |

## EOSGLobbySearch

C#: `LobbySearch`. Released with [EOS_LobbySearch_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-release).

### EOSGLobbySearch.copy_all_search_results

```gdscript
copy_all_search_results(options: EOS.Lobby.LobbySearchCopyAllSearchResultsOptions = null) -> Array[EOSGLobbyDetails]
```

C#: `LobbySearch.CopyAllSearchResults` returns `LobbyDetails[]`.

SDK: [EOS_LobbySearch_CopySearchResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-copy-search-result-by-index)

Calls `EOSGLobbySearch.get_search_result_count`, then `EOSGLobbySearch.copy_search_result_by_index` for each index, and returns every item, each a [EOSGLobbyDetails](#eosglobbydetails). An item the SDK fails to copy is left out with a warning.

### EOSGLobbySearch.copy_search_result_by_index

```gdscript
copy_search_result_by_index(options: EOS.Lobby.LobbySearchCopySearchResultByIndexOptions) -> Dictionary
```

C#: `LobbySearch.CopySearchResultByIndex` returns `LobbySearchCopySearchResultByIndexResult`.

SDK: [EOS_LobbySearch_CopySearchResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-copy-search-result-by-index)

Options: `LobbySearchCopySearchResultByIndexOptions` ([EOS_LobbySearch_CopySearchResultByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-copy-search-result-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `lobby_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `lobby_details` | [EOSGLobbyDetails](#eosglobbydetails) |

### EOSGLobbySearch.find

```gdscript
find(options: EOS.Lobby.LobbySearchFindOptions) -> EOSGRequest
```

C#: `LobbySearch.Find` returns `Request<LobbySearchFindResult>`.

SDK: [EOS_LobbySearch_Find](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-find)

Options: `LobbySearchFindOptions` ([EOS_LobbySearch_FindOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-find-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### EOSGLobbySearch.get_search_result_count

```gdscript
get_search_result_count(options: EOS.Lobby.LobbySearchGetSearchResultCountOptions = null) -> int
```

C#: `LobbySearch.GetSearchResultCount` returns `long`.

SDK: [EOS_LobbySearch_GetSearchResultCount](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-get-search-result-count)

### EOSGLobbySearch.remove_parameter

```gdscript
remove_parameter(options: EOS.Lobby.LobbySearchRemoveParameterOptions) -> Result
```

C#: `LobbySearch.RemoveParameter` returns `Result`.

SDK: [EOS_LobbySearch_RemoveParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-remove-parameter)

Options: `LobbySearchRemoveParameterOptions` ([EOS_LobbySearch_RemoveParameterOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-remove-parameter-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `comparison_op` | [ComparisonOp](./enums.md#comparisonop) |  |

### EOSGLobbySearch.set_lobby_id

```gdscript
set_lobby_id(options: EOS.Lobby.LobbySearchSetLobbyIdOptions) -> Result
```

C#: `LobbySearch.SetLobbyId` returns `Result`.

SDK: [EOS_LobbySearch_SetLobbyId](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-set-lobby-id)

Options: `LobbySearchSetLobbyIdOptions` ([EOS_LobbySearch_SetLobbyIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-set-lobby-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `lobby_id` | String |  |

### EOSGLobbySearch.set_max_results

```gdscript
set_max_results(options: EOS.Lobby.LobbySearchSetMaxResultsOptions) -> Result
```

C#: `LobbySearch.SetMaxResults` returns `Result`.

SDK: [EOS_LobbySearch_SetMaxResults](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-set-max-results)

Options: `LobbySearchSetMaxResultsOptions` ([EOS_LobbySearch_SetMaxResultsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-set-max-results-options))

| Field | Type | Notes |
| --- | --- | --- |
| `max_results` | int |  |

### EOSGLobbySearch.set_parameter

```gdscript
set_parameter(options: EOS.Lobby.LobbySearchSetParameterOptions) -> Result
```

C#: `LobbySearch.SetParameter` returns `Result`.

SDK: [EOS_LobbySearch_SetParameter](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-set-parameter)

Options: `LobbySearchSetParameterOptions` ([EOS_LobbySearch_SetParameterOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-set-parameter-options))

| Field | Type | Notes |
| --- | --- | --- |
| `key` | String |  |
| `value` | Variant | matching `value_type` |
| `value_type` | [AttributeType](./enums.md#attributetype) |  |
| `comparison_op` | [ComparisonOp](./enums.md#comparisonop) |  |

### EOSGLobbySearch.set_target_user_id

```gdscript
set_target_user_id(options: EOS.Lobby.LobbySearchSetTargetUserIdOptions) -> Result
```

C#: `LobbySearch.SetTargetUserId` returns `Result`.

SDK: [EOS_LobbySearch_SetTargetUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-search-set-target-user-id)

Options: `LobbySearchSetTargetUserIdOptions` ([EOS_LobbySearch_SetTargetUserIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-search-set-target-user-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_LobbyDetails_Info

SDK: [EOS_LobbyDetails_Info](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-info)

| Key | Type |
| --- | --- |
| `lobby_id` | String |
| `lobby_owner_user_id` | String |
| `permission_level` | [LobbyPermissionLevel](#lobbypermissionlevel) |
| `available_slots` | int |
| `max_members` | int |
| `allow_invites` | bool |
| `bucket_id` | String |
| `allow_host_migration` | bool |
| `rtc_room_enabled` | bool |
| `allow_join_by_id` | bool |
| `rejoin_after_kick_requires_invite` | bool |
| `presence_enabled` | bool |
| `allowed_platform_ids` | Array of int |

### EOS_LobbyDetails_MemberInfo

SDK: [EOS_LobbyDetails_MemberInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-details-member-info)

| Key | Type |
| --- | --- |
| `user_id` | String |
| `platform` | [OnlinePlatformType](./enums.md#onlineplatformtype) |
| `allows_crossplay` | bool |

### EOS_Lobby_Attribute

SDK: [EOS_Lobby_Attribute](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-attribute)

| Key | Type |
| --- | --- |
| `data` | [Dictionary (EOS_Lobby_AttributeData)](#eos_lobby_attributedata) |
| `visibility` | [LobbyAttributeVisibility](#lobbyattributevisibility) |

### EOS_Lobby_AttributeData

SDK: [EOS_Lobby_AttributeData](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-attribute-data)

| Key | Type |
| --- | --- |
| `key` | String |
| `value` | Variant |

### EOS_Lobby_LocalRTCOptions

SDK: [EOS_Lobby_LocalRTCOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-local-rtc-options)

| Key | Type |
| --- | --- |
| `flags` | int |
| `use_manual_audio_input` | bool |
| `use_manual_audio_output` | bool |
| `local_audio_device_input_starts_muted` | bool |
