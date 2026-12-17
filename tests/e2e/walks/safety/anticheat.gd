extends "../../walk.gd"

const TITLE: String = "Protect a match: without the Easy Anti-Cheat bootstrapper the page skips every step and says why"
const MISSION: String = "anticheat"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HPlatform.is_anticheat_client_available"]


func player() -> void:
	when("the player opens Protect a match in a game that the bootstrapper did not start")
	if not await open_mission(MISSION):
		return
	then("a banner says what anti-cheat needs", "Easy Anti-Cheat needs its bootstrapper and a protected build" in banner_text(), banner_text())
	if HPlatform.is_anticheat_client_available():
		await then_step_done("the anti-cheat client runs, so the first step is done", "available", 5.0)
		return
	await then_step_skipped("the first step is skipped", "available", 5.0)
	then_step_says("it says the game was not started through the bootstrapper", "available", "not started through the Easy Anti-Cheat bootstrapper")
	then_equal("the other steps are skipped too", [step_state("begin"), step_state("register"), step_state("messages"), step_state("end")], [STEP_SKIPPED, STEP_SKIPPED, STEP_SKIPPED, STEP_SKIPPED])
	then_step_says("they say what is needed", "begin", "needs a build started by the anti-cheat bootstrapper")
	_begin("then", "the page says nothing ran here instead of Mission complete")
	await wait_until(func() -> bool: return complete_title() != "", CONTROL_LIMIT_S)
	check(complete_title() == "Nothing ran here", complete_title())
