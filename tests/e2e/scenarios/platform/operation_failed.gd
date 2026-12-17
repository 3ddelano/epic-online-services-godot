extends "../../scenario.gd"

const TITLE := "Every failed call is reported once through operation_failed with its own name, and expected empty results are not"
const PLAYERS := {"player": "device"}
const COVERS := ["HStats.get_stats_async", "HStats.get_stat_async", "HStats.ingest_async", "HAuth.get_external_accounts_async", "HAuth.get_user_info_async", "HStorage.load_async", "HStorage.delete_async", "HLeaderboards.get_user_scores_async", "HEcom.owns_item_async"]


func player() -> void:
	var seen: Array[String] = []
	HPlatform.operation_failed.connect(func(operation: String, code: EOS.Result) -> void: seen.append("%s=%s" % [operation, EOS.result_str(code)]))

	when("calls on different autoloads fail for different reasons")
	then_failed("a product user id that is not one fails with InvalidParameters", (await HStats.get_stats_async("not-an-id")).is_empty(), HStats, "HStats.get_stats_async", EOS.Result.InvalidParameters)
	then_failed("an empty ingest fails with InvalidParameters", not await HStats.ingest_async({}), HStats, "HStats.ingest_async", EOS.Result.InvalidParameters)
	then_failed("external accounts of a bad id fail with InvalidParameters", (await HAuth.get_external_accounts_async("zz")).is_empty(), HAuth, "HAuth.get_external_accounts_async", EOS.Result.InvalidParameters)
	then_failed("user info without an Epic account fails with InvalidUser", await HAuth.get_user_info_async() == null, HAuth, "HAuth.get_user_info_async", EOS.Result.InvalidUser)
	then_failed("a store call without an Epic account fails with InvalidUser", not await HEcom.owns_item_async("item"), HEcom, "HEcom.owns_item_async", EOS.Result.InvalidUser)
	then_failed("scores of a bad id fail with InvalidParameters", (await HLeaderboards.get_user_scores_async("any", PackedStringArray(["zz"]))).is_empty(), HLeaderboards, "HLeaderboards.get_user_scores_async", EOS.Result.InvalidParameters)
	then_equal("the game's own handler saw the same six reports in order", seen, ["HStats.get_stats_async=InvalidParameters", "HStats.ingest_async=InvalidParameters", "HAuth.get_external_accounts_async=InvalidParameters", "HAuth.get_user_info_async=InvalidUser", "HEcom.owns_item_async=InvalidUser", "HLeaderboards.get_user_scores_async=InvalidParameters"])

	when("a call that worked follows a failed one")
	await HStats.get_stats_async()
	then_quiet("last_result is Success again", true, HStats, EOS.Result.Success)

	when("the game asks for things that are not there yet")
	then_quiet("a missing cloud file loads as null with NotFound", await HStorage.load_async(tag + "-missing.dat") == null, HStorage, EOS.Result.NotFound)
	then_quiet("deleting a missing cloud file returns true", await HStorage.delete_async(tag + "-missing.dat"), HStorage, EOS.Result.Success)

	when("two calls that fail run at the same time")
	seen.clear()
	var finished := {"count": 0}
	var first := func() -> void:
		await HStats.get_stats_async("bad-one")
		finished.count += 1
	var second := func() -> void:
		await HStats.get_stat_async("stat_sum", "bad-two")
		finished.count += 1
	first.call()
	second.call()
	await then_eventually("both return", func() -> bool: return finished.count == 2, 15.0)
	seen.sort()
	then_equal("each is reported once under its own name", seen, ["HStats.get_stat_async=InvalidParameters", "HStats.get_stats_async=InvalidParameters"])
