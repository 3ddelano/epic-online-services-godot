---
title: HAchievements
sidebar_position: 3
description: "Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hachievements.gd
---

# HAchievements

Autoload, defined in `heos/hachievements.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HAchievements`. Generated from the script's `##` comments.

Guide: [Achievements](../topics/achievements.md). Low-level API: [Achievements](../api/achievements.md).

Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| [`Array[HAchievementData]`](./hachievementdata.md) | [`get_achievement_definitions_async`](#get_achievement_definitions_async)`()` |
| [`Array[HAchievementData]`](./hachievementdata.md) | [`get_player_achievements_async`](#get_player_achievements_async)`()` |
| `bool` | [`unlock_achievement_async`](#unlock_achievement_async)`(achievement_id: String)` |
| `bool` | [`unlock_achievements_async`](#unlock_achievements_async)`(achievement_ids: PackedStringArray)` |
| [`Array[HAchievementData]`](./hachievementdata.md) | [`get_all_achievements_async`](#get_all_achievements_async)`()` <span className="badge badge--warning">Deprecated</span> |

## Signals

### unlocked {#unlocked}

```gdscript
signal unlocked(achievement_id: String, unlock_time: int)
```

C#: `HAchievements.Unlocked`

Emitted once when the local player unlocks the achievement `achievement_id`, also when a stat unlocked it. `unlock_time` is a Unix timestamp.<br /> EOS sends the unlock over a connection it opens about a second after login, and sends nothing for an unlock in that time. An unlock by [`unlock_achievement_async()`](#unlock_achievement_async) or [`unlock_achievements_async()`](#unlock_achievements_async) still emits it, when the call succeeds; an unlock by a stat in that time is seen with [`get_player_achievements_async()`](#get_player_achievements_async)

### achievement_unlocked <span className="badge badge--warning">Deprecated</span> {#achievement_unlocked}

```gdscript
signal achievement_unlocked(data: Dictionary)
```

Deprecated: use [`unlocked`](#unlocked) instead.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HAchievements.LastResult`

Read-only. Result of the last call on HAchievements that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### get_achievement_definitions_async {#get_achievement_definitions_async}

```gdscript
func get_achievement_definitions_async() -> Array[HAchievementData]
```

C#: `HAchievements.GetAchievementDefinitionsAsync`

Returns the definitions of all the achievements in the game as an `Array` of [`HAchievementData`](./hachievementdata.md), or an empty `Array` on failure. Each call returns new objects, without the player's progress

### get_player_achievements_async {#get_player_achievements_async}

```gdscript
func get_player_achievements_async() -> Array[HAchievementData]
```

C#: `HAchievements.GetPlayerAchievementsAsync`

Returns an `Array` of [`HAchievementData`](./hachievementdata.md) representing all the player's achievements. Each call returns new objects. Queries the achievement definitions first when [`get_achievement_definitions_async()`](#get_achievement_definitions_async) wasn't called yet, so each result has its locked and unlocked texts, [`HAchievementData.is_hidden`](./hachievementdata.md#is_hidden) and the stat thresholds

### unlock_achievement_async {#unlock_achievement_async}

```gdscript
func unlock_achievement_async(achievement_id: String) -> bool
```

C#: `HAchievements.UnlockAchievementAsync`

Unlock one achievement for the logged in user. Returns true if it worked

### unlock_achievements_async {#unlock_achievements_async}

```gdscript
func unlock_achievements_async(achievement_ids: PackedStringArray) -> bool
```

C#: `HAchievements.UnlockAchievementsAsync`

Unlock several achievements for the logged in user. Returns true if it worked

### get_all_achievements_async <span className="badge badge--warning">Deprecated</span> {#get_all_achievements_async}

```gdscript
func get_all_achievements_async() -> Array[HAchievementData]
```

Deprecated: use [`get_achievement_definitions_async()`](#get_achievement_definitions_async) instead.
