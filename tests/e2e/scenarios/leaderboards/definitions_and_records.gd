extends "../../scenario.gd"

const TITLE := "A player reads the leaderboard definitions and the top records, also for two leaderboards at the same time"
const PLAYERS := {"player": "device"}
const COVERS := ["HLeaderboards.get_leaderboard_definitions_async", "HLeaderboards.get_leaderboard_records_async", "HLeaderboard.from_definition", "HLeaderboardRecord.from_record"]


func player() -> void:
	when("the player reads the leaderboard definitions")
	var definitions: Array[HLeaderboard] = await HLeaderboards.get_leaderboard_definitions_async()
	if not done(HLeaderboards.last_result == EOS.Result.Success, HLeaderboards):
		return
	if definitions.is_empty():
		skip(NEEDS_PORTAL_SETUP, "the product has no leaderboards; add one under Leaderboards in the Developer Portal")
		return
	then("each has an id, a stat name and an aggregation", definitions.all(func(board: HLeaderboard) -> bool: return board.leaderboard_id != "" and board.stat_name != "" and board.aggregation in EOS.Leaderboards.LeaderboardAggregation.values()))

	when("the player reads the records of each leaderboard")
	var sizes := {}
	var ordered := true
	for board: HLeaderboard in definitions:
		var records: Array[HLeaderboardRecord] = await HLeaderboards.get_leaderboard_records_async(board.leaderboard_id)
		ordered = ordered and HLeaderboards.last_result == EOS.Result.Success and _is_ranked(records, board.leaderboard_id)
		sizes[board.leaderboard_id] = records.size()
	then("each query succeeds with ranks counting up from 1 and every record on its leaderboard", ordered, result_of(HLeaderboards))
	var busiest: String = definitions[0].leaderboard_id
	for leaderboard_id: String in sizes:
		if sizes[leaderboard_id] > sizes[busiest]:
			busiest = leaderboard_id

	when("the player asks for at most two records of the leaderboard with the most players")
	var top: Array[HLeaderboardRecord] = await HLeaderboards.get_leaderboard_records_async(busiest, 2)
	then_equal("the limit caps the result", top.size(), mini(2, sizes[busiest]))
	then("they are the best ranks", _is_ranked(top, busiest))

	when("the player reads every leaderboard at the same time, twice each")
	var parallel := {}
	var pending := {"count": 0}
	var read := func(leaderboard_id: String, key: String) -> void:
		var records: Array[HLeaderboardRecord] = await HLeaderboards.get_leaderboard_records_async(leaderboard_id)
		parallel[key] = records.size() if _is_ranked(records, leaderboard_id) else -1
		pending.count -= 1
	for board: HLeaderboard in definitions:
		for round_name: String in ["a", "b"]:
			pending.count += 1
			read.call(board.leaderboard_id, board.leaderboard_id + "/" + round_name)
	await then_eventually("all the calls return", func() -> bool: return pending.count == 0, 60.0)
	var mixed := PackedStringArray()
	for board: HLeaderboard in definitions:
		for round_name: String in ["a", "b"]:
			if absi(int(parallel.get(board.leaderboard_id + "/" + round_name, -1)) - int(sizes[board.leaderboard_id])) > 1:
				mixed.append(board.leaderboard_id)
	then("each call got the records of the leaderboard it asked for", mixed.is_empty(), ", ".join(mixed))

	when("the game reads a leaderboard that does not exist")
	forget_failures()
	var none: Array[HLeaderboardRecord] = await HLeaderboards.get_leaderboard_records_async("e2e_no_such_leaderboard")
	var code: EOS.Result = HLeaderboards.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("get_leaderboard_records_async fails", none.is_empty(), HLeaderboards, "HLeaderboards.get_leaderboard_records_async", code)
	then_failed("an empty leaderboard id fails with InvalidParameters", (await HLeaderboards.get_leaderboard_records_async("")).is_empty(), HLeaderboards, "HLeaderboards.get_leaderboard_records_async", EOS.Result.InvalidParameters)


func _is_ranked(records: Array[HLeaderboardRecord], leaderboard_id: String) -> bool:
	for index: int in records.size():
		var record: HLeaderboardRecord = records[index]
		if record.rank != index + 1 or record.leaderboard_id != leaderboard_id or record.product_user_id == "":
			return false
	return true
