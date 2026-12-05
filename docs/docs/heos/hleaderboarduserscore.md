---
title: HLeaderboardUserScore
sidebar_position: 22
description: "A player's score on a leaderboard, returned by HLeaderboards.get_user_scores_async(). Unlike HLeaderboardRecord it has no rank."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboard_user_score.gd
---

# HLeaderboardUserScore

Class, defined in `heos/hleaderboard_user_score.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLeaderboardUserScore`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

A player's score on a leaderboard, returned by [`HLeaderboards.get_user_scores_async()`](./hleaderboards.md#get_user_scores_async). Unlike [`HLeaderboardRecord`](./hleaderboardrecord.md) it has no rank.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`leaderboard_id`](#leaderboard_id) |  |
| `String` | [`stat_name`](#stat_name) |  |
| `String` | [`product_user_id`](#product_user_id) |  |
| `int` | [`score`](#score) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HLeaderboardUserScore`](./hleaderboarduserscore.md) | [`from_user_score`](#from_user_score)`(p_leaderboard_id: String, p_stat_name: String, user_score: Dictionary)` static |

## Property descriptions

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

C#: `HLeaderboardUserScore.LeaderboardId`

Id of the leaderboard the score is for

### stat_name {#stat_name}

```gdscript
var stat_name: String
```

C#: `HLeaderboardUserScore.StatName`

Name of the stat the leaderboard ranks by

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HLeaderboardUserScore.ProductUserId`

Product user id of the player

### score {#score}

```gdscript
var score: int
```

C#: `HLeaderboardUserScore.Score`

The player's score, aggregated the way the leaderboard aggregates its stat

## Method descriptions

### from_user_score {#from_user_score}

```gdscript
static func from_user_score(p_leaderboard_id: String, p_stat_name: String, user_score: Dictionary) -> HLeaderboardUserScore
```

C#: `HLeaderboardUserScore.FromUserScore`

Creates an [`HLeaderboardUserScore`](./hleaderboarduserscore.md) from a leaderboard user score `Dictionary` of the low-level API
