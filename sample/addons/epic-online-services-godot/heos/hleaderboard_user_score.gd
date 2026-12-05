## A player's score on a leaderboard, returned by [method HLeaderboards.get_user_scores_async]. Unlike [HLeaderboardRecord] it has no rank.
class_name HLeaderboardUserScore
extends RefCounted


## Id of the leaderboard the score is for
var leaderboard_id: String

## Name of the stat the leaderboard ranks by
var stat_name: String

## Product user id of the player
var product_user_id: String

## The player's score, aggregated the way the leaderboard aggregates its stat
var score: int


## Creates an [HLeaderboardUserScore] from a leaderboard user score [Dictionary] of the low-level API
static func from_user_score(p_leaderboard_id: String, p_stat_name: String, user_score: Dictionary) -> HLeaderboardUserScore:
	var ret := HLeaderboardUserScore.new()
	ret.leaderboard_id = p_leaderboard_id
	ret.stat_name = p_stat_name
	ret.product_user_id = user_score.get("user_id", "")
	ret.score = user_score.get("score", 0)
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HLeaderboardUserScore")
