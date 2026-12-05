---
title: HLeaderboard
sidebar_position: 20
description: "A leaderboard definition, returned by HLeaderboards.get_leaderboard_definitions_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboard.gd
---

# HLeaderboard

Class, defined in `heos/hleaderboard.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLeaderboard`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

A leaderboard definition, returned by [`HLeaderboards.get_leaderboard_definitions_async()`](./hleaderboards.md#get_leaderboard_definitions_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`leaderboard_id`](#leaderboard_id) |  |
| `String` | [`stat_name`](#stat_name) |  |
| [`EOS.Leaderboards.LeaderboardAggregation`](../api/leaderboards.md#leaderboardaggregation) | [`aggregation`](#aggregation) | `EOS.Leaderboards.LeaderboardAggregation.Min` |
| `int` | [`start_time`](#start_time) | `EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED` |
| `int` | [`end_time`](#end_time) | `EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED` |

## Methods

| Returns | Method |
| --- | --- |
| [`HLeaderboard`](./hleaderboard.md) | [`from_definition`](#from_definition)`(definition: Dictionary)` static |

## Property descriptions

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

C#: `HLeaderboard.LeaderboardId`

Unique id of the leaderboard

### stat_name {#stat_name}

```gdscript
var stat_name: String
```

C#: `HLeaderboard.StatName`

Name of the stat the leaderboard ranks by

### aggregation {#aggregation}

```gdscript
var aggregation: EOS.Leaderboards.LeaderboardAggregation = EOS.Leaderboards.LeaderboardAggregation.Min
```

C#: `HLeaderboard.Aggregation`

How the stat values are aggregated to rank the leaderboard

### start_time {#start_time}

```gdscript
var start_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
```

C#: `HLeaderboard.StartTime`

Unix timestamp of the start of the leaderboard, or [`EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED`](../api/leaderboards.md#constants)

### end_time {#end_time}

```gdscript
var end_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
```

C#: `HLeaderboard.EndTime`

Unix timestamp of the end of the leaderboard, or [`EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED`](../api/leaderboards.md#constants)

## Method descriptions

### from_definition {#from_definition}

```gdscript
static func from_definition(definition: Dictionary) -> HLeaderboard
```

C#: `HLeaderboard.FromDefinition`

Creates an [`HLeaderboard`](./hleaderboard.md) from a leaderboard definition `Dictionary` of the low-level API
