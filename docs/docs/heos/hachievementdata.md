---
title: HAchievementData
sidebar_position: 15
description: "An achievement: its definition, and the local user's progress when it comes from HAchievements.get_player_achievements_async() or HAchievements.get_all_achievements_async(). Returned by HAchievements."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hachievement_data.gd
---

# HAchievementData

Class, defined in `heos/hachievement_data.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HAchievementData`. Generated from the script's `##` comments.

Guide: [Achievements](../topics/achievements.md). Low-level API: [Achievements](../api/achievements.md).

An achievement: its definition, and the local user's progress when it comes from [`HAchievements.get_player_achievements_async()`](./hachievements.md#get_player_achievements_async) or [`HAchievements.get_all_achievements_async()`](./hachievements.md#get_all_achievements_async). Returned by [`HAchievements`](./hachievements.md).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`achievement_id`](#achievement_id) |  |
| `String` | [`unlocked_display_name`](#unlocked_display_name) |  |
| `String` | [`unlocked_description`](#unlocked_description) |  |
| `String` | [`unlocked_icon_url`](#unlocked_icon_url) |  |
| `String` | [`locked_display_name`](#locked_display_name) |  |
| `String` | [`locked_description`](#locked_description) |  |
| `String` | [`locked_icon_url`](#locked_icon_url) |  |
| `String` | [`flavor_text`](#flavor_text) |  |
| `bool` | [`is_hidden`](#is_hidden) |  |
| `float` | [`progress`](#progress) | `0.0` |
| `int` | [`unlock_time`](#unlock_time) | `EOS.Achievements.UNLOCK_TIME_UNDEFINED` |
| `Array[Dictionary]` | [`stats`](#stats) | `[]` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_unlocked`](#is_unlocked)`()` |
| `String` | [`get_display_name`](#get_display_name)`()` |
| `String` | [`get_description`](#get_description)`()` |
| `String` | [`get_icon_url`](#get_icon_url)`()` |
| `void` | [`update_stat`](#update_stat)`(p_stat: Dictionary)` |

## Property descriptions

### achievement_id {#achievement_id}

```gdscript
var achievement_id: String
```

C#: `HAchievementData.AchievementId`

Achievement ID that can be used to uniquely identify the achievement.

### unlocked_display_name {#unlocked_display_name}

```gdscript
var unlocked_display_name: String
```

C#: `HAchievementData.UnlockedDisplayName`

Localized display name for the achievement when it has been unlocked.

### unlocked_description {#unlocked_description}

```gdscript
var unlocked_description: String
```

C#: `HAchievementData.UnlockedDescription`

Localized description for the achievement when it has been unlocked.

### unlocked_icon_url {#unlocked_icon_url}

```gdscript
var unlocked_icon_url: String
```

C#: `HAchievementData.UnlockedIconUrl`

URL of an icon to display for the achievement when it is unlocked. This may be null if there is no data configured in the dev portal.

### locked_display_name {#locked_display_name}

```gdscript
var locked_display_name: String
```

C#: `HAchievementData.LockedDisplayName`

Localized display name for the achievement when it is locked or hidden.

### locked_description {#locked_description}

```gdscript
var locked_description: String
```

C#: `HAchievementData.LockedDescription`

Localized description for the achievement when it is locked or hidden.

### locked_icon_url {#locked_icon_url}

```gdscript
var locked_icon_url: String
```

C#: `HAchievementData.LockedIconUrl`

URL of an icon to display for the achievement when it is locked or hidden. This may be null if there is no data configured in the dev portal.

### flavor_text {#flavor_text}

```gdscript
var flavor_text: String
```

C#: `HAchievementData.FlavorText`

Localized flavor text that can be used by the game in an arbitrary manner. This may be null if there is no data configured in the dev portal.

### is_hidden {#is_hidden}

```gdscript
var is_hidden: bool
```

C#: `HAchievementData.IsHidden`

Whether the achievement is hidden or not

### progress {#progress}

```gdscript
var progress: float = 0.0
```

C#: `HAchievementData.Progress`

Progress towards completing this achievement, from `0.0` to `1.0` (for example `0.25` at 50 of 200). Multiply it by 100 to show a percentage.

### unlock_time {#unlock_time}

```gdscript
var unlock_time: int = EOS.Achievements.UNLOCK_TIME_UNDEFINED
```

C#: `HAchievementData.UnlockTime`

Either [`EOS.Achievements.UNLOCK_TIME_UNDEFINED`](../api/achievements.md#constants) if not unlocked or the unix timestamp of when the achievement was unlocked by the user

### stats {#stats}

```gdscript
var stats: Array[Dictionary] = []
```

C#: `HAchievementData.Stats`

Array of `Dictionary` having keys: name:String, current\_value:int, threshold\_value:int.

## Method descriptions

### is_unlocked {#is_unlocked}

```gdscript
func is_unlocked() -> bool
```

C#: `HAchievementData.IsUnlocked`

Whether this achievement is unlocked

### get_display_name {#get_display_name}

```gdscript
func get_display_name() -> String
```

C#: `HAchievementData.GetDisplayName`

Get the appropriate display name based on whether the achievement is unlocked or not

### get_description {#get_description}

```gdscript
func get_description() -> String
```

C#: `HAchievementData.GetDescription`

Get the appropriate description based on whether the achievement is unlocked or not

### get_icon_url {#get_icon_url}

```gdscript
func get_icon_url() -> String
```

C#: `HAchievementData.GetIconUrl`

Get the appropriate icon URL based on whether the achievement is unlocked or not

### update_stat {#update_stat}

```gdscript
func update_stat(p_stat: Dictionary) -> void
```

C#: `HAchievementData.UpdateStat`

Replaces the stat threshold in [`stats`](#stats) that has the same `name` as `p_stat`, or adds `p_stat`. [`HAchievements`](./hachievements.md) calls it when it reads the player's progress
