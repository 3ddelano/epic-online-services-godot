---
title: HLeaderboardRecord
sidebar_position: 21
description: "A player's ranked record on a leaderboard, returned by HLeaderboards"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hleaderboard_record.gd
---

# HLeaderboardRecord

Class, defined in `heos/hleaderboard_record.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A player's ranked record on a leaderboard, returned by `HLeaderboards`

## Properties

### leaderboard_id {#leaderboard_id}

```gdscript
var leaderboard_id: String
```

Id of the leaderboard this record is on

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

Product user id of the player

### rank {#rank}

```gdscript
var rank: int
```

Position on the leaderboard, starting at `1`

### score {#score}

```gdscript
var score: int
```

The player's score

### display_name {#display_name}

```gdscript
var display_name: String
```

The latest display name of the player, or an empty `String` when they have none

## Methods

### from_record {#from_record}

```gdscript
static func from_record(p_leaderboard_id: String, record: Dictionary) -> HLeaderboardRecord
```

Creates an [`HLeaderboardRecord`](./hleaderboardrecord.md) from a leaderboard record `Dictionary` of the low-level API
