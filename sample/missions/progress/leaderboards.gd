extends Mission

const TOP_ROWS := 10

var _boards_table: DataTable
var _ranks_table: DataTable
var _pick: OptionButton


func lead() -> String:
	return "A leaderboard ranks players by one stat over a time window. You set them up in the Developer Portal; the game only reads them. Here you list the leaderboards, load the top ranks and find your own row."


func how_it_works() -> String:
	return "Each leaderboard points at a stat and an aggregation (sum, max, min or latest), so it updates on its own when players ingest that stat. There is no call to submit a score.\n\nAs with stats, reading is query then copy: [b]query_leaderboard_ranks[/b] loads the top records into the SDK cache, [b]copy_leaderboard_record_by_index[/b] reads them in rank order, and [b]copy_leaderboard_record_by_user_id[/b] finds one player's row if they are in the loaded range. [b]query_leaderboard_user_scores[/b] reads any player's score for a stat, ranked or not.\n\nThe high-level [code]HLeaderboards[/code] wraps these as [code]get_leaderboard_records_async()[/code], [code]get_user_rank_async()[/code] and [code]get_user_scores_async()[/code]."


func docs() -> Array:
	return [
		["Leaderboards interface", "https://dev.epicgames.com/docs/game-services/leaderboards"],
		["Set up leaderboards in the Developer Portal", "https://dev.epicgames.com/docs/dev-portal/game-services/leaderboards"],
	]


func build() -> void:
	var defs := add_step("definitions", "List the leaderboards", "Fetch every leaderboard this product has.")
	_boards_table = table(["Leaderboard", "Stat", "Ranks by"], "List them to see what this product has.")
	defs.add_body(_boards_table)
	defs.add_action("List", _list, true)
	defs.repeatable = true

	var ranks := add_step("ranks", "Load the top ranks", "Pick a leaderboard and load its best scores.")
	_pick = option_input([])
	ranks.add_body(field("Leaderboard", _pick))
	_ranks_table = table(["Rank", "Player", "Score"], "Load the ranks to see the scores.")
	ranks.add_body(_ranks_table)
	ranks.add_action("Load ranks", _load_ranks, true)
	ranks.repeatable = true

	var mine := add_step("mine", "Find your row", "Look yourself up in the ranks you just loaded.")
	mine.add_action("Find me", _find_me, true)
	mine.repeatable = true


func _list() -> void:
	#region definitions
	var ret: Dictionary = await track(EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_definitions(EOS.Leaderboards.QueryLeaderboardDefinitionsOptions.new()), "query_leaderboard_definitions").completed
	var count := EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_definition_count()
	var boards := []
	for i in count:
		var copy_opts := EOS.Leaderboards.CopyLeaderboardDefinitionByIndexOptions.new()
		copy_opts.leaderboard_index = i
		var copy_ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			boards.append(copy_ret.leaderboard_definition)
	#endregion
	if not ok(ret):
		failed("definitions", ret)
		return
	_boards_table.clear()
	_pick.clear()
	for b in boards:
		var aggregation = EOS.Leaderboards.LeaderboardAggregation.find_key(b.aggregation)
		_boards_table.add_row([b.leaderboard_id, b.stat_name, aggregation if aggregation != null else str(b.aggregation)])
		_pick.add_item(b.leaderboard_id)
	if boards.is_empty():
		failed("definitions", "This product has no leaderboards yet. Add one in the Developer Portal.")
		return
	_pick.select(0)
	done("definitions", "%d leaderboard%s." % [boards.size(), "" if boards.size() == 1 else "s"])


func _leaderboard_id() -> String:
	return _pick.get_item_text(_pick.selected) if _pick.selected >= 0 else ""


func _load_ranks() -> void:
	var leaderboard_id := _leaderboard_id()
	if leaderboard_id == "":
		failed("ranks", "List the leaderboards first.")
		return
	#region ranks
	var opts := EOS.Leaderboards.QueryLeaderboardRanksOptions.new()
	opts.leaderboard_id = leaderboard_id
	var ret: Dictionary = await track(EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_ranks(opts), "query_leaderboard_ranks").completed
	var count := EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_record_count()
	var records := []
	for i in mini(count, TOP_ROWS):
		var copy_opts := EOS.Leaderboards.CopyLeaderboardRecordByIndexOptions.new()
		copy_opts.leaderboard_record_index = i
		var copy_ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			records.append(copy_ret.leaderboard_record)
	#endregion
	if not ok(ret):
		failed("ranks", ret)
		return
	_ranks_table.clear()
	_ranks_table.set_empty_text("Nobody has a score on this leaderboard yet.")
	for r in records:
		_ranks_table.add_row(["#%d" % r.rank, who(r.user_id), r.score])
	done("ranks", "%d record%s on %s." % [count, "" if count == 1 else "s", leaderboard_id])


func _find_me() -> void:
	#region mine
	var opts := EOS.Leaderboards.CopyLeaderboardRecordByUserIdOptions.new()
	opts.user_id = HAuth.product_user_id
	var ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_user_id(opts)
	#endregion
	record("copy_leaderboard_record_by_user_id", ret.result_code)
	if ok(ret):
		done("mine", "You are #%d with %d." % [ret.leaderboard_record.rank, ret.leaderboard_record.score])
	elif ret.result_code == EOS.Result.NotFound:
		done("mine", "You are not in the loaded ranks yet. Ingest this leaderboard's stat in Track a stat, then load the ranks again.")
	else:
		failed("mine", ret)
