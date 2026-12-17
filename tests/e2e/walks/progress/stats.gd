extends "../../walk.gd"

const TITLE: String = "Track a stat: an empty name is refused, then an amount is sent, the stats are read back and one is copied by name"
const MISSION: String = "stats"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Stats.StatsInterface.ingest_stat", "EOS.Stats.StatsInterface.query_stats", "EOS.Stats.StatsInterface.copy_stat_by_name"]
const LEAVES: Array = ["stat increments on a reusable test player"]


func player() -> void:
	var stat_name: String = setting("stat_name", "stat_sum")
	when("the player opens Track a stat, clears the stat name and presses Ingest")
	if not await open_mission(MISSION) or not await fill("ingest", "Stat name", "") or not await press("ingest", "Ingest"):
		return
	await then_step_failed("the step asks for the name of a stat", "ingest", "Enter the name of a stat", 5.0)

	when("the player types the stat's name and the amount 3 and presses Ingest")
	if not await fill("ingest", "Stat name", stat_name) or not await enter("ingest", "Amount", "3") or not await press("ingest", "Ingest"):
		return
	await then_step_done("the step says what was sent", "ingest")
	then_step_says("it names the amount and the stat", "ingest", "Sent +3 to %s." % stat_name)

	when("the player presses Query stats")
	if not await press("query", "Query stats"):
		return
	await then_step_done("the step counts the player's stats", "query")
	if table_rows("query") == 0 or not stat_name in table_text("query"):
		then("the table is empty, so this product has no such stat", true)
		skip(NEEDS_PORTAL_SETUP, "the product has no stat named %s; pass another with --set stat_name=<name>" % stat_name)
		return
	then("the table lists the stat", stat_name in table_text("query"), table_text("query"))

	when("the player presses Copy stat")
	if not await press("copy", "Copy stat"):
		return
	await then_step_done("the step shows the stat's value", "copy", 5.0)
	then_step_says("it names the stat", "copy", "%s is " % stat_name)
	await then_complete()
