---
title: HStats
sidebar_position: 5
description: "Autoload that ingests the local user's stats and reads any player's stats."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstats.gd
---

# HStats

Autoload, defined in `heos/hstats.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HStats`. Generated from the script's `##` comments.

Guide: [Stats and leaderboards](../topics/stats-and-leaderboards.md). Low-level API: [Stats](../api/stats.md), [Leaderboards](../api/leaderboards.md).

Autoload that ingests the local user's stats and reads any player's stats.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| [`Array[HStat]`](./hstat.md) | [`get_stats_async`](#get_stats_async)`(product_user_id: String = "", stat_names: PackedStringArray = PackedStringArray())` |
| [`HStat`](./hstat.md) | [`get_stat_async`](#get_stat_async)`(stat_name: String, product_user_id: String = "")` |
| `bool` | [`ingest_async`](#ingest_async)`(stats: Dictionary)` |
| `bool` | [`ingest_stat_async`](#ingest_stat_async)`(stat_name: String, ingest_amount: int)` |

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HStats.LastResult`

Read-only. Result of the last call on HStats that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### get_stats_async {#get_stats_async}

```gdscript
func get_stats_async(product_user_id: String = "", stat_names: PackedStringArray = PackedStringArray()) -> Array[HStat]
```

C#: `HStats.GetStatsAsync`

Returns the stats of a player as an `Array` of [`HStat`](./hstat.md), or an empty `Array` on failure.<br /> `product_user_id` is the player to read; empty means the local player. Whether a game client can read another player's stats depends on the client policy in the Developer Portal. An id that is not a product user id fails with `EOS.Result.InvalidParameters`.<br /> `stat_names` limits the result to those stats, leaving out the ones the player has no value for; empty returns every stat the player has. A name that is not a stat of this product makes the call fail with `EOS.Result.NotFound`.

### get_stat_async {#get_stat_async}

```gdscript
func get_stat_async(stat_name: String, product_user_id: String = "") -> HStat
```

C#: `HStats.GetStatAsync`

Returns the stat `stat_name` of a player as an [`HStat`](./hstat.md), or `null`.<br /> `product_user_id` is the player to read; empty means the local player.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when the player has no value for the stat yet. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed). A name that is not a stat of this product fails the same way as in [`get_stats_async()`](#get_stats_async).

### ingest_async {#ingest_async}

```gdscript
func ingest_async(stats: Dictionary) -> bool
```

C#: `HStats.IngestAsync`

Ingest several stats for the local player in one request. Returns true if it worked.<br /> `stats` maps each stat name (`String`) to the amount to ingest (`int`), e.g. `{"kills": 1, "wins": 1}`. EOS applies each stat's aggregation to the amount.<br /> EOS doesn't check the names: an ingest of a name that is not a stat of this product succeeds and changes nothing, and reading it with [`get_stat_async()`](#get_stat_async) then fails with `EOS.Result.NotFound`.

### ingest_stat_async {#ingest_stat_async}

```gdscript
func ingest_stat_async(stat_name: String, ingest_amount: int) -> bool
```

C#: `HStats.IngestStatAsync`

Ingest a stat by the specified amount. Returns true if it worked. Like [`ingest_async()`](#ingest_async), it succeeds for a name that is not a stat of this product
