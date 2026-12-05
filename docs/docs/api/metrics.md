---
title: Metrics
---

# Metrics

GDScript: `EOS.Metrics`. C#: `EOSG.Metrics`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Other interfaces](../topics/low-level-features.md#other-interfaces).

## Enums

### MetricsAccountIdType

SDK: [EOS_EMetricsAccountIdType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-metrics-account-id-type)

| Name | Value |
| --- | --- |
| `Epic` | 0 |
| `External` | 1 |

### UserControllerType

SDK: [EOS_EUserControllerType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-user-controller-type)

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `MouseKeyboard` | 1 |
| `GamepadControl` | 2 |
| `TouchControl` | 3 |

## Functions

### begin_player_session

```gdscript
EOS.Metrics.MetricsInterface.begin_player_session(options: BeginPlayerSessionOptions) -> Result
```

C#: `Metrics.MetricsInterface.BeginPlayerSession` returns `Result`.

SDK: [EOS_Metrics_BeginPlayerSession](https://dev.epicgames.com/docs/api-ref/functions/eos-metrics-begin-player-session)

Options: `BeginPlayerSessionOptions` ([EOS_Metrics_BeginPlayerSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-metrics-begin-player-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `account_id_type` | [MetricsAccountIdType](#metricsaccountidtype) |  |
| `account_id` | String |  |
| `display_name` | String |  |
| `controller_type` | [UserControllerType](#usercontrollertype) |  |
| `server_ip` | String | optional |
| `game_session_id` | String | optional |

### end_player_session

```gdscript
EOS.Metrics.MetricsInterface.end_player_session(options: EndPlayerSessionOptions) -> Result
```

C#: `Metrics.MetricsInterface.EndPlayerSession` returns `Result`.

SDK: [EOS_Metrics_EndPlayerSession](https://dev.epicgames.com/docs/api-ref/functions/eos-metrics-end-player-session)

Options: `EndPlayerSessionOptions` ([EOS_Metrics_EndPlayerSessionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-metrics-end-player-session-options))

| Field | Type | Notes |
| --- | --- | --- |
| `account_id_type` | [MetricsAccountIdType](#metricsaccountidtype) |  |
| `account_id` | String |  |
