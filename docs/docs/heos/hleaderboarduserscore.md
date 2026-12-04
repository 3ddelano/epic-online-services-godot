---
title: HLeaderboardUserScore
sidebar_position: 22
---

# HLeaderboardUserScore

Class, defined in `heos/hleaderboard_user_score.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A player's score on a leaderboard, returned by `HLeaderboards`. Unlike [`HLeaderboardRecord`](./hleaderboardrecord.md) it has no rank

## Properties

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

Id of the leaderboard the score is for

### stat_name {#stat_name}

```gdscript
var stat_name: String
```

Name of the stat the leaderboard ranks by

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

Product user id of the player

### score {#score}

```gdscript
var score: int
```

The player's score, aggregated the way the leaderboard aggregates its stat

## Methods

### from_user_score {#from_user_score}

```gdscript
static func from_user_score(p_leaderboard_id: String, p_stat_name: String, user_score: Dictionary) -> HLeaderboardUserScore
```

Creates an [`HLeaderboardUserScore`](./hleaderboarduserscore.md) from a leaderboard user score `Dictionary` of the low-level API
