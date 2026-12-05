---
title: HStat
sidebar_position: 32
description: "A player's stat, returned by HStats.get_stats_async() and HStats.get_stat_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstat.gd
---

# HStat

Class, defined in `heos/hstat.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HStat`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

A player's stat, returned by [`HStats.get_stats_async()`](./hstats.md#get_stats_async) and [`HStats.get_stat_async()`](./hstats.md#get_stat_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`name`](#name) |  |
| `int` | [`value`](#value) |  |
| `int` | [`start_time`](#start_time) | `EOS.Stats.STATS_TIME_UNDEFINED` |
| `int` | [`end_time`](#end_time) | `EOS.Stats.STATS_TIME_UNDEFINED` |
| `String` | [`product_user_id`](#product_user_id) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HStat`](./hstat.md) | [`from_stat`](#from_stat)`(p_product_user_id: String, stat: Dictionary)` static |

## Property descriptions

### name {#name}

```gdscript
var name: String
```

C#: `HStat.Name`

Name of the stat

### value {#value}

```gdscript
var value: int
```

C#: `HStat.Value`

Current value of the stat, aggregated the way the stat aggregates ingested amounts

### start_time {#start_time}

```gdscript
var start_time: int = EOS.Stats.STATS_TIME_UNDEFINED
```

C#: `HStat.StartTime`

Unix timestamp of the start of the stat's time window, or [`EOS.Stats.STATS_TIME_UNDEFINED`](../api/stats.md#constants)

### end_time {#end_time}

```gdscript
var end_time: int = EOS.Stats.STATS_TIME_UNDEFINED
```

C#: `HStat.EndTime`

Unix timestamp of the end of the stat's time window, or [`EOS.Stats.STATS_TIME_UNDEFINED`](../api/stats.md#constants)

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HStat.ProductUserId`

Product user id of the player the stat belongs to

## Method descriptions

### from_stat {#from_stat}

```gdscript
static func from_stat(p_product_user_id: String, stat: Dictionary) -> HStat
```

C#: `HStat.FromStat`

Creates an [`HStat`](./hstat.md) from a stat `Dictionary` of the low-level API
