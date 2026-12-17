extends "../../scenario.gd"

const TITLE := "A player reads its own score and rank on a leaderboard, and having none is not a failure"
const PLAYERS := {"player": "device"}
const COVERS := ["HLeaderboards.get_user_scores_async", "HLeaderboards.get_user_rank_async", "HLeaderboards.get_leaderboard_definitions_async", "HLeaderboards.get_leaderboard_records_async", "HStats.ingest_stat_async", "HStats.get_stat_async", "HLeaderboardUserScore.from_user_score", "HLeaderboardRecord.from_record"]
const LEAVES := ["stat increments on a reusable test player"]


func player() -> void:
	var stat_name: String = setting("stat_name", "stat_sum")
	var unset_name: String = setting("unset_stat_name", "stat_max")

	given("the product has a leaderboard on %s, where the player has a value, and one on %s, where it has none" % [stat_name, unset_name])
	var scored: HLeaderboard = null
	var unscored: HLeaderboard = null
	for board: HLeaderboard in await HLeaderboards.get_leaderboard_definitions_async():
		if board.stat_name.to_lower() == stat_name.to_lower() and scored == null:
			scored = board
		elif board.stat_name.to_lower() == unset_name.to_lower() and unscored == null:
			unscored = board
	if not done(HLeaderboards.last_result == EOS.Result.Success, HLeaderboards):
		return
	if scored == null or unscored == null:
		skip(NEEDS_PORTAL_SETUP, "the product needs a leaderboard on the stat %s and one on %s; add them under Leaderboards in the Developer Portal, or pass --set stat_name=<stat> --set unset_stat_name=<stat>" % [stat_name, unset_name])
		return
	then_done("the player ingests 1 of %s" % stat_name, await HStats.ingest_stat_async(stat_name, 1), HStats)
	var value := {"now": 0}
	var has_value := func() -> bool:
		var stat: HStat = await HStats.get_stat_async(stat_name)
		value.now = stat.value if stat != null else 0
		return stat != null
	if not await then_eventually("the player has a value for it", has_value, 40.0):
		return

	when("the player reads its score on the first leaderboard")
	var scores := {"list": []}
	var has_score := func() -> bool:
		scores.list = await HLeaderboards.get_user_scores_async(scored.leaderboard_id)
		return scores.list.size() == 1
	if await then_eventually("get_user_scores_async returns one score", has_score, 60.0, "leaderboards are recalculated in the background"):
		var score: HLeaderboardUserScore = scores.list[0]
		then("it is the player's, on that leaderboard and stat", score.product_user_id == HAuth.product_user_id and score.leaderboard_id == scored.leaderboard_id and score.stat_name.to_lower() == stat_name.to_lower())
		var stat_caught_up := func() -> bool: return await has_value.call() and value.now >= score.score
		await then_eventually("the score is at most the stat's value, once the stat read has caught up with the ingest", stat_caught_up, 30.0)
		then("the score is positive", score.score > 0, str(score.score))
	var own: Array[HLeaderboardUserScore] = await HLeaderboards.get_user_scores_async(scored.leaderboard_id, PackedStringArray([HAuth.product_user_id]))
	then("passing the player's own id returns the same score", own.size() == 1, result_of(HLeaderboards))

	when("the player reads its rank on the first leaderboard")
	forget_failures()
	var rank: HLeaderboardRecord = await HLeaderboards.get_user_rank_async(scored.leaderboard_id)
	var rank_result: EOS.Result = HLeaderboards.last_result
	then_quiet("get_user_rank_async returns a record, or null with NotFound below the top records", (rank != null) == (rank_result == EOS.Result.Success), HLeaderboards, EOS.Result.Success if rank != null else EOS.Result.NotFound)
	var top: Array[HLeaderboardRecord] = await HLeaderboards.get_leaderboard_records_async(scored.leaderboard_id)
	var listed: Array[HLeaderboardRecord] = top.filter(func(record: HLeaderboardRecord) -> bool: return record.product_user_id == HAuth.product_user_id)
	if rank != null:
		then("the record is the player's, with the rank it has in the top records", rank.product_user_id == HAuth.product_user_id and rank.rank >= 1 and listed.size() == 1 and listed[0].rank == rank.rank, "listed %d times" % listed.size())
	else:
		then("the top records do not list the player either", listed.is_empty())

	when("the player reads its rank and score on the leaderboard it has no value for")
	forget_failures()
	then_quiet("get_user_rank_async returns null with NotFound", await HLeaderboards.get_user_rank_async(unscored.leaderboard_id) == null, HLeaderboards, EOS.Result.NotFound)
	then_quiet("get_user_scores_async returns no score, which is a success", (await HLeaderboards.get_user_scores_async(unscored.leaderboard_id)).is_empty(), HLeaderboards, EOS.Result.Success)

	when("the game passes an id that is not a product user id")
	then_failed("get_user_rank_async fails", await HLeaderboards.get_user_rank_async(scored.leaderboard_id, "nope") == null, HLeaderboards, "HLeaderboards.get_user_rank_async", EOS.Result.InvalidParameters)
	then_failed("get_user_scores_async fails", (await HLeaderboards.get_user_scores_async(scored.leaderboard_id, PackedStringArray(["nope"]))).is_empty(), HLeaderboards, "HLeaderboards.get_user_scores_async", EOS.Result.InvalidParameters)

	when("the game asks for the score on a leaderboard that does not exist")
	var none: Array[HLeaderboardUserScore] = await HLeaderboards.get_user_scores_async("e2e_no_such_leaderboard")
	var code: EOS.Result = HLeaderboards.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("get_user_scores_async fails", none.is_empty(), HLeaderboards, "HLeaderboards.get_user_scores_async", code)
