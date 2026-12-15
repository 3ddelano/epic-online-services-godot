# Stats and leaderboards

A stat is a number EOS keeps per player, like kills, wins or the best lap time. You define stats in the Developer Portal (**Game Services > Stats**), each with an aggregation that says how new values combine with the stored one: `SUM` adds them, `LATEST` keeps the last, `MIN` and `MAX` keep the lowest or highest. A leaderboard ranks players by one stat, and [achievements](./achievements.md) can unlock when stats reach a threshold.

The `HStats` autoload ingests the local player's stats and reads any player's stats, and the `HLeaderboards` autoload reads leaderboards. Both work with any login, also an anonymous one (see [Which login a feature needs](../getting-started.md#which-login-a-feature-needs)).

## Quick start

```gdscript
func end_match(kills: int, won: bool) -> void:
	if not await HStats.ingest_async({"kills": kills, "wins": 1 if won else 0}):
		print("Could not save stats: ", EOS.result_str(HStats.last_result))


func show_stats() -> void:
	var stats := await HStats.get_stats_async()
	for stat in stats:
		print(stat.name, " = ", stat.value)
```

`end_match()` only ingests: a read right after an ingest can still return the values from before it (see [Read stats](#read-stats)), so the game shows the stats later, for example on a profile screen.

## Ingest stats

- `ingest_async(stats)` sends several stats in one request: a Dictionary of stat name to amount (an `int`). `ingest_stat_async(stat_name, amount)` sends one.
- EOS applies each stat's aggregation to the amount: with `SUM`, ingesting `1` adds one; with `MAX`, ingesting `42` keeps `42` when it is higher than the stored value.
- Only the local player's stats can be ingested from the game. Ingest when something happens or at the end of a match, rather than every frame.

## Read stats

```gdscript
var mine := await HStats.get_stats_async()
var their_wins := await HStats.get_stat_async("wins", other_product_user_id)
if their_wins:
	print("Wins: ", their_wins.value)
```

- `get_stats_async(product_user_id, stat_names)` returns a player's stats as `HStat` (`name`, `value`, `product_user_id`). Leave `product_user_id` empty for the local player, and `stat_names` empty for every stat.
- `get_stat_async(stat_name, product_user_id)` returns one stat as an `HStat`, or `null`. When the player has no value for it yet, `last_result` is `EOS.Result.NotFound` and `HPlatform.operation_failed` is not emitted.
- A stat the player has no value for yet is left out of `get_stats_async`. A name in `stat_names` that is not a stat of the game makes the call fail with `EOS.Result.NotFound`, and the log names it.
- EOS doesn't check stat names on ingest: `ingest_stat_async()` with a misspelled name succeeds and changes nothing. Use the names under **Stats** in the Developer Portal.
- A read right after `ingest_async()` returns can still give the old value: EOS applies an ingest a moment after it accepts it. In our tests the new value was there within about a second, but not always at once. To show the new value right away, work it out in the game from the value it already has, or read again after a second.
- Reading another player's stats depends on the client policy in the Developer Portal.

## Leaderboards

You create a leaderboard in the Developer Portal (**Game Services > Leaderboards**) from a stat, with its own aggregation and an optional start and end time, for example a weekly leaderboard.

```gdscript
func show_leaderboard() -> void:
	var top := await HLeaderboards.get_leaderboard_records_async("weekly_wins", 10)
	for record in top:
		print("%d. %s %d" % [record.rank, record.display_name, record.score])

	var mine := await HLeaderboards.get_user_rank_async("weekly_wins")
	if mine:
		print("You are #%d" % mine.rank)
	elif HLeaderboards.last_result == EOS.Result.NotFound:
		print("You are not ranked yet")
```

- `get_leaderboard_records_async(leaderboard_id, limit)` returns the top records, best first, as `HLeaderboardRecord` (`rank`, `score`, `display_name`, `product_user_id`). `limit` caps how many are returned; `0` returns all EOS sends.
- `get_user_rank_async(leaderboard_id, product_user_id)` returns one player's record, the local player by default. It returns `null` with `last_result` `EOS.Result.NotFound` when the player is not in the records EOS returns: they have no score yet, or rank below the top. That is expected, so it doesn't emit `HPlatform.operation_failed`.
- `get_user_scores_async(leaderboard_id, product_user_ids)` returns the scores of the given players whatever their rank, as `HLeaderboardUserScore`, for example to compare a player with their friends. It has no rank.
- `get_leaderboard_definitions_async()` returns every leaderboard of the game as `HLeaderboard` (`leaderboard_id`, `stat_name`, `aggregation`, `start_time`, `end_time`).
- EOS recalculates leaderboards in the background, so a stat ingested a moment ago can take a while to show up.

## When a call fails

A failed call returns `false`, `null` or an empty array. `HStats.last_result` or `HLeaderboards.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HStats.ingest_async"`). `EOS.Result.InvalidUser` means no player is logged in.

## Reference

- [HStats](../heos/hstats.md) and [HStat](../heos/hstat.md)
- [HLeaderboards](../heos/hleaderboards.md), [HLeaderboard](../heos/hleaderboard.md), [HLeaderboardRecord](../heos/hleaderboardrecord.md) and [HLeaderboardUserScore](../heos/hleaderboarduserscore.md)
- The [Stats](../api/stats.md) and [Leaderboards](../api/leaderboards.md) interfaces of the low-level API
