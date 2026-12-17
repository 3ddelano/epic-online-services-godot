extends "../../scenario.gd"

const TITLE := "A player ingests a stat and reads the new value"
const PLAYERS := {"player": "device"}
const COVERS := ["HStats.get_stat_async", "HStats.ingest_stat_async", "HStats.ingest_async", "HStats.get_stats_async"]
const LEAVES := ["stat increments on a reusable test player"]


func player() -> void:
	var stat_name: String = setting("stat_name", "stat_sum")

	given("the product has the stat %s" % stat_name)
	await HStats.get_stats_async("", PackedStringArray([stat_name]))
	if HStats.last_result == EOS.Result.NotFound:
		skip(NEEDS_PORTAL_SETUP, "the product has no stat named %s; create it as a SUM stat under Stats in the Developer Portal, or pass --set stat_name=<name>" % stat_name)
		return
	if not done(HStats.last_result == EOS.Result.Success, HStats):
		return

	given("the player knows its current value")
	var before: HStat = await HStats.get_stat_async(stat_name)
	var start: int = before.value if before != null else 0
	then("get_stat_async returns the stat, or null with NotFound for a player without a value", before != null or HStats.last_result == EOS.Result.NotFound, result_of(HStats))

	when("the player ingests 5")
	then_done("ingest_stat_async returns true", await HStats.ingest_stat_async(stat_name, 5), HStats)
	var grew_by_five := func() -> bool:
		var stat: HStat = await HStats.get_stat_async(stat_name)
		return stat != null and stat.value == start + 5
	if not await then_eventually("the stat reads 5 more", grew_by_five, 40.0, "needs a SUM stat; stat reads can be stale for a few seconds"):
		return

	when("the player ingests 2 more through ingest_async")
	then_done("ingest_async returns true", await HStats.ingest_async({stat_name: 2}), HStats)
	var grew_by_seven := func() -> bool:
		for stat: HStat in await HStats.get_stats_async():
			if stat.name.to_lower() == stat_name.to_lower():
				return stat.value == start + 7
		return false
	await then_eventually("get_stats_async lists the stat with 7 more than at the start", grew_by_seven, 40.0, "stat reads can be stale for a few seconds")
