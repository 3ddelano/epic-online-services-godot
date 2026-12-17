extends "../../scenario.gd"

const TITLE := "A player reads stats by name, a stat without a value is not a failure, and wrong names, ids and amounts fail"
const PLAYERS := {"player": "device"}
const COVERS := ["HStats.get_stats_async", "HStats.get_stat_async", "HStats.ingest_async", "HStats.ingest_stat_async", "HStat.from_stat"]
const LEAVES := ["stat increments on a reusable test player"]


func player() -> void:
	var stat_name: String = setting("stat_name", "stat_sum")
	var unset_name: String = setting("unset_stat_name", "stat_min")
	var unknown_name: String = "e2e_no_such_stat"

	given("the product has the stats %s and %s, and the player has a value for the first only" % [stat_name, unset_name])
	await HStats.get_stats_async("", PackedStringArray([stat_name, unset_name]))
	if HStats.last_result == EOS.Result.NotFound:
		skip(NEEDS_PORTAL_SETUP, "the product needs the stats %s and %s; create them under Stats in the Developer Portal, or pass --set stat_name=<name> --set unset_stat_name=<name>" % [stat_name, unset_name])
		return
	if not done(HStats.last_result == EOS.Result.Success, HStats):
		return
	forget_failures()
	then_done("the player ingests 1 of the first stat", await HStats.ingest_stat_async(stat_name, 1), HStats)
	var has_value := func() -> bool: return await HStats.get_stat_async(stat_name) != null
	if not await then_eventually("the player has a value for it", has_value, 40.0):
		return

	when("the player reads that stat")
	var stat: HStat = await HStats.get_stat_async(stat_name)
	if then("get_stat_async returns it", stat != null, result_of(HStats)):
		then("it has the name, a value and the player's id", stat.name.to_lower() == stat_name.to_lower() and stat.value >= 1 and stat.product_user_id == HAuth.product_user_id)
	var by_id: HStat = await HStats.get_stat_async(stat_name, HAuth.product_user_id)
	then("passing the player's own id reads the same stat", by_id != null and stat != null and by_id.value >= stat.value, result_of(HStats))

	when("the player reads a stat it has no value for")
	forget_failures()
	then_quiet("get_stat_async returns null with NotFound", await HStats.get_stat_async(unset_name) == null, HStats, EOS.Result.NotFound)

	when("the player reads both stats by name")
	var both: Array[HStat] = await HStats.get_stats_async("", PackedStringArray([stat_name, unset_name]))
	then_quiet("get_stats_async leaves out the one without a value", both.size() == 1 and both[0].name.to_lower() == stat_name.to_lower(), HStats, EOS.Result.Success)

	when("the game reads a name that is not a stat of the product")
	then_failed("get_stat_async fails with NotFound", await HStats.get_stat_async(unknown_name) == null, HStats, "HStats.get_stat_async", EOS.Result.NotFound)
	then_failed("get_stats_async fails with NotFound", (await HStats.get_stats_async("", PackedStringArray([stat_name, unknown_name]))).is_empty(), HStats, "HStats.get_stats_async", EOS.Result.NotFound)
	await wait_until(func() -> bool: return own_log().contains("HStats.get_stats_async failed: result_code=NotFound"), 5.0)
	then("the log names only the missing stat", own_log().contains("This product has no stat named %s;" % unknown_name))

	when("the game ingests a name that is not a stat of the product")
	then_quiet("ingest_stat_async returns true, as EOS does not check names", await HStats.ingest_stat_async(unknown_name, 1), HStats, EOS.Result.Success)
	then_failed("reading it still fails with NotFound", await HStats.get_stat_async(unknown_name) == null, HStats, "HStats.get_stat_async", EOS.Result.NotFound)

	when("the game ingests wrong amounts and names")
	then_failed("an empty Dictionary fails", not await HStats.ingest_async({}), HStats, "HStats.ingest_async", EOS.Result.InvalidParameters)
	then_failed("a String amount fails", not await HStats.ingest_async({stat_name: "5"}), HStats, "HStats.ingest_async", EOS.Result.InvalidParameters)
	then_failed("a float amount fails", not await HStats.ingest_async({stat_name: 1.5}), HStats, "HStats.ingest_async", EOS.Result.InvalidParameters)
	then_failed("an empty name fails", not await HStats.ingest_stat_async("", 1), HStats, "HStats.ingest_stat_async", EOS.Result.InvalidParameters)

	when("the game reads the stats of an id that is not a product user id")
	then_failed("get_stats_async fails", (await HStats.get_stats_async("nope")).is_empty(), HStats, "HStats.get_stats_async", EOS.Result.InvalidParameters)
	then_failed("get_stat_async fails", await HStats.get_stat_async(stat_name, "nope") == null, HStats, "HStats.get_stat_async", EOS.Result.InvalidParameters)

	when("the player starts three reads at the same time")
	var results: Array[int] = []
	var read := func() -> void:
		var stats: Array[HStat] = await HStats.get_stats_async("", PackedStringArray([stat_name]))
		results.append(stats.size())
	read.call()
	read.call()
	read.call()
	await then_eventually("all three return", func() -> bool: return results.size() == 3, 20.0)
	then_equal("each returns the stat", results, [1, 1, 1] as Array[int])
