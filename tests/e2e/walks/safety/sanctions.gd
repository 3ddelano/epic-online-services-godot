extends "../../walk.gd"

const TITLE: String = "Check for bans: a player without sanctions sees none and has nothing to appeal"
const MISSION: String = "sanctions"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Sanctions.SanctionsInterface.query_active_player_sanctions"]


func player() -> void:
	when("the player opens Check for bans and presses Query sanctions")
	if not await open_mission(MISSION) or not await press("query", "Query sanctions"):
		return
	await then_step_done("the step says how many sanctions are active", "query")
	if table_rows("query") > 0:
		then_step_says("the test player has an active sanction, which the step counts", "query", " active sanction")
		then("the appeal step is open with the sanction's reference id filled in", step_state("appeal") == STEP_ACTIVE and (control("appeal", "Reference id") as LineEdit).text != "")
		return
	then_step_says("there is none", "query", "No active sanctions")
	then_equal("the table is empty", table_rows("query"), 0)
	await then_step_skipped("the appeal step is skipped, since there is nothing to appeal", "appeal", 5.0)
	then_step_says("it says why", "appeal", "Nothing to appeal")
	await then_complete()
