---
title: HAchievements
sidebar_position: 3
description: "Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hachievements.gd
---

# HAchievements

Autoload, defined in `heos/hachievements.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HAchievements that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_achievement_definitions_async {#get_achievement_definitions_async}

```gdscript
func get_achievement_definitions_async() -> Array[HAchievementData]
```

Returns the definitions of all the achievements in the game as an `Array` of [`HAchievementData`](./hachievementdata.md), or an empty `Array` on failure. Each call returns new objects, without the player's progress

### get_all_achievements_async {#get_all_achievements_async}

```gdscript
func get_all_achievements_async() -> Array[HAchievementData]
```

Deprecated: use [`get_achievement_definitions_async()`](#get_achievement_definitions_async) instead.

### get_player_achievements_async {#get_player_achievements_async}

```gdscript
func get_player_achievements_async() -> Array[HAchievementData]
```

Returns an `Array` of [`HAchievementData`](./hachievementdata.md) representing all the player's achievements. Each call returns new objects. Queries the achievement definitions first when [`get_achievement_definitions_async()`](#get_achievement_definitions_async) wasn't called yet, so each result has its locked and unlocked texts, [`HAchievementData.is_hidden`](./hachievementdata.md#is_hidden) and the stat thresholds

### unlock_achievement_async {#unlock_achievement_async}

```gdscript
func unlock_achievement_async(achievement_id: String) -> bool
```

Unlock one achievement for the logged in user. Returns true if it worked

### unlock_achievements_async {#unlock_achievements_async}

```gdscript
func unlock_achievements_async(achievement_ids: PackedStringArray) -> bool
```

Unlock several achievements for the logged in user. Returns true if it worked

## Signals

### unlocked {#unlocked}

```gdscript
signal unlocked(achievement_id: String, unlock_time: int)
```

Emitted once when the local player unlocks the achievement `achievement_id`, also when a stat unlocked it. `unlock_time` is a Unix timestamp.<br /> EOS sends the unlock over a connection it opens about a second after login, and sends nothing for an unlock in that time. An unlock by [`unlock_achievement_async()`](#unlock_achievement_async) or [`unlock_achievements_async()`](#unlock_achievements_async) still emits it, when the call succeeds; an unlock by a stat in that time is seen with [`get_player_achievements_async()`](#get_player_achievements_async)

### achievement_unlocked {#achievement_unlocked}

```gdscript
signal achievement_unlocked(data: Dictionary)
```

Deprecated: use [`unlocked`](#unlocked) instead.
