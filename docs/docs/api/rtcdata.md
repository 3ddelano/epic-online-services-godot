---
title: RTCData
---

# RTCData

GDScript: `EOS.RTCData`. C#: `EOSG.RtcData`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HLobbies](../heos/hlobbies.md). Guide: [Lobbies](../topics/lobbies.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### RTCDataStatus

SDK: [EOS_ERTCDataStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-data-status)

| Name | Value |
| --- | --- |
| `Unsupported` | 0 |
| `Enabled` | 1 |
| `Disabled` | 2 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `MAX_PACKET_SIZE_BYTES` | int | `1170` |

## Functions

### add_notify_data_received

```gdscript
EOS.RTCData.RTCDataInterface.add_notify_data_received(options: AddNotifyDataReceivedOptions) -> int
```

C#: `RtcData.RtcDataInterface.AddNotifyDataReceived` returns `long`.

SDK: [EOS_RTCData_AddNotifyDataReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-add-notify-data-received)

Emits [`rtc_data_interface_data_received`](#rtc_data_interface_data_received) on each event until the returned id is passed to [`remove_notify_data_received()`](#remove_notify_data_received).

Options: `AddNotifyDataReceivedOptions` ([EOS_RTCData_AddNotifyDataReceivedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-data-add-notify-data-received-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_participant_updated

```gdscript
EOS.RTCData.RTCDataInterface.add_notify_participant_updated(options: AddNotifyParticipantUpdatedOptions) -> int
```

C#: `RtcData.RtcDataInterface.AddNotifyParticipantUpdated` returns `long`.

SDK: [EOS_RTCData_AddNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-add-notify-participant-updated)

Emits [`rtc_data_interface_participant_updated`](#rtc_data_interface_participant_updated) on each event until the returned id is passed to [`remove_notify_participant_updated()`](#remove_notify_participant_updated).

Options: `AddNotifyParticipantUpdatedOptions` ([EOS_RTCData_AddNotifyParticipantUpdatedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-data-add-notify-participant-updated-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### remove_notify_data_received

```gdscript
EOS.RTCData.RTCDataInterface.remove_notify_data_received(notification_id: int) -> void
```

C#: `RtcData.RtcDataInterface.RemoveNotifyDataReceived` returns `void`.

SDK: [EOS_RTCData_RemoveNotifyDataReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-remove-notify-data-received)

### remove_notify_participant_updated

```gdscript
EOS.RTCData.RTCDataInterface.remove_notify_participant_updated(notification_id: int) -> void
```

C#: `RtcData.RtcDataInterface.RemoveNotifyParticipantUpdated` returns `void`.

SDK: [EOS_RTCData_RemoveNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-remove-notify-participant-updated)

### send_data

```gdscript
EOS.RTCData.RTCDataInterface.send_data(options: SendDataOptions) -> Result
```

C#: `RtcData.RtcDataInterface.SendData` returns `Result`.

SDK: [EOS_RTCData_SendData](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-send-data)

A message of more than 1160 bytes returns `Success` but never reaches the other participants, although `MAX_PACKET_SIZE_BYTES` is 1170. `HLobby.rtc_send_data_raw()` rejects such a message.

Options: `SendDataOptions` ([EOS_RTCData_SendDataOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-data-send-data-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `data` | PackedByteArray |  |

### update_receiving

```gdscript
EOS.RTCData.RTCDataInterface.update_receiving(options: UpdateReceivingOptions) -> EOSGRequest
```

C#: `RtcData.RtcDataInterface.UpdateReceiving` returns `Request<UpdateReceivingResult>`.

SDK: [EOS_RTCData_UpdateReceiving](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-update-receiving)

Options: `UpdateReceivingOptions` ([EOS_RTCData_UpdateReceivingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-data-update-receiving-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `data_enabled` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `data_enabled` | bool |

### update_sending

```gdscript
EOS.RTCData.RTCDataInterface.update_sending(options: UpdateSendingOptions) -> EOSGRequest
```

C#: `RtcData.RtcDataInterface.UpdateSending` returns `Request<UpdateSendingResult>`.

SDK: [EOS_RTCData_UpdateSending](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-update-sending)

Options: `UpdateSendingOptions` ([EOS_RTCData_UpdateSendingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-data-update-sending-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `data_enabled` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `data_enabled` | bool |

## Notifications

### rtc_data_interface_data_received

Signal on [`IEOS`](./ieos.md). C#: event `RtcData.RtcDataInterface.DataReceived`.

SDK: [EOS_RTCData_AddNotifyDataReceived](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-add-notify-data-received)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `data` | PackedByteArray |
| `participant_id` | String |

### rtc_data_interface_participant_updated

Signal on [`IEOS`](./ieos.md). C#: event `RtcData.RtcDataInterface.ParticipantUpdated`.

SDK: [EOS_RTCData_AddNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-data-add-notify-participant-updated)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `data_status` | int |
