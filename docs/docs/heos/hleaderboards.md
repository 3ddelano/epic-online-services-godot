---
title: HLeaderboards
sidebar_position: 6
description: "Autoload that queries leaderboard definitions and records."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboards.gd
---

# HLeaderboards

Autoload, defined in `heos/hleaderboards.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HLeaderboards`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

Autoload that queries leaderboard definitions and records.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| [`Array[HLeaderboard]`](./hleaderboard.md) | [`get_leaderboard_definitions_async`](#get_leaderboard_definitions_async)`()` |
| [`Array[HLeaderboardRecord]`](./hleaderboardrecord.md) | [`get_leaderboard_records_async`](#get_leaderboard_records_async)`(leaderboard_id: String, limit: int = 0)` |
| [`HLeaderboardRecord`](./hleaderboardrecord.md) | [`get_user_rank_async`](#get_user_rank_async)`(leaderboard_id: String, product_user_id: String = "")` |
| [`Array[HLeaderboardUserScore]`](./hleaderboarduserscore.md) | [`get_user_scores_async`](#get_user_scores_async)`(leaderboard_id: String, product_user_ids: PackedStringArray = PackedStringArray())` |

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HLeaderboards.LastResult`

Read-only. Result of the last call on HLeaderboards that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### get_leaderboard_definitions_async {#get_leaderboard_definitions_async}

```gdscript
func get_leaderboard_definitions_async() -> Array[HLeaderboard]
```

C#: `HLeaderboards.GetLeaderboardDefinitionsAsync`

Returns all the leaderboards of the game as an `Array` of [`HLeaderboard`](./hleaderboard.md), or an empty `Array` on failure

### get_leaderboard_records_async {#get_leaderboard_records_async}

```gdscript
func get_leaderboard_records_async(leaderboard_id: String, limit: int = 0) -> Array[HLeaderboardRecord]
```

C#: `HLeaderboards.GetLeaderboardRecordsAsync`

Returns the top records of the leaderboard `leaderboard_id` as an `Array` of [`HLeaderboardRecord`](./hleaderboardrecord.md), best first, or an empty `Array` on failure.<br /> `limit` caps the number of records returned; `0` returns every record EOS sends. EOS has no limit on the query itself.<br /> Calls made at the same time run one after another, because EOS keeps the records of one leaderboard at a time.

### get_user_rank_async {#get_user_rank_async}

```gdscript
func get_user_rank_async(leaderboard_id: String, product_user_id: String = "") -> HLeaderboardRecord
```

C#: `HLeaderboards.GetUserRankAsync`

Returns a player's rank and score on the leaderboard `leaderboard_id` as an [`HLeaderboardRecord`](./hleaderboardrecord.md), or `null`.<br /> `product_user_id` defaults to the local player.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when the player is not in the ranked records EOS returns: they have no score yet, or rank below the top records. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed). Use [`get_user_scores_async()`](#get_user_scores_async) for the score of such a player.<br /> Leaderboards are recalculated by EOS in the background, so a stat ingested a moment ago may not show up yet.

### get_user_scores_async {#get_user_scores_async}

```gdscript
func get_user_scores_async(leaderboard_id: String, product_user_ids: PackedStringArray = PackedStringArray()) -> Array[HLeaderboardUserScore]
```

C#: `HLeaderboards.GetUserScoresAsync`

Returns the scores of players on the leaderboard `leaderboard_id`, whatever their rank, as an `Array` of [`HLeaderboardUserScore`](./hleaderboarduserscore.md).<br /> `product_user_ids` are the players to look up; empty means the local player. A player with no score is left out.<br /> The score is computed from the leaderboard's stat, aggregation and time window. Returns an empty `Array` on failure.
