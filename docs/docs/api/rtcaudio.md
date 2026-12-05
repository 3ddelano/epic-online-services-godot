---
title: RTCAudio
---

# RTCAudio

GDScript: `EOS.RTCAudio`. C#: `EOSG.RTCAudio`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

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

C#: `RTCAudio.RTCAudioInterface.AddNotifyAudioBeforeRender` returns `long`.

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

C#: `RTCAudio.RTCAudioInterface.AddNotifyAudioBeforeSend` returns `long`.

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

C#: `RTCAudio.RTCAudioInterface.AddNotifyAudioDevicesChanged` returns `long`.

SDK: [EOS_RTCAudio_AddNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-devices-changed)

Emits [`rtc_audio_interface_audio_devices_changed`](#rtc_audio_interface_audio_devices_changed) on each event until the returned id is passed to [`remove_notify_audio_devices_changed()`](#remove_notify_audio_devices_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"rtc_audio_interface_audio_devices_changed"`, to [`remove_notify_audio_devices_changed()`](#remove_notify_audio_devices_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_audio_input_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.add_notify_audio_input_state(options: AddNotifyAudioInputStateOptions) -> int
```

C#: `RTCAudio.RTCAudioInterface.AddNotifyAudioInputState` returns `long`.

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

C#: `RTCAudio.RTCAudioInterface.AddNotifyAudioOutputState` returns `long`.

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

C#: `RTCAudio.RTCAudioInterface.AddNotifyParticipantUpdated` returns `long`.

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

C#: `RTCAudio.RTCAudioInterface.CopyInputDeviceInformationByIndex` returns `CopyInputDeviceInformationByIndexResult`.

SDK: [EOS_RTCAudio_CopyInputDeviceInformationByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-copy-input-device-information-by-index)

Options: `CopyInputDeviceInformationByIndexOptions` ([EOS_RTCAudio_CopyInputDeviceInformationByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-copy-input-device-information-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `device_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `input_device_information` | Dictionary (EOS_RTCAudio_InputDeviceInformation) |

### copy_output_device_information_by_index

```gdscript
EOS.RTCAudio.RTCAudioInterface.copy_output_device_information_by_index(options: CopyOutputDeviceInformationByIndexOptions) -> Dictionary
```

C#: `RTCAudio.RTCAudioInterface.CopyOutputDeviceInformationByIndex` returns `CopyOutputDeviceInformationByIndexResult`.

SDK: [EOS_RTCAudio_CopyOutputDeviceInformationByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-copy-output-device-information-by-index)

Options: `CopyOutputDeviceInformationByIndexOptions` ([EOS_RTCAudio_CopyOutputDeviceInformationByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-copy-output-device-information-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `device_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `output_device_information` | Dictionary (EOS_RTCAudio_OutputDeviceInformation) |

### get_input_devices_count

```gdscript
EOS.RTCAudio.RTCAudioInterface.get_input_devices_count(options: GetInputDevicesCountOptions = new()) -> int
```

C#: `RTCAudio.RTCAudioInterface.GetInputDevicesCount` returns `long`.

SDK: [EOS_RTCAudio_GetInputDevicesCount](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-get-input-devices-count)

### get_output_devices_count

```gdscript
EOS.RTCAudio.RTCAudioInterface.get_output_devices_count(options: GetOutputDevicesCountOptions = new()) -> int
```

C#: `RTCAudio.RTCAudioInterface.GetOutputDevicesCount` returns `long`.

SDK: [EOS_RTCAudio_GetOutputDevicesCount](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-get-output-devices-count)

### query_input_devices_information

```gdscript
EOS.RTCAudio.RTCAudioInterface.query_input_devices_information(options: QueryInputDevicesInformationOptions = new()) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.QueryInputDevicesInformation` returns `Request<QueryInputDevicesInformationResult>`.

SDK: [EOS_RTCAudio_QueryInputDevicesInformation](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-query-input-devices-information)

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `input_devices` | Array of Dictionary (EOS_RTCAudio_InputDeviceInformation) |

### query_output_devices_information

```gdscript
EOS.RTCAudio.RTCAudioInterface.query_output_devices_information(options: QueryOutputDevicesInformationOptions = new()) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.QueryOutputDevicesInformation` returns `Request<QueryOutputDevicesInformationResult>`.

SDK: [EOS_RTCAudio_QueryOutputDevicesInformation](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-query-output-devices-information)

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `output_devices` | Array of Dictionary (EOS_RTCAudio_OutputDeviceInformation) |

### register_platform_user

```gdscript
EOS.RTCAudio.RTCAudioInterface.register_platform_user(options: RegisterPlatformUserOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.RegisterPlatformUser` returns `Request<RegisterPlatformUserResult>`.

SDK: [EOS_RTCAudio_RegisterPlatformUser](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-register-platform-user)

Options: `RegisterPlatformUserOptions` ([EOS_RTCAudio_RegisterPlatformUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-register-platform-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `platform_user_id` | String |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `platform_user_id` | String |

### remove_notify_audio_before_render

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_before_render(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyAudioBeforeRender` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioBeforeRender](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-before-render)

### remove_notify_audio_before_send

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_before_send(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyAudioBeforeSend` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioBeforeSend](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-before-send)

### remove_notify_audio_devices_changed

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_devices_changed(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyAudioDevicesChanged` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-devices-changed)

### remove_notify_audio_input_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_input_state(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyAudioInputState` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-input-state)

### remove_notify_audio_output_state

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_audio_output_state(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyAudioOutputState` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyAudioOutputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-audio-output-state)

### remove_notify_participant_updated

```gdscript
EOS.RTCAudio.RTCAudioInterface.remove_notify_participant_updated(notification_id: int) -> void
```

C#: `RTCAudio.RTCAudioInterface.RemoveNotifyParticipantUpdated` returns `void`.

SDK: [EOS_RTCAudio_RemoveNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-remove-notify-participant-updated)

### send_audio

```gdscript
EOS.RTCAudio.RTCAudioInterface.send_audio(options: SendAudioOptions) -> Result
```

C#: `RTCAudio.RTCAudioInterface.SendAudio` returns `Result`.

SDK: [EOS_RTCAudio_SendAudio](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-send-audio)

Options: `SendAudioOptions` ([EOS_RTCAudio_SendAudioOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-send-audio-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `buffer` | AudioBuffer |  |

### set_input_device_settings

```gdscript
EOS.RTCAudio.RTCAudioInterface.set_input_device_settings(options: SetInputDeviceSettingsOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.SetInputDeviceSettings` returns `Request<SetInputDeviceSettingsResult>`.

SDK: [EOS_RTCAudio_SetInputDeviceSettings](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-set-input-device-settings)

Options: `SetInputDeviceSettingsOptions` ([EOS_RTCAudio_SetInputDeviceSettingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-set-input-device-settings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `real_device_id` | String |  |
| `platform_aec` | bool |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `real_device_id` | String |

### set_output_device_settings

```gdscript
EOS.RTCAudio.RTCAudioInterface.set_output_device_settings(options: SetOutputDeviceSettingsOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.SetOutputDeviceSettings` returns `Request<SetOutputDeviceSettingsResult>`.

SDK: [EOS_RTCAudio_SetOutputDeviceSettings](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-set-output-device-settings)

Options: `SetOutputDeviceSettingsOptions` ([EOS_RTCAudio_SetOutputDeviceSettingsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-set-output-device-settings-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `real_device_id` | String |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `real_device_id` | String |

### unregister_platform_user

```gdscript
EOS.RTCAudio.RTCAudioInterface.unregister_platform_user(options: UnregisterPlatformUserOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UnregisterPlatformUser` returns `Request<UnregisterPlatformUserResult>`.

SDK: [EOS_RTCAudio_UnregisterPlatformUser](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-unregister-platform-user)

Options: `UnregisterPlatformUserOptions` ([EOS_RTCAudio_UnregisterPlatformUserOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-unregister-platform-user-options))

| Field | Type | Notes |
| --- | --- | --- |
| `platform_user_id` | String |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `platform_user_id` | String |

### update_participant_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_participant_volume(options: UpdateParticipantVolumeOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UpdateParticipantVolume` returns `Request<UpdateParticipantVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateParticipantVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-participant-volume)

Options: `UpdateParticipantVolumeOptions` ([EOS_RTCAudio_UpdateParticipantVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-participant-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `volume` | float |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `volume` | float |

### update_receiving

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_receiving(options: UpdateReceivingOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UpdateReceiving` returns `Request<UpdateReceivingResult>`.

SDK: [EOS_RTCAudio_UpdateReceiving](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-receiving)

Options: `UpdateReceivingOptions` ([EOS_RTCAudio_UpdateReceivingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-receiving-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `participant_id` | String |  |
| `audio_enabled` | bool |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `audio_enabled` | bool |

### update_receiving_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_receiving_volume(options: UpdateReceivingVolumeOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UpdateReceivingVolume` returns `Request<UpdateReceivingVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateReceivingVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-receiving-volume)

Options: `UpdateReceivingVolumeOptions` ([EOS_RTCAudio_UpdateReceivingVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-receiving-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `volume` | float |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `room_name` | String |
| `volume` | float |

### update_sending

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_sending(options: UpdateSendingOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UpdateSending` returns `Request<UpdateSendingResult>`.

SDK: [EOS_RTCAudio_UpdateSending](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-sending)

Options: `UpdateSendingOptions` ([EOS_RTCAudio_UpdateSendingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-sending-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `audio_status` | RTCAudioStatus |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `room_name` | String |
| `audio_status` | int |

### update_sending_volume

```gdscript
EOS.RTCAudio.RTCAudioInterface.update_sending_volume(options: UpdateSendingVolumeOptions) -> EOSGRequest
```

C#: `RTCAudio.RTCAudioInterface.UpdateSendingVolume` returns `Request<UpdateSendingVolumeResult>`.

SDK: [EOS_RTCAudio_UpdateSendingVolume](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-update-sending-volume)

Options: `UpdateSendingVolumeOptions` ([EOS_RTCAudio_UpdateSendingVolumeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-update-sending-volume-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `room_name` | String |  |
| `volume` | float |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `room_name` | String |
| `volume` | float |

## Notifications

### rtc_audio_interface_audio_before_render

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.AudioBeforeRender`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeRender](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-render)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `buffer` | Dictionary |
| `participant_id` | String |

### rtc_audio_interface_audio_before_send

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.AudioBeforeSend`.

SDK: [EOS_RTCAudio_AddNotifyAudioBeforeSend](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-before-send)

Fires only for audio captured from an input device while someone else is in the room. Audio passed to [`send_audio()`](#send_audio) does not trigger it.

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `buffer` | Dictionary |

### rtc_audio_interface_audio_devices_changed

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.AudioDevicesChanged`.

SDK: [EOS_RTCAudio_AddNotifyAudioDevicesChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-devices-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_audio_devices_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["rtc_audio_interface_audio_devices_changed"]`.

### rtc_audio_interface_audio_input_state

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.AudioInputState`.

SDK: [EOS_RTCAudio_AddNotifyAudioInputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-input-state)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `status` | int |

### rtc_audio_interface_audio_output_state

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.AudioOutputState`.

SDK: [EOS_RTCAudio_AddNotifyAudioOutputState](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-audio-output-state)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `status` | int |

### rtc_audio_interface_participant_updated

Signal on `IEOS`. C#: event `RTCAudio.RTCAudioInterface.ParticipantUpdated`.

SDK: [EOS_RTCAudio_AddNotifyParticipantUpdated](https://dev.epicgames.com/docs/api-ref/functions/eos-rtc-audio-add-notify-participant-updated)

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `room_name` | String |
| `participant_id` | String |
| `speaking` | bool |
| `audio_status` | int |
