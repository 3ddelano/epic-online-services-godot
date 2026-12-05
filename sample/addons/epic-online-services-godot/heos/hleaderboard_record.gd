## A player's ranked record on a leaderboard, returned by [method HLeaderboards.get_leaderboard_records_async] and [method HLeaderboards.get_user_rank_async].
class_name HLeaderboardRecord
extends RefCounted


## Id of the leaderboard this record is on
var leaderboard_id: String

## Product user id of the player
var product_user_id: String

## Position on the leaderboard, starting at [code]1[/code]
var rank: int

## The player's score
var score: int

## The latest display name of the player, or an empty [String] when they have none
var display_name: String


## Creates an [HLeaderboardRecord] from a leaderboard record [Dictionary] of the low-level API
static func from_record(p_leaderboard_id: String, record: Dictionary) -> HLeaderboardRecord:
	var ret := HLeaderboardRecord.new()
	ret.leaderboard_id = p_leaderboard_id
	ret.product_user_id = record.get("user_id", "")
	ret.rank = record.get("rank", 0)
	ret.score = record.get("score", 0)
	ret.display_name = record.get("user_display_name", "")
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HLeaderboardRecord")
