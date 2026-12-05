---
title: Sanctions
---

# Sanctions

GDScript: `EOS.Sanctions`. C#: `EOSG.Sanctions`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Reports and sanctions](../topics/low-level-features.md#reports-and-sanctions).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### SanctionAppealReason

SDK: [EOS_ESanctionAppealReason](https://dev.epicgames.com/docs/api-ref/enums/eos-e-sanction-appeal-reason)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `IncorrectSanction` | 1 |
| `CompromisedAccount` | 2 |
| `UnfairPunishment` | 3 |
| `AppealForForgiveness` | 4 |

## Functions

### copy_all_player_sanctions

```gdscript
EOS.Sanctions.SanctionsInterface.copy_all_player_sanctions(options: CopyAllPlayerSanctionsOptions) -> Array[Dictionary]
```

C#: `Sanctions.SanctionsInterface.CopyAllPlayerSanctions` returns `PlayerSanction[]`.

SDK: [EOS_Sanctions_CopyPlayerSanctionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-copy-player-sanction-by-index)

Calls `get_player_sanction_count`, then `copy_player_sanction_by_index` for each index, and returns every item, each a [Dictionary (EOS_Sanctions_PlayerSanction)](#eos_sanctions_playersanction). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllPlayerSanctionsOptions` ([EOS_Sanctions_CopyPlayerSanctionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-copy-player-sanction-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### copy_player_sanction_by_index

```gdscript
EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index(options: CopyPlayerSanctionByIndexOptions) -> Dictionary
```

C#: `Sanctions.SanctionsInterface.CopyPlayerSanctionByIndex` returns `CopyPlayerSanctionByIndexResult`.

SDK: [EOS_Sanctions_CopyPlayerSanctionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-copy-player-sanction-by-index)

Options: `CopyPlayerSanctionByIndexOptions` ([EOS_Sanctions_CopyPlayerSanctionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-copy-player-sanction-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `sanction_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `sanction` | [Dictionary (EOS_Sanctions_PlayerSanction)](#eos_sanctions_playersanction) |

### create_player_sanction_appeal

```gdscript
EOS.Sanctions.SanctionsInterface.create_player_sanction_appeal(options: CreatePlayerSanctionAppealOptions) -> EOSGRequest
```

C#: `Sanctions.SanctionsInterface.CreatePlayerSanctionAppeal` returns `Request<CreatePlayerSanctionAppealResult>`.

SDK: [EOS_Sanctions_CreatePlayerSanctionAppeal](https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-create-player-sanction-appeal)

Options: `CreatePlayerSanctionAppealOptions` ([EOS_Sanctions_CreatePlayerSanctionAppealOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-create-player-sanction-appeal-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `reason` | [SanctionAppealReason](#sanctionappealreason) |  |
| `reference_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `reference_id` | String |

### get_player_sanction_count

```gdscript
EOS.Sanctions.SanctionsInterface.get_player_sanction_count(options: GetPlayerSanctionCountOptions) -> int
```

C#: `Sanctions.SanctionsInterface.GetPlayerSanctionCount` returns `long`.

SDK: [EOS_Sanctions_GetPlayerSanctionCount](https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-get-player-sanction-count)

Options: `GetPlayerSanctionCountOptions` ([EOS_Sanctions_GetPlayerSanctionCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-get-player-sanction-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### query_active_player_sanctions

```gdscript
EOS.Sanctions.SanctionsInterface.query_active_player_sanctions(options: QueryActivePlayerSanctionsOptions) -> EOSGRequest
```

C#: `Sanctions.SanctionsInterface.QueryActivePlayerSanctions` returns `Request<QueryActivePlayerSanctionsResult>`.

SDK: [EOS_Sanctions_QueryActivePlayerSanctions](https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-query-active-player-sanctions)

Options: `QueryActivePlayerSanctionsOptions` ([EOS_Sanctions_QueryActivePlayerSanctionsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-query-active-player-sanctions-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Sanctions_PlayerSanction

SDK: [EOS_Sanctions_PlayerSanction](https://dev.epicgames.com/docs/api-ref/structs/eos-sanctions-player-sanction)

| Key | Type |
| --- | --- |
| `time_placed` | int |
| `action` | String |
| `time_expires` | int |
| `reference_id` | String |
