---
title: HStats
sidebar_position: 5
---

# HStats

Autoload, defined in `heos/hstats.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that ingests the local user's stats and reads any player's stats.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Result of the last call on HStats that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_stats_async {#get_stats_async}

```gdscript
func get_stats_async(product_user_id: String = "", stat_names: Array[String] = []) -> Array[Dictionary]
```

Returns an `Array` of stats for a player, or an empty `Array` on failure.<br /> `product_user_id` is the player to read; empty means the local player. Whether a game client can read another player's stats depends on the client policy in the Developer Portal.<br /> `stat_names` limits the result to those stats, leaving out the ones the player has no value for; empty returns every stat the player has. A name that is not a stat of this product makes the call fail with `EOS.Result.NotFound`.<br /> Each stat has:

```gdscript
name: String - name of the stat
value: int - current value for the stat
start_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
end_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
```

### ingest_async {#ingest_async}

```gdscript
func ingest_async(stats: Dictionary) -> bool
```

Ingest several stats for the local player in one request. Returns true if it worked.<br /> `stats` maps each stat name (`String`) to the amount to ingest (`int`), e.g. `{"kills": 1, "wins": 1}`. EOS applies each stat's aggregation to the amount.

### ingest_stat_async {#ingest_stat_async}

```gdscript
func ingest_stat_async(stat_name: String, ingest_amount: int) -> bool
```

Ingest a stat by the specified amount. Returns true if it worked
