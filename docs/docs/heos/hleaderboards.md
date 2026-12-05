---
title: HLeaderboards
sidebar_position: 6
description: "Autoload that queries leaderboard definitions and records."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboards.gd
---

# HLeaderboards

Autoload, defined in `heos/hleaderboards.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that queries leaderboard definitions and records.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HLeaderboards that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_leaderboard_definitions_async {#get_leaderboard_definitions_async}

```gdscript
func get_leaderboard_definitions_async() -> Array[HLeaderboard]
```

Returns all the leaderboards of the game as an `Array` of [`HLeaderboard`](./hleaderboard.md), or an empty `Array` on failure

### get_leaderboard_records_async {#get_leaderboard_records_async}

```gdscript
func get_leaderboard_records_async(leaderboard_id: String, limit: int = 0) -> Array[HLeaderboardRecord]
```

Returns the top records of the leaderboard `leaderboard_id` as an `Array` of [`HLeaderboardRecord`](./hleaderboardrecord.md), best first, or an empty `Array` on failure.<br /> `limit` caps the number of records returned; `0` returns every record EOS sends. EOS has no limit on the query itself.<br /> Calls made at the same time run one after another, because EOS keeps the records of one leaderboard at a time.

### get_user_rank_async {#get_user_rank_async}

```gdscript
func get_user_rank_async(leaderboard_id: String, product_user_id: String = "") -> HLeaderboardRecord
```

Returns a player's rank and score on the leaderboard `leaderboard_id` as an [`HLeaderboardRecord`](./hleaderboardrecord.md), or `null`.<br /> `product_user_id` defaults to the local player.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when the player is not in the ranked records EOS returns: they have no score yet, or rank below the top records. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed). Use [`get_user_scores_async()`](#get_user_scores_async) for the score of such a player.<br /> Leaderboards are recalculated by EOS in the background, so a stat ingested a moment ago may not show up yet.

### get_user_scores_async {#get_user_scores_async}

```gdscript
func get_user_scores_async(leaderboard_id: String, product_user_ids: PackedStringArray = PackedStringArray()) -> Array[HLeaderboardUserScore]
```

Returns the scores of players on the leaderboard `leaderboard_id`, whatever their rank, as an `Array` of [`HLeaderboardUserScore`](./hleaderboarduserscore.md).<br /> `product_user_ids` are the players to look up; empty means the local player. A player with no score is left out.<br /> The score is computed from the leaderboard's stat, aggregation and time window. Returns an empty `Array` on failure.
