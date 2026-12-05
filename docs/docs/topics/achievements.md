# Achievements

Achievements reward players for what they do in the game. You define them in the Developer Portal (**Game Services > Achievements**), with their names, descriptions and icons for the locked and unlocked state. The game unlocks an achievement directly, or EOS unlocks it when one or more [stats](./stats-and-leaderboards.md) reach a threshold.

The `HAchievements` autoload unlocks achievements, reads their definitions and reads the local player's progress. It works with any login, also an anonymous one (see [Which login a feature needs](../getting-started.md#which-login-a-feature-needs)). The client policy must allow unlocking achievements.

## Quick start

```gdscript
func _ready() -> void:
	HAchievements.unlocked.connect(_on_achievement_unlocked)


func win_first_match() -> void:
	if not await HAchievements.unlock_achievement_async("first_win"):
		print("Could not unlock: ", EOS.result_str(HAchievements.last_result))


func _on_achievement_unlocked(achievement_id: String, unlock_time: int) -> void:
	print("Unlocked ", achievement_id)
```

## Unlock achievements

- `unlock_achievement_async(achievement_id)` unlocks one achievement for the local player, and `unlock_achievements_async(achievement_ids)` several at once.
- `unlocked(achievement_id, unlock_time)` is emitted once for every achievement the local player unlocks, also when a stat unlocked it. `unlock_time` is a Unix timestamp. Unlocking an achievement that is already unlocked succeeds without emitting it.
- EOS sends unlocks to the game over a connection that it opens about a second after login, and an unlock in that time gets no event from EOS. `HAchievements` emits `unlocked` itself when `unlock_achievement_async()` or `unlock_achievements_async()` unlocks an achievement, so those always get one. An achievement that a stat unlocks in that time gets no `unlocked`: `get_player_achievements_async()` shows it as unlocked.

## Show the player's achievements

```gdscript
var achievements := await HAchievements.get_player_achievements_async()
for achievement in achievements:
	if achievement.is_hidden and not achievement.is_unlocked():
		continue
	print("%s: %s (%.0f%%)" % [achievement.get_display_name(), achievement.get_description(), achievement.progress * 100.0])
	for stat in achievement.stats:
		print("  %s %d / %d" % [stat.name, stat.current_value, stat.threshold_value])
```

- `get_player_achievements_async()` returns the local player's achievements as `HAchievementData`, with their progress. `get_achievement_definitions_async()` returns every achievement of the game, as defined in the Developer Portal.
- `is_unlocked()`, `unlock_time` and `progress` tell how far the player is. `progress` goes from `0.0` to `1.0`, for example `0.25` at 50 of 200, so multiply it by 100 to show a percentage. The SDK header calls it a percentage, but the backend returns a fraction (`1.0` when the achievement is unlocked). `get_display_name()`, `get_description()` and `get_icon_url()` return the locked or unlocked text and icon, whichever applies.
- `is_hidden` is `true` for an achievement the game should not show before it is unlocked.
- `stats` lists the stats that unlock the achievement, each a Dictionary with `name`, `current_value` and `threshold_value`.
- The icons are URLs. Download them with an `HTTPRequest` node.

## Unlock achievements with stats

In the Developer Portal, an achievement can unlock when stats reach thresholds, like 100 kills. Ingest the stat with `HStats` and EOS unlocks the achievement; `unlocked` is emitted when it does:

```gdscript
await HStats.ingest_stat_async("kills", 1)
```

See [Stats and leaderboards](./stats-and-leaderboards.md).

## When a call fails

A failed call returns `false` or an empty array, `HAchievements.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HAchievements.unlock_achievement_async"`). `EOS.Result.InvalidUser` means no player is logged in.

## Reference

- [HAchievements](../heos/hachievements.md) and [HAchievementData](../heos/hachievementdata.md)
- The [Achievements](../api/achievements.md) interface of the low-level API
