extends "../../walk.gd"

const TITLE: String = "Record a play session: the session begins for the player with a controller type and ends"
const MISSION: String = "metrics"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Metrics.MetricsInterface.begin_player_session", "EOS.Metrics.MetricsInterface.end_player_session"]
const LEAVES: Array = ["a player session of a few seconds in the product's metrics"]


func player() -> void:
	when("the player opens Record a play session, picks the gamepad and presses Begin session")
	if not await open_mission(MISSION) or not await choose("begin", "Controller", "Gamepad Control") or not await press("begin", "Begin session"):
		return
	await then_step_done("the step says the session started", "begin", 5.0)
	then_step_says("a Device ID player counts as an external account", "begin", "Session started as an external account")
	then_equal("the end step is open now", step_state("end"), STEP_ACTIVE)

	when("the player presses End session")
	if not await press("end", "End session"):
		return
	await then_step_done("the step says the session ended", "end", 5.0)
	await then_complete()
