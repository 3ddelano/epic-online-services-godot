extends "../../walk.gd"

const TITLE: String = "Report a player: without a second player the page says a player cannot report themselves"
const MISSION: String = "reports"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Reports.ReportsInterface.send_player_behavior_report"]


func player() -> void:
	when("the player opens Report a player alone and presses Looks good")
	if not await open_mission(MISSION) or not await press("write", "Looks good"):
		return
	await then_step_done("the step says the report is ready", "write", 5.0)

	when("the player presses Send report")
	if not await press("send", "Send report"):
		return
	await then_step_failed("the step asks to add Player 2 and says a player cannot report themselves", "send", "Add Player 2 and let it sign in first. A player cannot report themselves", 5.0)
