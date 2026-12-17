extends "../../walk.gd"

const TITLE: String = "Report a player: a context that is not a JSON object is refused, then a report about Player 2 is checked and sent"
const MISSION: String = "reports"
const PLAYERS: Dictionary = {"player": "device", "other": "device"}
const COVERS: Array = ["EOS.Reports.ReportsInterface.send_player_behavior_report"]
const LEAVES: Array = ["a player report about a reusable test player, in the Developer Portal under Player Moderation"]
const TIMEOUT: int = 240


func player() -> void:
	when("the player opens Report a player, types a context that is not a JSON object and presses Looks good")
	if not await open_mission(MISSION) or not await fill("write", "Context (JSON object)", "[1, 2") or not await press("write", "Looks good"):
		return
	await then_step_failed("the step says the context must be a JSON object", "write", "JSON object", 5.0)

	when("the player picks Cheating, types what happened and a JSON object and presses Looks good")
	if not await choose("write", "Category", "Cheating") or not await fill("write", "Message", "Walk %s" % tag) or not await fill("write", "Context (JSON object)", "{\"run\": \"%s\"}" % run_id) or not await press("write", "Looks good"):
		return
	await then_step_done("the step says the report is ready", "write", 5.0)
	then_step_says("it names the category", "write", "Cheating report ready")

	if not await given_partner_signed_in():
		return
	when("the player presses Send report")
	if not await press("send", "Send report"):
		return
	await then_step_done("the step says the report about Player 2 was sent", "send")
	then_step_says("it names Player 2 and where to find the report", "send", "Report about Player 2 sent. Find it in the Developer Portal under Player Moderation")
	await then_complete()
	publish("sent")


func other() -> void:
	given("Player 2 stays signed in while Player 1 reports it")
	await receive("sent", 180.0)
