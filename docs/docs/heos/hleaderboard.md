---
title: HLeaderboard
sidebar_position: 20
description: "A leaderboard definition, returned by HLeaderboards.get_leaderboard_definitions_async"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboard.gd
---

# HLeaderboard

Class, defined in `heos/hleaderboard.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A leaderboard definition, returned by `HLeaderboards.get_leaderboard_definitions_async`

## Properties

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

Unique id of the leaderboard

### stat_name {#stat_name}

```gdscript
var stat_name: String
```

Name of the stat the leaderboard ranks by

### aggregation {#aggregation}

```gdscript
var aggregation: EOS.Leaderboards.LeaderboardAggregation = EOS.Leaderboards.LeaderboardAggregation.Min
```

How the stat values are aggregated to rank the leaderboard

### start_time {#start_time}

```gdscript
var start_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
```

Unix timestamp of the start of the leaderboard, or `EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED`

### end_time {#end_time}

```gdscript
var end_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED
```

Unix timestamp of the end of the leaderboard, or `EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED`

## Methods

### from_definition {#from_definition}

```gdscript
static func from_definition(definition: Dictionary) -> HLeaderboard
```

Creates an [`HLeaderboard`](./hleaderboard.md) from a leaderboard definition `Dictionary` of the low-level API
