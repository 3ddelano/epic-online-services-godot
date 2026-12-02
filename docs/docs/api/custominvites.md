---
title: CustomInvites
---

# CustomInvites

GDScript: `EOS.CustomInvites`. C#: `EOSG.CustomInvites`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `target_user_id` | String |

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
| `processing_result` | Result |  |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `target_user_id` | String |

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
| `target_user_ids` | Array |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `target_user_ids` | Array |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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

### custom_invites_interface_custom_invite_accepted_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.CustomInviteAccepted`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-accepted)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_custom_invite_received_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.CustomInviteReceived`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-received)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_custom_invite_rejected_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.CustomInviteRejected`.

SDK: [EOS_CustomInvites_AddNotifyCustomInviteRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-custom-invite-rejected)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |
| `custom_invite_id` | String |
| `payload` | String |

### custom_invites_interface_request_to_join_accepted_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinAccepted`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinAccepted](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-accepted)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |

### custom_invites_interface_request_to_join_received_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinReceived`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-received)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `from_user_id` | String |
| `to_user_id` | String |

### custom_invites_interface_request_to_join_rejected_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinRejected`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinRejected](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-rejected)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `target_user_id` | String |

### custom_invites_interface_request_to_join_response_received_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.RequestToJoinResponseReceived`.

SDK: [EOS_CustomInvites_AddNotifyRequestToJoinResponseReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-request-to-join-response-received)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `from_user_id` | String |
| `to_user_id` | String |
| `response` | int |

### custom_invites_interface_send_custom_native_invite_requested_callback

Signal on `IEOS`. C#: event `CustomInvites.CustomInvitesInterface.SendCustomNativeInviteRequested`.

SDK: [EOS_CustomInvites_AddNotifySendCustomNativeInviteRequested](https://dev.epicgames.com/docs/api-ref/functions/eos-custom-invites-add-notify-send-custom-native-invite-requested)

Registered for the lifetime of the platform.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `ui_event_id` | int |
| `target_native_account_type` | String |
| `target_user_native_account_id` | String |
| `invite_id` | String |
