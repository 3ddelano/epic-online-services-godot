---
title: Leaderboards
---

# Leaderboards

GDScript: `EOS.Leaderboards`. C#: `EOSG.Leaderboards`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HStats](../heos/hstats.md), [HLeaderboards](../heos/hleaderboards.md). Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### LeaderboardAggregation

SDK: [EOS_ELeaderboardAggregation](https://dev.epicgames.com/docs/api-ref/enums/eos-e-leaderboard-aggregation)

| Name | Value |
| --- | --- |
| `Min` | 0 |
| `Max` | 1 |
| `Sum` | 2 |
| `Latest` | 3 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `LEADERBOARD_TIME_UNDEFINED` | int | `-1` |

## Functions

### copy_all_leaderboard_definitions

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_all_leaderboard_definitions(options: CopyAllLeaderboardDefinitionsOptions = new()) -> Array[Dictionary]
```

C#: `Leaderboards.LeaderboardsInterface.CopyAllLeaderboardDefinitions` returns `Definition[]`.

SDK: [EOS_Leaderboards_CopyLeaderboardDefinitionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-definition-by-index)

Calls `get_leaderboard_definition_count`, then `copy_leaderboard_definition_by_index` for each index, and returns every item, each a [Dictionary (EOS_Leaderboards_Definition)](#eos_leaderboards_definition). An item the SDK fails to copy is left out with a warning.

### copy_all_leaderboard_records

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_all_leaderboard_records(options: CopyAllLeaderboardRecordsOptions = new()) -> Array[Dictionary]
```

C#: `Leaderboards.LeaderboardsInterface.CopyAllLeaderboardRecords` returns `LeaderboardRecord[]`.

SDK: [EOS_Leaderboards_CopyLeaderboardRecordByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-record-by-index)

Calls `get_leaderboard_record_count`, then `copy_leaderboard_record_by_index` for each index, and returns every item, each a [Dictionary (EOS_Leaderboards_LeaderboardRecord)](#eos_leaderboards_leaderboardrecord). An item the SDK fails to copy is left out with a warning.

### copy_all_leaderboard_user_scores

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_all_leaderboard_user_scores(options: CopyAllLeaderboardUserScoresOptions) -> Array[Dictionary]
```

C#: `Leaderboards.LeaderboardsInterface.CopyAllLeaderboardUserScores` returns `LeaderboardUserScore[]`.

SDK: [EOS_Leaderboards_CopyLeaderboardUserScoreByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-user-score-by-index)

Calls `get_leaderboard_user_score_count`, then `copy_leaderboard_user_score_by_index` for each index, and returns every item, each a [Dictionary (EOS_Leaderboards_LeaderboardUserScore)](#eos_leaderboards_leaderboarduserscore). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllLeaderboardUserScoresOptions` ([EOS_Leaderboards_CopyLeaderboardUserScoreByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-user-score-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `stat_name` | String |  |

### copy_leaderboard_definition_by_index

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_index(options: CopyLeaderboardDefinitionByIndexOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardDefinitionByIndex` returns `CopyLeaderboardDefinitionByIndexResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardDefinitionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-definition-by-index)

Options: `CopyLeaderboardDefinitionByIndexOptions` ([EOS_Leaderboards_CopyLeaderboardDefinitionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-definition-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `leaderboard_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_definition` | [Dictionary (EOS_Leaderboards_Definition)](#eos_leaderboards_definition) |

### copy_leaderboard_definition_by_leaderboard_id

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_leaderboard_id(options: CopyLeaderboardDefinitionByLeaderboardIdOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardDefinitionByLeaderboardId` returns `CopyLeaderboardDefinitionByLeaderboardIdResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardDefinitionByLeaderboardId](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-definition-by-leaderboard-id)

Options: `CopyLeaderboardDefinitionByLeaderboardIdOptions` ([EOS_Leaderboards_CopyLeaderboardDefinitionByLeaderboardIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-definition-by-leaderboard-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `leaderboard_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_definition` | [Dictionary (EOS_Leaderboards_Definition)](#eos_leaderboards_definition) |

### copy_leaderboard_record_by_index

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_index(options: CopyLeaderboardRecordByIndexOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardRecordByIndex` returns `CopyLeaderboardRecordByIndexResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardRecordByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-record-by-index)

Options: `CopyLeaderboardRecordByIndexOptions` ([EOS_Leaderboards_CopyLeaderboardRecordByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-record-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `leaderboard_record_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_record` | [Dictionary (EOS_Leaderboards_LeaderboardRecord)](#eos_leaderboards_leaderboardrecord) |

### copy_leaderboard_record_by_user_id

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_user_id(options: CopyLeaderboardRecordByUserIdOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardRecordByUserId` returns `CopyLeaderboardRecordByUserIdResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardRecordByUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-record-by-user-id)

Options: `CopyLeaderboardRecordByUserIdOptions` ([EOS_Leaderboards_CopyLeaderboardRecordByUserIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-record-by-user-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_record` | [Dictionary (EOS_Leaderboards_LeaderboardRecord)](#eos_leaderboards_leaderboardrecord) |

### copy_leaderboard_user_score_by_index

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_user_score_by_index(options: CopyLeaderboardUserScoreByIndexOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardUserScoreByIndex` returns `CopyLeaderboardUserScoreByIndexResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardUserScoreByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-user-score-by-index)

Options: `CopyLeaderboardUserScoreByIndexOptions` ([EOS_Leaderboards_CopyLeaderboardUserScoreByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-user-score-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `leaderboard_user_score_index` | int |  |
| `stat_name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_user_score` | [Dictionary (EOS_Leaderboards_LeaderboardUserScore)](#eos_leaderboards_leaderboarduserscore) |

### copy_leaderboard_user_score_by_user_id

```gdscript
EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_user_score_by_user_id(options: CopyLeaderboardUserScoreByUserIdOptions) -> Dictionary
```

C#: `Leaderboards.LeaderboardsInterface.CopyLeaderboardUserScoreByUserId` returns `CopyLeaderboardUserScoreByUserIdResult`.

SDK: [EOS_Leaderboards_CopyLeaderboardUserScoreByUserId](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-copy-leaderboard-user-score-by-user-id)

Options: `CopyLeaderboardUserScoreByUserIdOptions` ([EOS_Leaderboards_CopyLeaderboardUserScoreByUserIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-copy-leaderboard-user-score-by-user-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `user_id` | String | defaults to the local user |
| `stat_name` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_user_score` | [Dictionary (EOS_Leaderboards_LeaderboardUserScore)](#eos_leaderboards_leaderboarduserscore) |

### get_leaderboard_definition_count

```gdscript
EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_definition_count(options: GetLeaderboardDefinitionCountOptions = new()) -> int
```

C#: `Leaderboards.LeaderboardsInterface.GetLeaderboardDefinitionCount` returns `long`.

SDK: [EOS_Leaderboards_GetLeaderboardDefinitionCount](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-get-leaderboard-definition-count)

### get_leaderboard_record_count

```gdscript
EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_record_count(options: GetLeaderboardRecordCountOptions = new()) -> int
```

C#: `Leaderboards.LeaderboardsInterface.GetLeaderboardRecordCount` returns `long`.

SDK: [EOS_Leaderboards_GetLeaderboardRecordCount](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-get-leaderboard-record-count)

### get_leaderboard_user_score_count

```gdscript
EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_user_score_count(options: GetLeaderboardUserScoreCountOptions) -> int
```

C#: `Leaderboards.LeaderboardsInterface.GetLeaderboardUserScoreCount` returns `long`.

SDK: [EOS_Leaderboards_GetLeaderboardUserScoreCount](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-get-leaderboard-user-score-count)

Options: `GetLeaderboardUserScoreCountOptions` ([EOS_Leaderboards_GetLeaderboardUserScoreCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-get-leaderboard-user-score-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `stat_name` | String |  |

### query_leaderboard_definitions

```gdscript
EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_definitions(options: QueryLeaderboardDefinitionsOptions) -> EOSGRequest
```

C#: `Leaderboards.LeaderboardsInterface.QueryLeaderboardDefinitions` returns `Request<QueryLeaderboardDefinitionsResult>`.

SDK: [EOS_Leaderboards_QueryLeaderboardDefinitions](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-query-leaderboard-definitions)

Options: `QueryLeaderboardDefinitionsOptions` ([EOS_Leaderboards_QueryLeaderboardDefinitionsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-query-leaderboard-definitions-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `start_time` | int | defaults to LEADERBOARD_TIME_UNDEFINED |
| `end_time` | int | defaults to LEADERBOARD_TIME_UNDEFINED |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### query_leaderboard_ranks

```gdscript
EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_ranks(options: QueryLeaderboardRanksOptions) -> EOSGRequest
```

C#: `Leaderboards.LeaderboardsInterface.QueryLeaderboardRanks` returns `Request<QueryLeaderboardRanksResult>`.

SDK: [EOS_Leaderboards_QueryLeaderboardRanks](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-query-leaderboard-ranks)

Options: `QueryLeaderboardRanksOptions` ([EOS_Leaderboards_QueryLeaderboardRanksOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-query-leaderboard-ranks-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `leaderboard_id` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `leaderboard_id` | String |

### query_leaderboard_user_scores

```gdscript
EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_user_scores(options: QueryLeaderboardUserScoresOptions) -> EOSGRequest
```

C#: `Leaderboards.LeaderboardsInterface.QueryLeaderboardUserScores` returns `Request<QueryLeaderboardUserScoresResult>`.

SDK: [EOS_Leaderboards_QueryLeaderboardUserScores](https://dev.epicgames.com/docs/api-ref/functions/eos-leaderboards-query-leaderboard-user-scores)

Options: `QueryLeaderboardUserScoresOptions` ([EOS_Leaderboards_QueryLeaderboardUserScoresOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-query-leaderboard-user-scores-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `start_time` | int | defaults to LEADERBOARD_TIME_UNDEFINED |
| `end_time` | int | defaults to LEADERBOARD_TIME_UNDEFINED |
| `user_ids` | PackedStringArray |  |
| `stat_info` | [Array of Dictionary (EOS_Leaderboards_UserScoresQueryStatInfo)](#eos_leaderboards_userscoresquerystatinfo) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Leaderboards_Definition

SDK: [EOS_Leaderboards_Definition](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-definition)

| Key | Type |
| --- | --- |
| `leaderboard_id` | String |
| `stat_name` | String |
| `aggregation` | [LeaderboardAggregation](#leaderboardaggregation) |
| `start_time` | int |
| `end_time` | int |

### EOS_Leaderboards_LeaderboardRecord

SDK: [EOS_Leaderboards_LeaderboardRecord](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-leaderboard-record)

| Key | Type |
| --- | --- |
| `user_id` | String |
| `rank` | int |
| `score` | int |
| `user_display_name` | String |

### EOS_Leaderboards_LeaderboardUserScore

SDK: [EOS_Leaderboards_LeaderboardUserScore](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-leaderboard-user-score)

| Key | Type |
| --- | --- |
| `user_id` | String |
| `score` | int |

### EOS_Leaderboards_UserScoresQueryStatInfo

SDK: [EOS_Leaderboards_UserScoresQueryStatInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-leaderboards-user-scores-query-stat-info)

| Key | Type |
| --- | --- |
| `stat_name` | String |
| `aggregation` | [LeaderboardAggregation](#leaderboardaggregation) |
