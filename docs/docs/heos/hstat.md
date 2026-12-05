---
title: HStat
sidebar_position: 32
description: "A player's stat, returned by HStats.get_stats_async"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstat.gd
---

# HStat

Class, defined in `heos/hstat.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A player's stat, returned by `HStats.get_stats_async`

## Properties

### name {#name}

```gdscript
var name: String
```

Name of the stat

### value {#value}

```gdscript
var value: int
```

Current value of the stat, aggregated the way the stat aggregates ingested amounts

### start_time {#start_time}

```gdscript
var start_time: int = EOS.Stats.STATS_TIME_UNDEFINED
```

Unix timestamp of the start of the stat's time window, or `EOS.Stats.STATS_TIME_UNDEFINED`

### end_time {#end_time}

```gdscript
var end_time: int = EOS.Stats.STATS_TIME_UNDEFINED
```

Unix timestamp of the end of the stat's time window, or `EOS.Stats.STATS_TIME_UNDEFINED`

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

Product user id of the player the stat belongs to

## Methods

### from_stat {#from_stat}

```gdscript
static func from_stat(p_product_user_id: String, stat: Dictionary) -> HStat
```

Creates an [`HStat`](./hstat.md) from a stat `Dictionary` of the low-level API
