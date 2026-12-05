---
title: AntiCheatClient
---

# AntiCheatClient

GDScript: `EOS.AntiCheatClient`. C#: `EOSG.AntiCheatClient`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Anti-cheat](../topics/low-level-features.md#anti-cheat).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### AntiCheatClientViolationType

SDK: [EOS_EAntiCheatClientViolationType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-client-violation-type)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `IntegrityCatalogNotFound` | 1 |
| `IntegrityCatalogError` | 2 |
| `IntegrityCatalogCertificateRevoked` | 3 |
| `IntegrityCatalogMissingMainExecutable` | 4 |
| `GameFileMismatch` | 5 |
| `RequiredGameFileNotFound` | 6 |
| `UnknownGameFileForbidden` | 7 |
| `SystemFileUntrusted` | 8 |
| `ForbiddenModuleLoaded` | 9 |
| `CorruptedMemory` | 10 |
| `ForbiddenToolDetected` | 11 |
| `InternalAntiCheatViolation` | 12 |
| `CorruptedNetworkMessageFlow` | 13 |
| `VirtualMachineNotAllowed` | 14 |
| `ForbiddenSystemConfiguration` | 15 |

### AntiCheatClientPersistentSetting

SDK: [EOS_EAntiCheatClientPersistentSetting](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-client-persistent-setting)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `StrictInjectionPolicy` | 1 |

### AntiCheatClientSystemRequirementStatus

SDK: [EOS_EAntiCheatClientSystemRequirementStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-client-system-requirement-status)

| Name | Value |
| --- | --- |
| `NotMet` | 0 |
| `MetWithWarning` | 1 |
| `FullyMet` | 2 |

## Functions

### add_external_integrity_catalog

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_external_integrity_catalog(options: AddExternalIntegrityCatalogOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddExternalIntegrityCatalog` returns `Result`.

SDK: [EOS_AntiCheatClient_AddExternalIntegrityCatalog](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-external-integrity-catalog)

Options: `AddExternalIntegrityCatalogOptions` ([EOS_AntiCheatClient_AddExternalIntegrityCatalogOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-add-external-integrity-catalog-options))

| Field | Type | Notes |
| --- | --- | --- |
| `path_to_bin_file` | String |  |

### add_notify_client_integrity_violated

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_notify_client_integrity_violated(options: AddNotifyClientIntegrityViolatedOptions = new()) -> int
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddNotifyClientIntegrityViolated` returns `long`.

SDK: [EOS_AntiCheatClient_AddNotifyClientIntegrityViolated](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-client-integrity-violated)

Emits [`anticheat_client_interface_client_integrity_violated`](#anticheat_client_interface_client_integrity_violated) on each event until the returned id is passed to [`remove_notify_client_integrity_violated()`](#remove_notify_client_integrity_violated).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_client_interface_client_integrity_violated"`, to [`remove_notify_client_integrity_violated()`](#remove_notify_client_integrity_violated). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_message_to_peer

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_notify_message_to_peer(options: AddNotifyMessageToPeerOptions = new()) -> int
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddNotifyMessageToPeer` returns `long`.

SDK: [EOS_AntiCheatClient_AddNotifyMessageToPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-message-to-peer)

Emits [`anticheat_client_interface_message_to_peer`](#anticheat_client_interface_message_to_peer) on each event until the returned id is passed to [`remove_notify_message_to_peer()`](#remove_notify_message_to_peer).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_client_interface_message_to_peer"`, to [`remove_notify_message_to_peer()`](#remove_notify_message_to_peer). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_message_to_server

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_notify_message_to_server(options: AddNotifyMessageToServerOptions = new()) -> int
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddNotifyMessageToServer` returns `long`.

SDK: [EOS_AntiCheatClient_AddNotifyMessageToServer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-message-to-server)

Emits [`anticheat_client_interface_message_to_server`](#anticheat_client_interface_message_to_server) on each event until the returned id is passed to [`remove_notify_message_to_server()`](#remove_notify_message_to_server).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_client_interface_message_to_server"`, to [`remove_notify_message_to_server()`](#remove_notify_message_to_server). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_peer_action_required

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_notify_peer_action_required(options: AddNotifyPeerActionRequiredOptions = new()) -> int
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddNotifyPeerActionRequired` returns `long`.

SDK: [EOS_AntiCheatClient_AddNotifyPeerActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-peer-action-required)

Emits [`anticheat_client_interface_peer_action_required`](#anticheat_client_interface_peer_action_required) on each event until the returned id is passed to [`remove_notify_peer_action_required()`](#remove_notify_peer_action_required).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_client_interface_peer_action_required"`, to [`remove_notify_peer_action_required()`](#remove_notify_peer_action_required). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_peer_auth_status_changed

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.add_notify_peer_auth_status_changed(options: AddNotifyPeerAuthStatusChangedOptions = new()) -> int
```

C#: `AntiCheatClient.AntiCheatClientInterface.AddNotifyPeerAuthStatusChanged` returns `long`.

SDK: [EOS_AntiCheatClient_AddNotifyPeerAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-peer-auth-status-changed)

Emits [`anticheat_client_interface_peer_auth_status_changed`](#anticheat_client_interface_peer_auth_status_changed) on each event until the returned id is passed to [`remove_notify_peer_auth_status_changed()`](#remove_notify_peer_auth_status_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_client_interface_peer_auth_status_changed"`, to [`remove_notify_peer_auth_status_changed()`](#remove_notify_peer_auth_status_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### begin_session

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.begin_session(options: BeginSessionOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.BeginSession` returns `Result`.

SDK: [EOS_AntiCheatClient_BeginSession](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-begin-session)

Options: `BeginSessionOptions` ([EOS_AntiCheatClient_BeginSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-begin-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `mode` | [AntiCheatClientMode](./enums.md#anticheatclientmode) |  |

### end_session

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.end_session(options: EndSessionOptions = new()) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.EndSession` returns `Result`.

SDK: [EOS_AntiCheatClient_EndSession](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-end-session)

### get_module_build_id

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.get_module_build_id(options: GetModuleBuildIdOptions = new()) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.GetModuleBuildId` returns `GetModuleBuildIdResult`.

SDK: [EOS_AntiCheatClient_GetModuleBuildId](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-get-module-build-id)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `module_build_id` | int |

### get_persistent_setting

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.get_persistent_setting(options: GetPersistentSettingOptions) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.GetPersistentSetting` returns `GetPersistentSettingResult`.

SDK: [EOS_AntiCheatClient_GetPersistentSetting](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-get-persistent-setting)

Options: `GetPersistentSettingOptions` ([EOS_AntiCheatClient_GetPersistentSettingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-get-persistent-setting-options))

| Field | Type | Notes |
| --- | --- | --- |
| `setting` | [AntiCheatClientPersistentSetting](#anticheatclientpersistentsetting) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `is_default_value` | bool |
| `value_type` | int |
| `value` | Variant |

### get_protect_message_output_length

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.get_protect_message_output_length(options: GetProtectMessageOutputLengthOptions) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.GetProtectMessageOutputLength` returns `GetProtectMessageOutputLengthResult`.

SDK: [EOS_AntiCheatClient_GetProtectMessageOutputLength](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-get-protect-message-output-length)

Options: `GetProtectMessageOutputLengthOptions` ([EOS_AntiCheatClient_GetProtectMessageOutputLengthOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-get-protect-message-output-length-options))

| Field | Type | Notes |
| --- | --- | --- |
| `data_length_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `buffer_size_bytes` | int |

### get_system_config

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.get_system_config(options: GetSystemConfigOptions = new()) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.GetSystemConfig` returns `GetSystemConfigResult`.

SDK: [EOS_AntiCheatClient_GetSystemConfig](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-get-system-config)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `system_config` | AntiCheatCommonClientSystemConfig |

### get_system_requirement_status

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.get_system_requirement_status(options: GetSystemRequirementStatusOptions) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.GetSystemRequirementStatus` returns `GetSystemRequirementStatusResult`.

SDK: [EOS_AntiCheatClient_GetSystemRequirementStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-get-system-requirement-status)

Options: `GetSystemRequirementStatusOptions` ([EOS_AntiCheatClient_GetSystemRequirementStatusOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-get-system-requirement-status-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_system_config` | [AntiCheatCommonClientSystemConfig](./enums.md#anticheatcommonclientsystemconfig) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `requirement_status` | [AntiCheatClientSystemRequirementStatus](#anticheatclientsystemrequirementstatus) |
| `reason` | String |

### protect_message

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.protect_message(options: ProtectMessageOptions) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.ProtectMessage` returns `ProtectMessageResult`.

SDK: [EOS_AntiCheatClient_ProtectMessage](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-protect-message)

Options: `ProtectMessageOptions` ([EOS_AntiCheatClient_ProtectMessageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-protect-message-options))

| Field | Type | Notes |
| --- | --- | --- |
| `data` | PackedByteArray |  |
| `out_buffer_size_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `out_buffer` | PackedByteArray |
| `out_bytes_written` | int |

### receive_message_from_peer

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.receive_message_from_peer(options: ReceiveMessageFromPeerOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.ReceiveMessageFromPeer` returns `Result`.

SDK: [EOS_AntiCheatClient_ReceiveMessageFromPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-receive-message-from-peer)

Options: `ReceiveMessageFromPeerOptions` ([EOS_AntiCheatClient_ReceiveMessageFromPeerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-receive-message-from-peer-options))

| Field | Type | Notes |
| --- | --- | --- |
| `peer_handle` | String |  |
| `data` | PackedByteArray |  |

### receive_message_from_server

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.receive_message_from_server(options: ReceiveMessageFromServerOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.ReceiveMessageFromServer` returns `Result`.

SDK: [EOS_AntiCheatClient_ReceiveMessageFromServer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-receive-message-from-server)

Options: `ReceiveMessageFromServerOptions` ([EOS_AntiCheatClient_ReceiveMessageFromServerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-receive-message-from-server-options))

| Field | Type | Notes |
| --- | --- | --- |
| `data` | PackedByteArray |  |

### register_peer

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.register_peer(options: RegisterPeerOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.RegisterPeer` returns `Result`.

SDK: [EOS_AntiCheatClient_RegisterPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-register-peer)

Options: `RegisterPeerOptions` ([EOS_AntiCheatClient_RegisterPeerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-register-peer-options))

| Field | Type | Notes |
| --- | --- | --- |
| `peer_handle` | String |  |
| `client_type` | [AntiCheatCommonClientType](./enums.md#anticheatcommonclienttype) |  |
| `client_platform` | [AntiCheatCommonClientPlatform](./enums.md#anticheatcommonclientplatform) |  |
| `authentication_timeout` | int | defaults to 60 |
| `ip_address` | String | optional |
| `peer_product_user_id` | String |  |

### remove_notify_client_integrity_violated

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.remove_notify_client_integrity_violated(notification_id: int) -> void
```

C#: `AntiCheatClient.AntiCheatClientInterface.RemoveNotifyClientIntegrityViolated` returns `void`.

SDK: [EOS_AntiCheatClient_RemoveNotifyClientIntegrityViolated](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-remove-notify-client-integrity-violated)

### remove_notify_message_to_peer

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.remove_notify_message_to_peer(notification_id: int) -> void
```

C#: `AntiCheatClient.AntiCheatClientInterface.RemoveNotifyMessageToPeer` returns `void`.

SDK: [EOS_AntiCheatClient_RemoveNotifyMessageToPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-remove-notify-message-to-peer)

### remove_notify_message_to_server

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.remove_notify_message_to_server(notification_id: int) -> void
```

C#: `AntiCheatClient.AntiCheatClientInterface.RemoveNotifyMessageToServer` returns `void`.

SDK: [EOS_AntiCheatClient_RemoveNotifyMessageToServer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-remove-notify-message-to-server)

### remove_notify_peer_action_required

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.remove_notify_peer_action_required(notification_id: int) -> void
```

C#: `AntiCheatClient.AntiCheatClientInterface.RemoveNotifyPeerActionRequired` returns `void`.

SDK: [EOS_AntiCheatClient_RemoveNotifyPeerActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-remove-notify-peer-action-required)

### remove_notify_peer_auth_status_changed

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.remove_notify_peer_auth_status_changed(notification_id: int) -> void
```

C#: `AntiCheatClient.AntiCheatClientInterface.RemoveNotifyPeerAuthStatusChanged` returns `void`.

SDK: [EOS_AntiCheatClient_RemoveNotifyPeerAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-remove-notify-peer-auth-status-changed)

### reserved02

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.reserved02(options: Reserved02Options) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.Reserved02` returns `Result`.

SDK: [EOS_AntiCheatClient_Reserved02](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-reserved-02)

Options: `Reserved02Options` ([EOS_AntiCheatClient_Reserved02Options](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-reserved-02-options))

| Field | Type | Notes |
| --- | --- | --- |
| `reserved1` | int |  |
| `reserved2` | int |  |
| `reserved3` | int |  |

### set_persistent_setting

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.set_persistent_setting(options: SetPersistentSettingOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.SetPersistentSetting` returns `Result`.

SDK: [EOS_AntiCheatClient_SetPersistentSetting](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-set-persistent-setting)

Options: `SetPersistentSettingOptions` ([EOS_AntiCheatClient_SetPersistentSettingOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-set-persistent-setting-options))

| Field | Type | Notes |
| --- | --- | --- |
| `setting` | [AntiCheatClientPersistentSetting](#anticheatclientpersistentsetting) |  |
| `value` | Variant |  |

### unprotect_message

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.unprotect_message(options: UnprotectMessageOptions) -> Dictionary
```

C#: `AntiCheatClient.AntiCheatClientInterface.UnprotectMessage` returns `UnprotectMessageResult`.

SDK: [EOS_AntiCheatClient_UnprotectMessage](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-unprotect-message)

Options: `UnprotectMessageOptions` ([EOS_AntiCheatClient_UnprotectMessageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-unprotect-message-options))

| Field | Type | Notes |
| --- | --- | --- |
| `data` | PackedByteArray |  |
| `out_buffer_size_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `out_buffer` | PackedByteArray |
| `out_bytes_written` | int |

### unregister_peer

```gdscript
EOS.AntiCheatClient.AntiCheatClientInterface.unregister_peer(options: UnregisterPeerOptions) -> Result
```

C#: `AntiCheatClient.AntiCheatClientInterface.UnregisterPeer` returns `Result`.

SDK: [EOS_AntiCheatClient_UnregisterPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-unregister-peer)

Options: `UnregisterPeerOptions` ([EOS_AntiCheatClient_UnregisterPeerOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-client-unregister-peer-options))

| Field | Type | Notes |
| --- | --- | --- |
| `peer_handle` | String |  |

## Notifications

### anticheat_client_interface_client_integrity_violated

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatClient.AntiCheatClientInterface.ClientIntegrityViolated`.

SDK: [EOS_AntiCheatClient_AddNotifyClientIntegrityViolated](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-client-integrity-violated)

Subscribed when the platform is created, so connect to it without calling `add_notify_client_integrity_violated()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_client_interface_client_integrity_violated"]`.

| Key | Type |
| --- | --- |
| `violation_type` | int |
| `violation_message` | String |

### anticheat_client_interface_message_to_peer

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatClient.AntiCheatClientInterface.MessageToPeer`.

SDK: [EOS_AntiCheatClient_AddNotifyMessageToPeer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-message-to-peer)

Subscribed when the platform is created, so connect to it without calling `add_notify_message_to_peer()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_client_interface_message_to_peer"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `message_data` | PackedByteArray |

### anticheat_client_interface_message_to_server

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatClient.AntiCheatClientInterface.MessageToServer`.

SDK: [EOS_AntiCheatClient_AddNotifyMessageToServer](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-message-to-server)

Subscribed when the platform is created, so connect to it without calling `add_notify_message_to_server()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_client_interface_message_to_server"]`.

| Key | Type |
| --- | --- |
| `message_data` | PackedByteArray |

### anticheat_client_interface_peer_action_required

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatClient.AntiCheatClientInterface.PeerActionRequired`.

SDK: [EOS_AntiCheatClient_AddNotifyPeerActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-peer-action-required)

Subscribed when the platform is created, so connect to it without calling `add_notify_peer_action_required()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_client_interface_peer_action_required"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `client_action` | int |
| `action_reason_code` | int |
| `action_reason_details_string` | String |

### anticheat_client_interface_peer_auth_status_changed

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatClient.AntiCheatClientInterface.PeerAuthStatusChanged`.

SDK: [EOS_AntiCheatClient_AddNotifyPeerAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-client-add-notify-peer-auth-status-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_peer_auth_status_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_client_interface_peer_auth_status_changed"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `client_auth_status` | int |
