## A leaderboard definition, returned by [code]HLeaderboards.get_leaderboard_definitions_async[/code]
class_name HLeaderboard
extends RefCounted


## Unique id of the leaderboard
var leaderboard_id: String

## Name of the stat the leaderboard ranks by
var stat_name: String

## How the stat values are aggregated to rank the leaderboard
var aggregation: EOS.Leaderboards.LeaderboardAggregation = EOS.Leaderboards.LeaderboardAggregation.Min

## Unix timestamp of the start of the leaderboard, or [constant EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED]
var start_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED

## Unix timestamp of the end of the leaderboard, or [constant EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED]
var end_time: int = EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED


## Creates an [HLeaderboard] from a leaderboard definition [Dictionary] of the low-level API
static func from_definition(definition: Dictionary) -> HLeaderboard:
	var ret := HLeaderboard.new()
	ret.leaderboard_id = definition.get("leaderboard_id", "")
	ret.stat_name = definition.get("stat_name", "")
	ret.aggregation = definition.get("aggregation", EOS.Leaderboards.LeaderboardAggregation.Min)
	ret.start_time = definition.get("start_time", EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED)
	ret.end_time = definition.get("end_time", EOS.Leaderboards.LEADERBOARD_TIME_UNDEFINED)
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HLeaderboard")
