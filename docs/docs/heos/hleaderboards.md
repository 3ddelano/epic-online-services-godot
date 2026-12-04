---
title: HLeaderboards
sidebar_position: 6
---

# HLeaderboards

Autoload, defined in `heos/hleaderboards.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that queries leaderboard definitions and records.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Result of the last call on HLeaderboards that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_leaderboard_definitions_async {#get_leaderboard_definitions_async}

```gdscript
func get_leaderboard_definitions_async() -> Array[Dictionary]
```

Returns an `Array` of `Dictionary` of all the leaderboards. Each leaderboard has the following data:

```gdscript
leaderboard_id: String - unique id
stat_name: String - name of stat used to rank the leaderboard
aggregation: EOS.Leaderboards.LeaderboardAggregation - aggregation used to sort the leaderboard
start_time: int - unix timestamp for the start time or EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
end_time: int - unix timestamp for the end time or EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
```

### get_leaderboard_records_async {#get_leaderboard_records_async}

```gdscript
func get_leaderboard_records_async(leaderboard_id: String, limit: int = 0) -> Array[Dictionary]
```

Returns an `Array` of `Dictionary` of top records in the leaderboard, best first. `limit` caps the number of records returned; `0` returns every record EOS sends. EOS has no limit on the query itself, so this only saves copying. Each record has the following data: leaderboard\_id: String - unique id user\_id: String - product user id of user associated with this record rank: int - sorted position in the leaderboard score: int - leaderboard score user\_display\_name: String - latest display name for the user or empty string if the user doesn't have one

### get_user_rank_async {#get_user_rank_async}

```gdscript
func get_user_rank_async(leaderboard_id: String, product_user_id: String = "") -> HLeaderboardRecord
```

Returns a player's rank and score on the leaderboard `leaderboard_id` as an [`HLeaderboardRecord`](./hleaderboardrecord.md), or `null`.<br /> `product_user_id` defaults to the local player.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when the player is not in the ranked records EOS returns: they have no score yet, or rank below the top records. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed). Use [`get_user_scores_async()`](#get_user_scores_async) for the score of such a player.<br /> Leaderboards are recalculated by EOS in the background, so a stat ingested a moment ago may not show up yet.

### get_user_scores_async {#get_user_scores_async}

```gdscript
func get_user_scores_async(leaderboard_id: String, product_user_ids: Array[String] = []) -> Array[HLeaderboardUserScore]
```

Returns the scores of players on the leaderboard `leaderboard_id`, whatever their rank, as an `Array` of [`HLeaderboardUserScore`](./hleaderboarduserscore.md).<br /> `product_user_ids` are the players to look up; empty means the local player. A player with no score is left out.<br /> The score is computed from the leaderboard's stat, aggregation and time window. Returns an empty `Array` on failure.
