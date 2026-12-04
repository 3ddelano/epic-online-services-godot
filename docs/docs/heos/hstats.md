---
title: HStats
sidebar_position: 5
---

# HStats

Autoload, defined in `heos/hstats.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that queries and ingests the local user's stats.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Result of the last call on HStats that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_stats_async {#get_stats_async}

```gdscript
func get_stats_async() -> Array
```

Returns an `Array` of stats for the current user. Each stat has:

```gdscript
name: String - name of the stat
value: int - current value for the stat
start_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
end_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
```

### ingest_stat_async {#ingest_stat_async}

```gdscript
func ingest_stat_async(stat_name: String, _ingest_amount: int) -> bool
```

Ingest a stat by the specified amount. Returns true if it worked
