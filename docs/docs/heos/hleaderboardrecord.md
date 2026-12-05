---
title: HLeaderboardRecord
sidebar_position: 21
description: "A player's ranked record on a leaderboard, returned by HLeaderboards.get_leaderboard_records_async() and HLeaderboards.get_user_rank_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboard_record.gd
---

# HLeaderboardRecord

Class, defined in `heos/hleaderboard_record.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLeaderboardRecord`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

A player's ranked record on a leaderboard, returned by [`HLeaderboards.get_leaderboard_records_async()`](./hleaderboards.md#get_leaderboard_records_async) and [`HLeaderboards.get_user_rank_async()`](./hleaderboards.md#get_user_rank_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`leaderboard_id`](#leaderboard_id) |  |
| `String` | [`product_user_id`](#product_user_id) |  |
| `int` | [`rank`](#rank) |  |
| `int` | [`score`](#score) |  |
| `String` | [`display_name`](#display_name) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HLeaderboardRecord`](./hleaderboardrecord.md) | [`from_record`](#from_record)`(p_leaderboard_id: String, record: Dictionary)` static |

## Property descriptions

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

C#: `HLeaderboardRecord.LeaderboardId`

Id of the leaderboard this record is on

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HLeaderboardRecord.ProductUserId`

Product user id of the player

### rank {#rank}

```gdscript
var rank: int
```

C#: `HLeaderboardRecord.Rank`

Position on the leaderboard, starting at `1`

### score {#score}

```gdscript
var score: int
```

C#: `HLeaderboardRecord.Score`

The player's score

### display_name {#display_name}

```gdscript
var display_name: String
```

C#: `HLeaderboardRecord.DisplayName`

The latest display name of the player, or an empty `String` when they have none

## Method descriptions

### from_record {#from_record}

```gdscript
static func from_record(p_leaderboard_id: String, record: Dictionary) -> HLeaderboardRecord
```

C#: `HLeaderboardRecord.FromRecord`

Creates an [`HLeaderboardRecord`](./hleaderboardrecord.md) from a leaderboard record `Dictionary` of the low-level API
