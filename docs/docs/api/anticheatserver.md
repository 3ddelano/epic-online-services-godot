---
title: AntiCheatServer
---

# AntiCheatServer

GDScript: `EOS.AntiCheatServer`. C#: `EOSG.AntiCheatServer`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Anti-cheat](../topics/low-level-features.md#anti-cheat).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Functions

### add_notify_client_action_required

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.add_notify_client_action_required(options: AddNotifyClientActionRequiredOptions = new()) -> int
```

C#: `AntiCheatServer.AntiCheatServerInterface.AddNotifyClientActionRequired` returns `long`.

SDK: [EOS_AntiCheatServer_AddNotifyClientActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-client-action-required)

Emits [`anticheat_server_interface_client_action_required`](#anticheat_server_interface_client_action_required) on each event until the returned id is passed to [`remove_notify_client_action_required()`](#remove_notify_client_action_required).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_server_interface_client_action_required"`, to [`remove_notify_client_action_required()`](#remove_notify_client_action_required). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_client_auth_status_changed

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.add_notify_client_auth_status_changed(options: AddNotifyClientAuthStatusChangedOptions = new()) -> int
```

C#: `AntiCheatServer.AntiCheatServerInterface.AddNotifyClientAuthStatusChanged` returns `long`.

SDK: [EOS_AntiCheatServer_AddNotifyClientAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-client-auth-status-changed)

Emits [`anticheat_server_interface_client_auth_status_changed`](#anticheat_server_interface_client_auth_status_changed) on each event until the returned id is passed to [`remove_notify_client_auth_status_changed()`](#remove_notify_client_auth_status_changed).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_server_interface_client_auth_status_changed"`, to [`remove_notify_client_auth_status_changed()`](#remove_notify_client_auth_status_changed). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### add_notify_message_to_client

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.add_notify_message_to_client(options: AddNotifyMessageToClientOptions = new()) -> int
```

C#: `AntiCheatServer.AntiCheatServerInterface.AddNotifyMessageToClient` returns `long`.

SDK: [EOS_AntiCheatServer_AddNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-message-to-client)

Emits [`anticheat_server_interface_message_to_client`](#anticheat_server_interface_message_to_client) on each event until the returned id is passed to [`remove_notify_message_to_client()`](#remove_notify_message_to_client).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"anticheat_server_interface_message_to_client"`, to [`remove_notify_message_to_client()`](#remove_notify_message_to_client). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### begin_session

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.begin_session(options: BeginSessionOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.BeginSession` returns `Result`.

SDK: [EOS_AntiCheatServer_BeginSession](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-begin-session)

Options: `BeginSessionOptions` ([EOS_AntiCheatServer_BeginSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-begin-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user, optional |
| `register_timeout_seconds` | int | defaults to 60 |
| `server_name` | String | optional |
| `enable_gameplay_data` | bool |  |

### end_session

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.end_session(options: EndSessionOptions = new()) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.EndSession` returns `Result`.

SDK: [EOS_AntiCheatServer_EndSession](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-end-session)

### get_protect_message_output_length

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.get_protect_message_output_length(options: GetProtectMessageOutputLengthOptions) -> Dictionary
```

C#: `AntiCheatServer.AntiCheatServerInterface.GetProtectMessageOutputLength` returns `GetProtectMessageOutputLengthResult`.

SDK: [EOS_AntiCheatServer_GetProtectMessageOutputLength](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-get-protect-message-output-length)

Options: `GetProtectMessageOutputLengthOptions` ([EOS_AntiCheatServer_GetProtectMessageOutputLengthOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-get-protect-message-output-length-options))

| Field | Type | Notes |
| --- | --- | --- |
| `data_length_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `buffer_size_bytes` | int |

### log_event

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_event(options: LogEventOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogEvent` returns `Result`.

SDK: [EOS_AntiCheatServer_LogEvent](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-event)

Options: `LogEventOptions` ([EOS_AntiCheatCommon_LogEventOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-event-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `event_id` | int |  |
| `params` | Array of Variant |  |

### log_game_round_end

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_game_round_end(options: LogGameRoundEndOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogGameRoundEnd` returns `Result`.

SDK: [EOS_AntiCheatServer_LogGameRoundEnd](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-game-round-end)

Options: `LogGameRoundEndOptions` ([EOS_AntiCheatCommon_LogGameRoundEndOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-game-round-end-options))

| Field | Type | Notes |
| --- | --- | --- |
| `winning_team_id` | int |  |

### log_game_round_start

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_game_round_start(options: LogGameRoundStartOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogGameRoundStart` returns `Result`.

SDK: [EOS_AntiCheatServer_LogGameRoundStart](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-game-round-start)

Options: `LogGameRoundStartOptions` ([EOS_AntiCheatCommon_LogGameRoundStartOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-game-round-start-options))

| Field | Type | Notes |
| --- | --- | --- |
| `session_identifier` | String | optional |
| `level_name` | String | optional |
| `mode_name` | String | optional |
| `round_time_seconds` | int |  |
| `competition_type` | [AntiCheatCommonGameRoundCompetitionType](./enums.md#anticheatcommongameroundcompetitiontype) |  |

### log_player_despawn

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_despawn(options: LogPlayerDespawnOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerDespawn` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerDespawn](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-despawn)

Options: `LogPlayerDespawnOptions` ([EOS_AntiCheatCommon_LogPlayerDespawnOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-despawn-options))

| Field | Type | Notes |
| --- | --- | --- |
| `despawned_player_handle` | String |  |

### log_player_revive

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_revive(options: LogPlayerReviveOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerRevive` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerRevive](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-revive)

Options: `LogPlayerReviveOptions` ([EOS_AntiCheatCommon_LogPlayerReviveOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-revive-options))

| Field | Type | Notes |
| --- | --- | --- |
| `revived_player_handle` | String |  |
| `reviver_player_handle` | String |  |

### log_player_spawn

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_spawn(options: LogPlayerSpawnOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerSpawn` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerSpawn](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-spawn)

Options: `LogPlayerSpawnOptions` ([EOS_AntiCheatCommon_LogPlayerSpawnOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-spawn-options))

| Field | Type | Notes |
| --- | --- | --- |
| `spawned_player_handle` | String |  |
| `team_id` | int |  |
| `character_id` | int |  |

### log_player_take_damage

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_take_damage(options: LogPlayerTakeDamageOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerTakeDamage` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerTakeDamage](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-take-damage)

Options: `LogPlayerTakeDamageOptions` ([EOS_AntiCheatCommon_LogPlayerTakeDamageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-take-damage-options))

| Field | Type | Notes |
| --- | --- | --- |
| `victim_player_handle` | String |  |
| `victim_player_position` | Vector3 |  |
| `victim_player_view_rotation` | Quaternion |  |
| `attacker_player_handle` | String |  |
| `attacker_player_position` | Vector3 | optional |
| `attacker_player_view_rotation` | Quaternion | optional |
| `is_hitscan_attack` | bool |  |
| `has_line_of_sight` | bool |  |
| `is_critical_hit` | bool |  |
| `damage_taken` | float |  |
| `health_remaining` | float |  |
| `damage_source` | [AntiCheatCommonPlayerTakeDamageSource](./enums.md#anticheatcommonplayertakedamagesource) |  |
| `damage_type` | [AntiCheatCommonPlayerTakeDamageType](./enums.md#anticheatcommonplayertakedamagetype) |  |
| `damage_result` | [AntiCheatCommonPlayerTakeDamageResult](./enums.md#anticheatcommonplayertakedamageresult) |  |
| `player_use_weapon_data` | [Dictionary (EOS_AntiCheatCommon_LogPlayerUseWeaponData)](#eos_anticheatcommon_logplayeruseweapondata) | optional |
| `time_since_player_use_weapon_ms` | int |  |
| `damage_position` | Vector3 | optional |
| `attacker_player_view_position` | Vector3 | optional |

### log_player_tick

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_tick(options: LogPlayerTickOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerTick` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerTick](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-tick)

Options: `LogPlayerTickOptions` ([EOS_AntiCheatCommon_LogPlayerTickOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-tick-options))

| Field | Type | Notes |
| --- | --- | --- |
| `player_handle` | String |  |
| `player_position` | Vector3 |  |
| `player_view_rotation` | Quaternion |  |
| `is_player_view_zoomed` | bool |  |
| `player_health` | float |  |
| `player_movement_state` | [AntiCheatCommonPlayerMovementState](./enums.md#anticheatcommonplayermovementstate) |  |
| `player_view_position` | Vector3 |  |

### log_player_use_ability

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_use_ability(options: LogPlayerUseAbilityOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerUseAbility` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerUseAbility](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-use-ability)

Options: `LogPlayerUseAbilityOptions` ([EOS_AntiCheatCommon_LogPlayerUseAbilityOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-use-ability-options))

| Field | Type | Notes |
| --- | --- | --- |
| `player_handle` | String |  |
| `ability_id` | int |  |
| `ability_duration_ms` | int |  |
| `ability_cooldown_ms` | int |  |

### log_player_use_weapon

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.log_player_use_weapon(options: LogPlayerUseWeaponOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.LogPlayerUseWeapon` returns `Result`.

SDK: [EOS_AntiCheatServer_LogPlayerUseWeapon](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-log-player-use-weapon)

Options: `LogPlayerUseWeaponOptions` ([EOS_AntiCheatCommon_LogPlayerUseWeaponOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-use-weapon-options))

| Field | Type | Notes |
| --- | --- | --- |
| `use_weapon_data` | [Dictionary (EOS_AntiCheatCommon_LogPlayerUseWeaponData)](#eos_anticheatcommon_logplayeruseweapondata) |  |

### protect_message

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.protect_message(options: ProtectMessageOptions) -> Dictionary
```

C#: `AntiCheatServer.AntiCheatServerInterface.ProtectMessage` returns `ProtectMessageResult`.

SDK: [EOS_AntiCheatServer_ProtectMessage](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-protect-message)

Options: `ProtectMessageOptions` ([EOS_AntiCheatServer_ProtectMessageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-protect-message-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `data` | PackedByteArray |  |
| `out_buffer_size_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `out_buffer` | PackedByteArray |
| `out_bytes_written` | int |

### receive_message_from_client

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.receive_message_from_client(options: ReceiveMessageFromClientOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.ReceiveMessageFromClient` returns `Result`.

SDK: [EOS_AntiCheatServer_ReceiveMessageFromClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-receive-message-from-client)

Options: `ReceiveMessageFromClientOptions` ([EOS_AntiCheatServer_ReceiveMessageFromClientOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-receive-message-from-client-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `data` | PackedByteArray |  |

### register_client

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.register_client(options: RegisterClientOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.RegisterClient` returns `Result`.

SDK: [EOS_AntiCheatServer_RegisterClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-register-client)

Options: `RegisterClientOptions` ([EOS_AntiCheatServer_RegisterClientOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-register-client-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `client_type` | [AntiCheatCommonClientType](./enums.md#anticheatcommonclienttype) |  |
| `client_platform` | [AntiCheatCommonClientPlatform](./enums.md#anticheatcommonclientplatform) |  |
| `ip_address` | String | optional |
| `user_id` | String |  |
| `required_system_config` | [AntiCheatCommonClientSystemConfig](./enums.md#anticheatcommonclientsystemconfig) |  |

### register_event

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.register_event(options: RegisterEventOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.RegisterEvent` returns `Result`.

SDK: [EOS_AntiCheatServer_RegisterEvent](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-register-event)

Options: `RegisterEventOptions` ([EOS_AntiCheatCommon_RegisterEventOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-register-event-options))

| Field | Type | Notes |
| --- | --- | --- |
| `event_id` | int |  |
| `event_name` | String |  |
| `event_type` | [AntiCheatCommonEventType](./enums.md#anticheatcommoneventtype) |  |
| `param_defs` | [Array of Dictionary (EOS_AntiCheatCommon_RegisterEventParamDef)](#eos_anticheatcommon_registereventparamdef) |  |

### remove_notify_client_action_required

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.remove_notify_client_action_required(notification_id: int) -> void
```

C#: `AntiCheatServer.AntiCheatServerInterface.RemoveNotifyClientActionRequired` returns `void`.

SDK: [EOS_AntiCheatServer_RemoveNotifyClientActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-remove-notify-client-action-required)

### remove_notify_client_auth_status_changed

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.remove_notify_client_auth_status_changed(notification_id: int) -> void
```

C#: `AntiCheatServer.AntiCheatServerInterface.RemoveNotifyClientAuthStatusChanged` returns `void`.

SDK: [EOS_AntiCheatServer_RemoveNotifyClientAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-remove-notify-client-auth-status-changed)

### remove_notify_message_to_client

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.remove_notify_message_to_client(notification_id: int) -> void
```

C#: `AntiCheatServer.AntiCheatServerInterface.RemoveNotifyMessageToClient` returns `void`.

SDK: [EOS_AntiCheatServer_RemoveNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-remove-notify-message-to-client)

### set_client_details

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.set_client_details(options: SetClientDetailsOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.SetClientDetails` returns `Result`.

SDK: [EOS_AntiCheatServer_SetClientDetails](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-set-client-details)

Options: `SetClientDetailsOptions` ([EOS_AntiCheatCommon_SetClientDetailsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-set-client-details-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `client_flags` | [AntiCheatCommonClientFlags](./enums.md#anticheatcommonclientflags) |  |
| `client_input_method` | [AntiCheatCommonClientInput](./enums.md#anticheatcommonclientinput) |  |

### set_client_network_state

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.set_client_network_state(options: SetClientNetworkStateOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.SetClientNetworkState` returns `Result`.

SDK: [EOS_AntiCheatServer_SetClientNetworkState](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-set-client-network-state)

Options: `SetClientNetworkStateOptions` ([EOS_AntiCheatServer_SetClientNetworkStateOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-set-client-network-state-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `is_network_active` | bool |  |

### set_game_session_id

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.set_game_session_id(options: SetGameSessionIdOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.SetGameSessionId` returns `Result`.

SDK: [EOS_AntiCheatServer_SetGameSessionId](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-set-game-session-id)

Options: `SetGameSessionIdOptions` ([EOS_AntiCheatCommon_SetGameSessionIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-set-game-session-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `game_session_id` | String |  |

### unprotect_message

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.unprotect_message(options: UnprotectMessageOptions) -> Dictionary
```

C#: `AntiCheatServer.AntiCheatServerInterface.UnprotectMessage` returns `UnprotectMessageResult`.

SDK: [EOS_AntiCheatServer_UnprotectMessage](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-unprotect-message)

Options: `UnprotectMessageOptions` ([EOS_AntiCheatServer_UnprotectMessageOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-unprotect-message-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |
| `data` | PackedByteArray |  |
| `out_buffer_size_bytes` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `out_buffer` | PackedByteArray |
| `out_bytes_written` | int |

### unregister_client

```gdscript
EOS.AntiCheatServer.AntiCheatServerInterface.unregister_client(options: UnregisterClientOptions) -> Result
```

C#: `AntiCheatServer.AntiCheatServerInterface.UnregisterClient` returns `Result`.

SDK: [EOS_AntiCheatServer_UnregisterClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-unregister-client)

Options: `UnregisterClientOptions` ([EOS_AntiCheatServer_UnregisterClientOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-server-unregister-client-options))

| Field | Type | Notes |
| --- | --- | --- |
| `client_handle` | String |  |

## Notifications

### anticheat_server_interface_client_action_required

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatServer.AntiCheatServerInterface.ClientActionRequired`.

SDK: [EOS_AntiCheatServer_AddNotifyClientActionRequired](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-client-action-required)

Subscribed when the platform is created, so connect to it without calling `add_notify_client_action_required()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_server_interface_client_action_required"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `client_action` | int |
| `action_reason_code` | int |
| `action_reason_details_string` | String |

### anticheat_server_interface_client_auth_status_changed

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatServer.AntiCheatServerInterface.ClientAuthStatusChanged`.

SDK: [EOS_AntiCheatServer_AddNotifyClientAuthStatusChanged](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-client-auth-status-changed)

Subscribed when the platform is created, so connect to it without calling `add_notify_client_auth_status_changed()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_server_interface_client_auth_status_changed"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `client_auth_status` | int |

### anticheat_server_interface_message_to_client

Signal on [`IEOS`](./ieos.md). C#: event `AntiCheatServer.AntiCheatServerInterface.MessageToClient`.

SDK: [EOS_AntiCheatServer_AddNotifyMessageToClient](https://dev.epicgames.com/docs/api-ref/functions/eos-anti-cheat-server-add-notify-message-to-client)

Subscribed when the platform is created, so connect to it without calling `add_notify_message_to_client()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["anticheat_server_interface_message_to_client"]`.

| Key | Type |
| --- | --- |
| `client_handle` | String |
| `message_data` | PackedByteArray |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_AntiCheatCommon_LogPlayerUseWeaponData

SDK: [EOS_AntiCheatCommon_LogPlayerUseWeaponData](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-log-player-use-weapon-data)

| Key | Type |
| --- | --- |
| `player_handle` | String |
| `player_position` | Vector3 |
| `player_view_rotation` | Quaternion |
| `is_player_view_zoomed` | bool |
| `is_melee_attack` | bool |
| `weapon_name` | String |

### EOS_AntiCheatCommon_RegisterEventParamDef

SDK: [EOS_AntiCheatCommon_RegisterEventParamDef](https://dev.epicgames.com/docs/api-ref/structs/eos-anti-cheat-common-register-event-param-def)

| Key | Type |
| --- | --- |
| `param_name` | String |
| `param_type` | [AntiCheatCommonEventParamType](./enums.md#anticheatcommoneventparamtype) |
