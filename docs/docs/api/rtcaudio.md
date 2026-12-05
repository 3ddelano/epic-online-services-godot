---
title: RTCAudio
---

# RTCAudio

GDScript: `EOS.RTCAudio`. C#: `EOSG.RtcAudio`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HLobbies](../heos/hlobbies.md). Guide: [Lobbies](../topics/lobbies.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### RTCAudioStatus

SDK: [EOS_ERTCAudioStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-audio-status)

| Name | Value |
| --- | --- |
| `Unsupported` | 0 |
| `Enabled` | 1 |
| `Disabled` | 2 |
| `AdminDisabled` | 3 |
| `NotListeningDisabled` | 4 |

### RTCAudioInputStatus

SDK: [EOS_ERTCAudioInputStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-audio-input-status)

| Name | Value |
| --- | --- |
| `Idle` | 0 |
| `Recording` | 1 |
| `RecordingSilent` | 2 |
| `RecordingDisconnected` | 3 |
| `Failed` | 4 |

### RTCAudioOutputStatus

SDK: [EOS_ERTCAudioOutputStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-audio-output-status)

| Name | Value |
| --- | --- |
| `Idle` | 0 |
| `Playing` | 1 |
| `Failed` | 2 |

## Functions

### add_notify_audio_before_render

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_before_render(options: AddNotifyAudioBeforeRenderOptions) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyAudioBeforeRender` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeRender](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-render)

Emits [`rtc_audio_interface_audio_before_render`](#rtc_audio_interface_audio_before_render) on each event until the returned id is passed to [`remove_notify_audio_before_render()`](#remove_notify_audio_before_render).

Options: `AddNotifyAudioBeforeRenderOptions` ([EOS_RTCAudio_AddNotifyAudioBeforeRenderOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-add-notify-audio-before-render-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `unmixed_audio` | bool |  |

### add_notify_audio_before_send

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_before_send(options: AddNotifyAudioBeforeSendOptions) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyAudioBeforeSend` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeSend](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-send)

Fires only for audio captured from an input device while someone else is in the room. Audio passed to [`send_audio()`](#send_audio) does not trigger it.

Emits [`rtc_audio_interface_audio_before_send`](#rtc_audio_interface_audio_before_send) on each event until the returned id is passed to [`remove_notify_audio_before_send()`](#remove_notify_audio_before_send).

Options: `AddNotifyAudioBeforeSendOptions` ([EOS_RTCAudio_AddNotifyAudioBeforeSendOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-add-notify-audio-before-send-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_audio_devices_changed

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_devices_changed(options: AddNotifyAudioDevicesChangedOptions = new()) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyAudioDevicesChanged` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-devices-changed)

Emits [`rtc_audio_interface_audio_devices_changed`](#rtc_audio_interface_audio_devices_changed) on each event until the returned id is passed to [`remove_notify_audio_devices_changed()`](#remove_notify_audio_devices_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"rtc_audio_interface_audio_devices_changed"`, to [`remove_notify_audio_devices_changed()`](#remove_notify_audio_devices_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_audio_input_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_input_state(options: AddNotifyAudioInputStateOptions) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyAudioInputState` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-input-state)

Emits [`rtc_audio_interface_audio_input_state`](#rtc_audio_interface_audio_input_state) on each event until the returned id is passed to [`remove_notify_audio_input_state()`](#remove_notify_audio_input_state).

Options: `AddNotifyAudioInputStateOptions` ([EOS_RTCAudio_AddNotifyAudioInputStateOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-add-notify-audio-input-state-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_audio_output_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_output_state(options: AddNotifyAudioOutputStateOptions) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyAudioOutputState` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioOutputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-output-state)

Emits [`rtc_audio_interface_audio_output_state`](#rtc_audio_interface_audio_output_state) on each event until the returned id is passed to [`remove_notify_audio_output_state()`](#remove_notify_audio_output_state).

Options: `AddNotifyAudioOutputStateOptions` ([EOS_RTCAudio_AddNotifyAudioOutputStateOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-add-notify-audio-output-state-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### add_notify_participant_updated

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_participant_updated(options: AddNotifyParticipantUpdatedOptions) -> int
```

C#: `RtcAudio.RtcAudioInterface.AddNotifyParticipantUpdated` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-participant-updated)

Emits [`rtc_audio_interface_participant_updated`](#rtc_audio_interface_participant_updated) on each event until the returned id is passed to [`remove_notify_participant_updated()`](#remove_notify_participant_updated).

Options: `AddNotifyParticipantUpdatedOptions` ([EOS_RTCAudio_AddNotifyParticipantUpdatedOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-add-notify-participant-updated-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |

### copy_input_device_information_by_index

```gdscript
EOS.RTCAudio.RTCAudioInterface.copy_input_device_information_by_index(options: CopyInputDeviceInformationByIndexOptions) -> Dictionary
```

C#: `RtcAudio.RtcAudioInterface.CopyInputDeviceInformationByIndex` returns `CopyInputDeviceInformationByIndexResult`.

SDK: [EOS_RTCAudio_CopyInputDeviceInformationByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-copy-input-device-information-by-index)

Options: `CopyInputDeviceInformationByIndexOptions` ([EOS_RTCAudio_CopyInputDeviceInformationByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-copy-input-device-information-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `device_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `input_device_information` | [Dictionary (EOS_RTCAudio_InputDeviceInformation)](#eos_rtcaudio_inputdeviceinformation) |

### copy_output_device_information_by_index

```gdscript
EOS.RTCAudio.RTCAudioInterface.copy_output_device_information_by_index(options: CopyOutputDeviceInformationByIndexOptions) -> Dictionary
```

C#: `RtcAudio.RtcAudioInterface.CopyOutputDeviceInformationByIndex` returns `CopyOutputDeviceInformationByIndexResult`.

SDK: [EOS_RTCAudio_CopyOutputDeviceInformationByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-copy-output-device-information-by-index)

Options: `CopyOutputDeviceInformationByIndexOptions` ([EOS_RTCAudio_CopyOutputDeviceInformationByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-copy-output-device-information-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `device_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `output_device_information` | [Dictionary (EOS_RTCAudio_OutputDeviceInformation)](#eos_rtcaudio_outputdeviceinformation) |

### get_input_devices_count

```gdscript
EOS.RTCAudio.RTCAudioInterface.get_input_devices_count(options: GetInputDevicesCountOptions = new()) -> int
```

C#: `RtcAudio.RtcAudioInterface.GetInputDevicesCount` returns `long`.

SDK: [EOS_RTCAudio_GetInputDevicesCount](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-get-input-devices-count)

### get_output_devices_count

```gdscript
EOS.RTCAudio.RTCAudioInterface.get_output_devices_count(options: GetOutputDevicesCountOptions = new()) -> int
```

C#: `RtcAudio.RtcAudioInterface.GetOutputDevicesCount` returns `long`.

SDK: [EOS_RTCAudio_GetOutputDevicesCount](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-get-output-devices-count)

### query_input_devices_information

```gdscript
EOS.RTCAudio.RTCAudioInterface.query_input_devices_information(options: QueryInputDevicesInformationOptions = new()) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.QueryInputDevicesInformation` returns `Request<QueryInputDevicesInformationResult>`.

SDK: [EOS_RTCAudio_QueryInputDevicesInformation](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-query-input-devices-information)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `input_devices` | [Array of Dictionary (EOS_RTCAudio_InputDeviceInformation)](#eos_rtcaudio_inputdeviceinformation) |

### query_output_devices_information

```gdscript
EOS.RTCAudio.RTCAudioInterface.query_output_devices_information(options: QueryOutputDevicesInformationOptions = new()) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.QueryOutputDevicesInformation` returns `Request<QueryOutputDevicesInformationResult>`.

SDK: [EOS_RTCAudio_QueryOutputDevicesInformation](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-query-output-devices-information)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `output_devices` | [Array of Dictionary (EOS_RTCAudio_OutputDeviceInformation)](#eos_rtcaudio_outputdeviceinformation) |

### register_platform_user

```gdscript
EOS.RTCAudio.RTCAudioInterface.register_platform_user(options: RegisterPlatformUserOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.RegisterPlatformUser` returns `Request<RegisterPlatformUserResult>`.

SDK: [EOS_RTCAudio_RegisterPlatformUser](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-register-platform-user)

Options: `RegisterPlatformUserOptions` ([EOS_RTCAudio_RegisterPlatformUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-register-platform-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `platform_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `platform_user_id` | String |

### remove_notify_audio_before_render

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_before_render(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyAudioBeforeRender` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioBeforeRender](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-before-render)

### remove_notify_audio_before_send

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_before_send(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyAudioBeforeSend` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioBeforeSend](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-before-send)

### remove_notify_audio_devices_changed

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_devices_changed(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyAudioDevicesChanged` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-devices-changed)

### remove_notify_audio_input_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_input_state(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyAudioInputState` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-input-state)

### remove_notify_audio_output_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_output_state(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyAudioOutputState` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioOutputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-output-state)

### remove_notify_participant_updated

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_participant_updated(notification_id: int) -> void
```

C#: `RtcAudio.RtcAudioInterface.RemoveNotifyParticipantUpdated` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-participant-updated)

### send_audio

```gdscript
EOS.RTCAudio.RTCAudioInterface.send_audio(options: SendAudioOptions) -> Result
```

C#: `RtcAudio.RtcAudioInterface.SendAudio` returns `Result`.

SDK: [EOS_RTCAudio_SendAudio](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-send-audio)

Options: `SendAudioOptions` ([EOS_RTCAudio_SendAudioOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-send-audio-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `buffer` | [AudioBuffer](#audiobuffer) |  |

### set_input_device_settings

```gdscript
EOS.RTCAudio.RTCAudioInterface.set_input_device_settings(options: SetInputDeviceSettingsOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.SetInputDeviceSettings` returns `Request<SetInputDeviceSettingsResult>`.

SDK: [EOS_RTCAudio_SetInputDeviceSettings](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-set-input-device-settings)

Options: `SetInputDeviceSettingsOptions` ([EOS_RTCAudio_SetInputDeviceSettingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-set-input-device-settings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `real_device_id` | String |  |
| `platform_aec` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `real_device_id` | String |

### set_output_device_settings

```gdscript
EOS.RTCAudio.RTCAudioInterface.set_output_device_settings(options: SetOutputDeviceSettingsOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.SetOutputDeviceSettings` returns `Request<SetOutputDeviceSettingsResult>`.

SDK: [EOS_RTCAudio_SetOutputDeviceSettings](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-set-output-device-settings)

Options: `SetOutputDeviceSettingsOptions` ([EOS_RTCAudio_SetOutputDeviceSettingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-set-output-device-settings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `real_device_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `real_device_id` | String |

### unregister_platform_user

```gdscript
EOS.RTCAudio.RTCAudioInterface.unregister_platform_user(options: UnregisterPlatformUserOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UnregisterPlatformUser` returns `Request<UnregisterPlatformUserResult>`.

SDK: [EOS_RTCAudio_UnregisterPlatformUser](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-unregister-platform-user)

Options: `UnregisterPlatformUserOptions` ([EOS_RTCAudio_UnregisterPlatformUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-unregister-platform-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `platform_user_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `platform_user_id` | String |

### update_participant_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_participant_volume(options: UpdateParticipantVolumeOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UpdateParticipantVolume` returns `Request<UpdateParticipantVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateParticipantVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-participant-volume)

Options: `UpdateParticipantVolumeOptions` ([EOS_RTCAudio_UpdateParticipantVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-participant-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `volume` | float |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `volume` | float |

### update_receiving

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_receiving(options: UpdateReceivingOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UpdateReceiving` returns `Request<UpdateReceivingResult>`.

SDK: [EOS_RTCAudio_UpdateReceiving](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-receiving)

Options: `UpdateReceivingOptions` ([EOS_RTCAudio_UpdateReceivingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-receiving-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `audio_enabled` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `audio_enabled` | bool |

### update_receiving_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_receiving_volume(options: UpdateReceivingVolumeOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UpdateReceivingVolume` returns `Request<UpdateReceivingVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateReceivingVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-receiving-volume)

Options: `UpdateReceivingVolumeOptions` ([EOS_RTCAudio_UpdateReceivingVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-receiving-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `volume` | float |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `volume` | float |

### update_sending

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_sending(options: UpdateSendingOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UpdateSending` returns `Request<UpdateSendingResult>`.

SDK: [EOS_RTCAudio_UpdateSending](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-sending)

Options: `UpdateSendingOptions` ([EOS_RTCAudio_UpdateSendingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-sending-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `audio_status` | [RTCAudioStatus](#rtcaudiostatus) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `audio_status` | int |

### update_sending_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_sending_volume(options: UpdateSendingVolumeOptions) -> EOSGRequest
```

C#: `RtcAudio.RtcAudioInterface.UpdateSendingVolume` returns `Request<UpdateSendingVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateSendingVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-sending-volume)

Options: `UpdateSendingVolumeOptions` ([EOS_RTCAudio_UpdateSendingVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-sending-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `volume` | float |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `room_name` | String |
| `volume` | float |

## Notifications

### rtc_audio_interface_audio_before_render

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.AudioBeforeRender`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeRender](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-render)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `buffer` | Dictionary with `frames_count` (int), `sample_rate` (int), `channels` (int), `frames` (PackedInt32Array) |
| `participant_id` | String |

### rtc_audio_interface_audio_before_send

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.AudioBeforeSend`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeSend](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-send)

Fires only for audio captured from an input device while someone else is in the room. Audio passed to [`send_audio()`](#send_audio) does not trigger it.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `buffer` | Dictionary with `frames_count` (int), `sample_rate` (int), `channels` (int), `frames` (PackedInt32Array) |

### rtc_audio_interface_audio_devices_changed

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.AudioDevicesChanged`.

SDK: [EOS_RTCAudio_AddNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-devices-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_audio_devices_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["rtc_audio_interface_audio_devices_changed"]`.

### rtc_audio_interface_audio_input_state

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.AudioInputState`.

SDK: [EOS_RTCAudio_AddNotifyAudioInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-input-state)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `status` | int |

### rtc_audio_interface_audio_output_state

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.AudioOutputState`.

SDK: [EOS_RTCAudio_AddNotifyAudioOutputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-output-state)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `status` | int |

### rtc_audio_interface_participant_updated

Signal on [`IEOS`](./ieos.md). C#: event `RtcAudio.RtcAudioInterface.ParticipantUpdated`.

SDK: [EOS_RTCAudio_AddNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-participant-updated)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `speaking` | bool |
| `audio_status` | int |

## Classes

Classes that Options fields take.

### AudioBuffer

GDScript: `EOS.RTCAudio.AudioBuffer`. SDK: [EOS_RTCAudio_AudioBuffer](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-audio-buffer)

| Field | Type | Notes |
| --- | --- | --- |
| `frames` | PackedInt32Array |  |
| `sample_rate` | int |  |
| `channels` | int |  |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_RTCAudio_InputDeviceInformation

SDK: [EOS_RTCAudio_InputDeviceInformation](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-input-device-information)

| Key | Type |
| --- | --- |
| `default_device` | bool |
| `device_id` | String |
| `device_name` | String |

### EOS_RTCAudio_OutputDeviceInformation

SDK: [EOS_RTCAudio_OutputDeviceInformation](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-output-device-information)

| Key | Type |
| --- | --- |
| `default_device` | bool |
| `device_id` | String |
| `device_name` | String |
