---
title: CustomInvites
---

# CustomInvites

GDScript: `EOS.CustomInvites`. C#: `EOSG.CustomInvites`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Custom invites](../topics/low-level-features.md#custom-invites).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### RequestToJoinResponse

SDK: [EOS_ERequestToJoinResponse](https://dev.epicgames.com/docs/api-ref/enums/eos-e-request-to-join-response)

| Name | Value |
| --- | --- |
| `Accepted` | 0 |
| `Rejected` | 1 |

## Functions

### accept_request_to_join

```gdscript
EOS.CustomInvites.CustomInvitesInterface.accept_request_to_join(options: AcceptRequestToJoinOptions) -> EOSGRequest
```

C#: `CustomInvites.CustomInvitesInterface.AcceptRequestToJoin` returns `Request<AcceptRequestToJoinResult>`.

SDK: [EOS_CustomInvites_AcceptRequestToJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-accept-request-to-join)

Options: `AcceptRequestToJoinOptions` ([EOS_CustomInvites_AcceptRequestToJoinOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-accept-request-to-join-options))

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

### add_notify_custom_invite_accepted

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_custom_invite_accepted(options: AddNotifyCustomInviteAcceptedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyCustomInviteAccepted` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-accepted)

Emits [`custom_invites_interface_custom_invite_accepted`](#custom_invites_interface_custom_invite_accepted) on each event until the returned id is passed to [`remove_notify_custom_invite_accepted()`](#remove_notify_custom_invite_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_custom_invite_accepted"`, to [`remove_notify_custom_invite_accepted()`](#remove_notify_custom_invite_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_custom_invite_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_custom_invite_received(options: AddNotifyCustomInviteReceivedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyCustomInviteReceived` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-received)

Emits [`custom_invites_interface_custom_invite_received`](#custom_invites_interface_custom_invite_received) on each event until the returned id is passed to [`remove_notify_custom_invite_received()`](#remove_notify_custom_invite_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_custom_invite_received"`, to [`remove_notify_custom_invite_received()`](#remove_notify_custom_invite_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_custom_invite_rejected

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_custom_invite_rejected(options: AddNotifyCustomInviteRejectedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyCustomInviteRejected` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-rejected)

Emits [`custom_invites_interface_custom_invite_rejected`](#custom_invites_interface_custom_invite_rejected) on each event until the returned id is passed to [`remove_notify_custom_invite_rejected()`](#remove_notify_custom_invite_rejected).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_custom_invite_rejected"`, to [`remove_notify_custom_invite_rejected()`](#remove_notify_custom_invite_rejected). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_request_to_join_accepted

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_request_to_join_accepted(options: AddNotifyRequestToJoinAcceptedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyRequestToJoinAccepted` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-accepted)

Emits [`custom_invites_interface_request_to_join_accepted`](#custom_invites_interface_request_to_join_accepted) on each event until the returned id is passed to [`remove_notify_request_to_join_accepted()`](#remove_notify_request_to_join_accepted).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_request_to_join_accepted"`, to [`remove_notify_request_to_join_accepted()`](#remove_notify_request_to_join_accepted). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_request_to_join_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_request_to_join_received(options: AddNotifyRequestToJoinReceivedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyRequestToJoinReceived` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-received)

Emits [`custom_invites_interface_request_to_join_received`](#custom_invites_interface_request_to_join_received) on each event until the returned id is passed to [`remove_notify_request_to_join_received()`](#remove_notify_request_to_join_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_request_to_join_received"`, to [`remove_notify_request_to_join_received()`](#remove_notify_request_to_join_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_request_to_join_rejected

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_request_to_join_rejected(options: AddNotifyRequestToJoinRejectedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyRequestToJoinRejected` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-rejected)

Emits [`custom_invites_interface_request_to_join_rejected`](#custom_invites_interface_request_to_join_rejected) on each event until the returned id is passed to [`remove_notify_request_to_join_rejected()`](#remove_notify_request_to_join_rejected).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_request_to_join_rejected"`, to [`remove_notify_request_to_join_rejected()`](#remove_notify_request_to_join_rejected). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_request_to_join_response_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_request_to_join_response_received(options: AddNotifyRequestToJoinResponseReceivedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifyRequestToJoinResponseReceived` returns `long`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinResponseReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-response-received)

Emits [`custom_invites_interface_request_to_join_response_received`](#custom_invites_interface_request_to_join_response_received) on each event until the returned id is passed to [`remove_notify_request_to_join_response_received()`](#remove_notify_request_to_join_response_received).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_request_to_join_response_received"`, to [`remove_notify_request_to_join_response_received()`](#remove_notify_request_to_join_response_received). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_send_custom_native_invite_requested

```gdscript
EOS.CustomInvites.CustomInvitesInterface.add_notify_send_custom_native_invite_requested(options: AddNotifySendCustomNativeInviteRequestedOptions = new()) -> int
```

C#: `CustomInvites.CustomInvitesInterface.AddNotifySendCustomNativeInviteRequested` returns `long`.

SDK: [EOS_CustomInvites_AddNotifySendCustomNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-send-custom-native-invite-requested)

Emits [`custom_invites_interface_send_custom_native_invite_requested`](#custom_invites_interface_send_custom_native_invite_requested) on each event until the returned id is passed to [`remove_notify_send_custom_native_invite_requested()`](#remove_notify_send_custom_native_invite_requested).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"custom_invites_interface_send_custom_native_invite_requested"`, to [`remove_notify_send_custom_native_invite_requested()`](#remove_notify_send_custom_native_invite_requested). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### disable_request_to_join

```gdscript
EOS.CustomInvites.CustomInvitesInterface.disable_request_to_join(options: DisableRequestToJoinOptions = new()) -> Result
```

C#: `CustomInvites.CustomInvitesInterface.DisableRequestToJoin` returns `Result`.

SDK: [EOS_CustomInvites_DisableRequestToJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-disable-request-to-join)

### finalize_invite

```gdscript
EOS.CustomInvites.CustomInvitesInterface.finalize_invite(options: FinalizeInviteOptions) -> Result
```

C#: `CustomInvites.CustomInvitesInterface.FinalizeInvite` returns `Result`.

SDK: [EOS_CustomInvites_FinalizeInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-finalize-invite)

Options: `FinalizeInviteOptions` ([EOS_CustomInvites_FinalizeInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-finalize-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String |  |
| `custom_invite_id` | String |  |
| `processing_result` | [Result](./enums.md#result) |  |

### reject_request_to_join

```gdscript
EOS.CustomInvites.CustomInvitesInterface.reject_request_to_join(options: RejectRequestToJoinOptions) -> EOSGRequest
```

C#: `CustomInvites.CustomInvitesInterface.RejectRequestToJoin` returns `Request<RejectRequestToJoinResult>`.

SDK: [EOS_CustomInvites_RejectRequestToJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-reject-request-to-join)

Options: `RejectRequestToJoinOptions` ([EOS_CustomInvites_RejectRequestToJoinOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-reject-request-to-join-options))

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

### remove_notify_custom_invite_accepted

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_custom_invite_accepted(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyCustomInviteAccepted` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyCustomInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-custom-invite-accepted)

### remove_notify_custom_invite_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_custom_invite_received(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyCustomInviteReceived` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyCustomInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-custom-invite-received)

### remove_notify_custom_invite_rejected

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_custom_invite_rejected(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyCustomInviteRejected` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyCustomInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-custom-invite-rejected)

### remove_notify_request_to_join_accepted

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_request_to_join_accepted(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyRequestToJoinAccepted` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyRequestToJoinAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-request-to-join-accepted)

### remove_notify_request_to_join_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_request_to_join_received(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyRequestToJoinReceived` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyRequestToJoinReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-request-to-join-received)

### remove_notify_request_to_join_rejected

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_request_to_join_rejected(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyRequestToJoinRejected` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyRequestToJoinRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-request-to-join-rejected)

### remove_notify_request_to_join_response_received

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_request_to_join_response_received(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifyRequestToJoinResponseReceived` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifyRequestToJoinResponseReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-request-to-join-response-received)

### remove_notify_send_custom_native_invite_requested

```gdscript
EOS.CustomInvites.CustomInvitesInterface.remove_notify_send_custom_native_invite_requested(notification_id: int) -> void
```

C#: `CustomInvites.CustomInvitesInterface.RemoveNotifySendCustomNativeInviteRequested` returns `void`.

SDK: [EOS_CustomInvites_RemoveNotifySendCustomNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-remove-notify-send-custom-native-invite-requested)

### send_custom_invite

```gdscript
EOS.CustomInvites.CustomInvitesInterface.send_custom_invite(options: SendCustomInviteOptions) -> EOSGRequest
```

C#: `CustomInvites.CustomInvitesInterface.SendCustomInvite` returns `Request<SendCustomInviteResult>`.

SDK: [EOS_CustomInvites_SendCustomInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-send-custom-invite)

Options: `SendCustomInviteOptions` ([EOS_CustomInvites_SendCustomInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-send-custom-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_ids` | Array of String |

### send_request_to_join

```gdscript
EOS.CustomInvites.CustomInvitesInterface.send_request_to_join(options: SendRequestToJoinOptions) -> EOSGRequest
```

C#: `CustomInvites.CustomInvitesInterface.SendRequestToJoin` returns `Request<SendRequestToJoinResult>`.

SDK: [EOS_CustomInvites_SendRequestToJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-send-request-to-join)

Options: `SendRequestToJoinOptions` ([EOS_CustomInvites_SendRequestToJoinOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-send-request-to-join-options))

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

### set_custom_invite

```gdscript
EOS.CustomInvites.CustomInvitesInterface.set_custom_invite(options: SetCustomInviteOptions) -> Result
```

C#: `CustomInvites.CustomInvitesInterface.SetCustomInvite` returns `Result`.

SDK: [EOS_CustomInvites_SetCustomInvite](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-set-custom-invite)

Options: `SetCustomInviteOptions` ([EOS_CustomInvites_SetCustomInviteOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-custom-invites-set-custom-invite-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `payload` | String |  |

## Notifications

### custom_invites_interface_custom_invite_accepted

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.CustomInviteAccepted`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_custom_invite_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_custom_invite_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_custom_invite_received

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.CustomInviteReceived`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_custom_invite_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_custom_invite_received"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_custom_invite_rejected

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.CustomInviteRejected`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-rejected)

Subscribed when the platform is created, so connect to it without calling `add_notify_custom_invite_rejected()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_custom_invite_rejected"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_request_to_join_accepted

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinAccepted`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-accepted)

Subscribed when the platform is created, so connect to it without calling `add_notify_request_to_join_accepted()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_request_to_join_accepted"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |

### custom_invites_interface_request_to_join_received

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinReceived`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_request_to_join_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_request_to_join_received"]`.

| Key | Type |
| --- | --- |
| `from_user_id` | String |
| `to_user_id` | String |

### custom_invites_interface_request_to_join_rejected

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinRejected`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-rejected)

Subscribed when the platform is created, so connect to it without calling `add_notify_request_to_join_rejected()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_request_to_join_rejected"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |

### custom_invites_interface_request_to_join_response_received

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinResponseReceived`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinResponseReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-response-received)

Subscribed when the platform is created, so connect to it without calling `add_notify_request_to_join_response_received()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_request_to_join_response_received"]`.

| Key | Type |
| --- | --- |
| `from_user_id` | String |
| `to_user_id` | String |
| `response` | int |

### custom_invites_interface_send_custom_native_invite_requested

Signal on [`IEOS`](./ieos.md). C#: event `CustomInvites.CustomInvitesInterface.SendCustomNativeInviteRequested`.

SDK: [EOS_CustomInvites_AddNotifySendCustomNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-send-custom-native-invite-requested)

Subscribed when the platform is created, so connect to it without calling `add_notify_send_custom_native_invite_requested()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["custom_invites_interface_send_custom_native_invite_requested"]`.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |
| `target_native_account_type` | String |
| `target_user_native_account_id` | String |
| `invite_id` | String |
