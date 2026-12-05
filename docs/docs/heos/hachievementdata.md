---
title: HAchievementData
sidebar_position: 15
description: "Achievement data from Epic Online Services"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hachievement_data.gd
---

# HAchievementData

Class, defined in `heos/hachievement_data.gd`, extends `RefCounted`. Generated from the script's `##` comments.

Achievement data from Epic Online Services

## Properties

### achievement_id {#achievement_id}

```gdscript
var achievement_id: String
```

Achievement ID that can be used to uniquely identify the achievement.

### unlocked_display_name {#unlocked_display_name}

```gdscript
var unlocked_display_name: String
```

Localized display name for the achievement when it has been unlocked.

### unlocked_description {#unlocked_description}

```gdscript
var unlocked_description: String
```

Localized description for the achievement when it has been unlocked.

### unlocked_icon_url {#unlocked_icon_url}

```gdscript
var unlocked_icon_url: String
```

URL of an icon to display for the achievement when it is unlocked. This may be null if there is no data configured in the dev portal.

### locked_display_name {#locked_display_name}

```gdscript
var locked_display_name: String
```

Localized display name for the achievement when it is locked or hidden.

### locked_description {#locked_description}

```gdscript
var locked_description: String
```

Localized description for the achievement when it is locked or hidden.

### locked_icon_url {#locked_icon_url}

```gdscript
var locked_icon_url: String
```

URL of an icon to display for the achievement when it is locked or hidden. This may be null if there is no data configured in the dev portal.

### flavor_text {#flavor_text}

```gdscript
var flavor_text: String
```

Localized flavor text that can be used by the game in an arbitrary manner. This may be null if there is no data configured in the dev portal.

### is_hidden {#is_hidden}

```gdscript
var is_hidden: bool
```

Whether the achievement is hidden or not

### progress {#progress}

```gdscript
var progress: float = 0.0
```

Progress towards completing this achievement, from `0.0` to `1.0` (for example `0.25` at 50 of 200). Multiply it by 100 to show a percentage.

### unlock_time {#unlock_time}

```gdscript
var unlock_time: int = EOS.Achievements.UNLOCK_TIME_UNDEFINED
```

Either `EOS.Achievements.UNLOCK_TIME_UNDEFINED` if not unlocked or the unix timestamp of when the achievement was unlocked by the user

### stats {#stats}

```gdscript
var stats: Array[Dictionary] = []
```

Array of `Dictionary` having keys: name:String, current\_value:int, threshold\_value:int.

## Methods

### is_unlocked {#is_unlocked}

```gdscript
func is_unlocked() -> bool
```

Whether this achievement is unlocked

### get_display_name {#get_display_name}

```gdscript
func get_display_name() -> String
```

Get the appropriate display name based on whether the achievement is unlocked or not

### get_description {#get_description}

```gdscript
func get_description() -> String
```

Get the appropriate description based on whether the achievement is unlocked or not

### get_icon_url {#get_icon_url}

```gdscript
func get_icon_url() -> String
```

Get the appropriate icon URL based on whether the achievement is unlocked or not

### update_stat {#update_stat}

```gdscript
func update_stat(p_stat: Dictionary) -> void
```

Replaces the stat threshold in [`stats`](#stats) that has the same `name` as `p_stat`, or adds `p_stat`. [`HAchievements`](./hachievements.md) calls it when it reads the player's progress
