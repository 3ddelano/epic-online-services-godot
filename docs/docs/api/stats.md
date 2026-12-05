---
title: Stats
---

# Stats

GDScript: `EOS.Stats`. C#: `EOSG.Stats`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HStats](../heos/hstats.md), [HLeaderboards](../heos/hleaderboards.md). Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `STATS_TIME_UNDEFINED` | int | `-1` |

## Functions

### copy_all_stats

```gdscript
EOS.Stats.StatsInterface.copy_all_stats(options: CopyAllStatsOptions) -> Array[Dictionary]
```

C#: `Stats.StatsInterface.CopyAllStats` returns `Stat[]`.

SDK: [EOS_Stats_CopyStatByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-copy-stat-by-index)

Calls `get_stats_count`, then `copy_stat_by_index` for each index, and returns every item, each a [Dictionary (EOS_Stats_Stat)](#eos_stats_stat). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllStatsOptions` ([EOS_Stats_CopyStatByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-copy-stat-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### copy_stat_by_index

```gdscript
EOS.Stats.StatsInterface.copy_stat_by_index(options: CopyStatByIndexOptions) -> Dictionary
```

C#: `Stats.StatsInterface.CopyStatByIndex` returns `CopyStatByIndexResult`.

SDK: [EOS_Stats_CopyStatByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-copy-stat-by-index)

Options: `CopyStatByIndexOptions` ([EOS_Stats_CopyStatByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-copy-stat-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `stat_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `stat` | [Dictionary (EOS_Stats_Stat)](#eos_stats_stat) |

### copy_stat_by_name

```gdscript
EOS.Stats.StatsInterface.copy_stat_by_name(options: CopyStatByNameOptions) -> Dictionary
```

C#: `Stats.StatsInterface.CopyStatByName` returns `CopyStatByNameResult`.

SDK: [EOS_Stats_CopyStatByName](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-copy-stat-by-name)

Options: `CopyStatByNameOptions` ([EOS_Stats_CopyStatByNameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-copy-stat-by-name-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |
| `name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `stat` | [Dictionary (EOS_Stats_Stat)](#eos_stats_stat) |

### get_stats_count

```gdscript
EOS.Stats.StatsInterface.get_stats_count(options: GetStatsCountOptions) -> int
```

C#: `Stats.StatsInterface.GetStatsCount` returns `long`.

SDK: [EOS_Stats_GetStatsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-get-stats-count)

Options: `GetStatsCountOptions` ([EOS_Stats_GetStatCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-get-stat-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `target_user_id` | String | defaults to the local user |

### ingest_stat

```gdscript
EOS.Stats.StatsInterface.ingest_stat(options: IngestStatOptions) -> EOSGRequest
```

C#: `Stats.StatsInterface.IngestStat` returns `Request<IngestStatResult>`.

SDK: [EOS_Stats_IngestStat](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-ingest-stat)

Options: `IngestStatOptions` ([EOS_Stats_IngestStatOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-ingest-stat-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `stats` | [Array of Dictionary (EOS_Stats_IngestData)](#eos_stats_ingestdata) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

### query_stats

```gdscript
EOS.Stats.StatsInterface.query_stats(options: QueryStatsOptions) -> EOSGRequest
```

C#: `Stats.StatsInterface.QueryStats` returns `Request<QueryStatsResult>`.

SDK: [EOS_Stats_QueryStats](https://dev.epicgames.com/docs/api-ref/functions/eos-stats-query-stats)

Options: `QueryStatsOptions` ([EOS_Stats_QueryStatsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-query-stats-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `start_time` | int | defaults to STATS_TIME_UNDEFINED |
| `end_time` | int | defaults to STATS_TIME_UNDEFINED |
| `target_user_id` | String | defaults to the local user |
| `stat_names` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Stats_IngestData

SDK: [EOS_Stats_IngestData](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-ingest-data)

| Key | Type |
| --- | --- |
| `stat_name` | String |
| `ingest_amount` | int |

### EOS_Stats_Stat

SDK: [EOS_Stats_Stat](https://dev.epicgames.com/docs/api-ref/structs/eos-stats-stat)

| Key | Type |
| --- | --- |
| `name` | String |
| `start_time` | int |
| `end_time` | int |
| `value` | int |
