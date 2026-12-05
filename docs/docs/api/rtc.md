---
title: RTC
---

# RTC

GDScript: `EOS.RTC`. C#: `EOSG.Rtc`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HLobbies](../heos/hlobbies.md). Guide: [Lobbies](../topics/lobbies.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### RTCParticipantStatus

SDK: [EOS_ERTCParticipantStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-participant-status)

| Name | Value |
| --- | --- |
| `Joined` | 0 |
| `Left` | 1 |

### JoinRoomFlags

SDK: bit flags, the `EOS_RTC_JOINROOMFLAGS_*` defines

| Name | Value |
| --- | --- |
| `None` | 0 |
| `EnableEcho` | 1 |
| `EnableDataChannel` | 4 |
| `ReservedVoiceFeature` | 8 |
| `ReservedVoiceFeature2` | 16 |

## Functions

### add_notify_disconnected

```gdscript
EOS.RTC.RTCInterface.add_notify_disconnected(options: AddNotifyDisconnectedOptions) -> int
```

C#: `Rtc.RtcInterface.AddNotifyDisconnected` returns `long`.

SDK: [EOS_RTC_AddNotifyDisconnected](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-disconnected)

Emits [`rtc_interface_disconnected`](#rtc_interface_disconnected) on each event until the returned id is passed to [`remove_notify_disconnected()`](#remove_notify_disconnected).

Options: `AddNotifyDisconnectedOptions` ([EOS_RTC_AddNotifyDisconnectedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-add-notify-disconnected-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_participant_status_changed

```gdscript
EOS.RTC.RTCInterface.add_notify_participant_status_changed(options: AddNotifyParticipantStatusChangedOptions) -> int
```

C#: `Rtc.RtcInterface.AddNotifyParticipantStatusChanged` returns `long`.

SDK: [EOS_RTC_AddNotifyParticipantStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-participant-status-changed)

Emits [`rtc_interface_participant_status_changed`](#rtc_interface_participant_status_changed) on each event until the returned id is passed to [`remove_notify_participant_status_changed()`](#remove_notify_participant_status_changed).

Options: `AddNotifyParticipantStatusChangedOptions` ([EOS_RTC_AddNotifyParticipantStatusChangedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-add-notify-participant-status-changed-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_room_before_join

```gdscript
EOS.RTC.RTCInterface.add_notify_room_before_join(options: AddNotifyRoomBeforeJoinOptions) -> int
```

C#: `Rtc.RtcInterface.AddNotifyRoomBeforeJoin` returns `long`.

SDK: [EOS_RTC_AddNotifyRoomBeforeJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-room-before-join)

Emits [`rtc_interface_room_before_join`](#rtc_interface_room_before_join) on each event until the returned id is passed to [`remove_notify_room_before_join()`](#remove_notify_room_before_join).

Options: `AddNotifyRoomBeforeJoinOptions` ([EOS_RTC_AddNotifyRoomBeforeJoinOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-add-notify-room-before-join-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### add_notify_room_statistics_updated

```gdscript
EOS.RTC.RTCInterface.add_notify_room_statistics_updated(options: AddNotifyRoomStatisticsUpdatedOptions) -> int
```

C#: `Rtc.RtcInterface.AddNotifyRoomStatisticsUpdated` returns `long`.

SDK: [EOS_RTC_AddNotifyRoomStatisticsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-room-statistics-updated)

Emits [`rtc_interface_room_statistics_updated`](#rtc_interface_room_statistics_updated) on each event until the returned id is passed to [`remove_notify_room_statistics_updated()`](#remove_notify_room_statistics_updated).

Options: `AddNotifyRoomStatisticsUpdatedOptions` ([EOS_RTC_AddNotifyRoomStatisticsUpdatedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-add-notify-room-statistics-updated-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### block_participant

```gdscript
EOS.RTC.RTCInterface.block_participant(options: BlockParticipantOptions) -> EOSGRequest
```

C#: `Rtc.RtcInterface.BlockParticipant` returns `Request<BlockParticipantResult>`.

SDK: [EOS_RTC_BlockParticipant](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-block-participant)

Options: `BlockParticipantOptions` ([EOS_RTC_BlockParticipantOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-block-participant-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `blocked` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `blocked` | bool |

### join_room

```gdscript
EOS.RTC.RTCInterface.join_room(options: JoinRoomOptions) -> EOSGRequest
```

C#: `Rtc.RtcInterface.JoinRoom` returns `Request<JoinRoomResult>`.

SDK: [EOS_RTC_JoinRoom](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-join-room)

Options: `JoinRoomOptions` ([EOS_RTC_JoinRoomOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-join-room-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `client_base_url` | String |  |
| `participant_token` | String |  |
| `participant_id` | String |  |
| `flags` | int |  |
| `manual_audio_input_enabled` | bool |  |
| `manual_audio_output_enabled` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `room_options` | Array of Dictionary with `key` (String), `value` (String) |

### leave_room

```gdscript
EOS.RTC.RTCInterface.leave_room(options: LeaveRoomOptions) -> EOSGRequest
```

C#: `Rtc.RtcInterface.LeaveRoom` returns `Request<LeaveRoomResult>`.

SDK: [EOS_RTC_LeaveRoom](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-leave-room)

Options: `LeaveRoomOptions` ([EOS_RTC_LeaveRoomOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-leave-room-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |

### remove_notify_disconnected

```gdscript
EOS.RTC.RTCInterface.remove_notify_disconnected(notification_id: int) -> void
```

C#: `Rtc.RtcInterface.RemoveNotifyDisconnected` returns `void`.

SDK: [EOS_RTC_RemoveNotifyDisconnected](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-remove-notify-disconnected)

### remove_notify_participant_status_changed

```gdscript
EOS.RTC.RTCInterface.remove_notify_participant_status_changed(notification_id: int) -> void
```

C#: `Rtc.RtcInterface.RemoveNotifyParticipantStatusChanged` returns `void`.

SDK: [EOS_RTC_RemoveNotifyParticipantStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-remove-notify-participant-status-changed)

### remove_notify_room_before_join

```gdscript
EOS.RTC.RTCInterface.remove_notify_room_before_join(notification_id: int) -> void
```

C#: `Rtc.RtcInterface.RemoveNotifyRoomBeforeJoin` returns `void`.

SDK: [EOS_RTC_RemoveNotifyRoomBeforeJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-remove-notify-room-before-join)

### remove_notify_room_statistics_updated

```gdscript
EOS.RTC.RTCInterface.remove_notify_room_statistics_updated(notification_id: int) -> void
```

C#: `Rtc.RtcInterface.RemoveNotifyRoomStatisticsUpdated` returns `void`.

SDK: [EOS_RTC_RemoveNotifyRoomStatisticsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-remove-notify-room-statistics-updated)

### set_room_setting

```gdscript
EOS.RTC.RTCInterface.set_room_setting(options: SetRoomSettingOptions) -> Result
```

C#: `Rtc.RtcInterface.SetRoomSetting` returns `Result`.

SDK: [EOS_RTC_SetRoomSetting](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-set-room-setting)

Options: `SetRoomSettingOptions` ([EOS_RTC_SetRoomSettingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-set-room-setting-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `setting_name` | String |  |
| `setting_value` | String |  |

### set_setting

```gdscript
EOS.RTC.RTCInterface.set_setting(options: SetSettingOptions) -> Result
```

C#: `Rtc.RtcInterface.SetSetting` returns `Result`.

SDK: [EOS_RTC_SetSetting](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-set-setting)

Options: `SetSettingOptions` ([EOS_RTC_SetSettingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-set-setting-options))

| Field | Type | Notes |
| --- | --- | --- |
| `setting_name` | String |  |
| `setting_value` | String |  |

## Notifications

### rtc_interface_disconnected

Signal on [`IEOS`](./ieos.md). C#: event `Rtc.RtcInterface.Disconnected`.

SDK: [EOS_RTC_AddNotifyDisconnected](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-disconnected)

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |

### rtc_interface_participant_status_changed

Signal on [`IEOS`](./ieos.md). C#: event `Rtc.RtcInterface.ParticipantStatusChanged`.

SDK: [EOS_RTC_AddNotifyParticipantStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-participant-status-changed)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `participant_status` | int |
| `participant_in_blocklist` | bool |
| `participant_metadata` | Array of Dictionary with `key` (String), `value` (String) |

### rtc_interface_room_before_join

Signal on [`IEOS`](./ieos.md). C#: event `Rtc.RtcInterface.RoomBeforeJoin`.

SDK: [EOS_RTC_AddNotifyRoomBeforeJoin](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-room-before-join)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |

### rtc_interface_room_statistics_updated

Signal on [`IEOS`](./ieos.md). C#: event `Rtc.RtcInterface.RoomStatisticsUpdated`.

SDK: [EOS_RTC_AddNotifyRoomStatisticsUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-add-notify-room-statistics-updated)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `statistic` | String |
