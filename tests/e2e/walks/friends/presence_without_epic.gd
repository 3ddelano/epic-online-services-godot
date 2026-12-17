extends "../../walk.gd"

const TITLE: String = "Set your status: a Device ID player sees every step skipped and is told that Presence needs an Epic account"
const MISSION: String = "presence"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HAuth.has_epic_account"]


func player() -> void:
	when("the player opens Set your status without an Epic account")
	if not await open_mission(MISSION):
		return
	then("a banner says the mission needs an Epic account", "Needs a player signed in with an Epic account" in banner_text(), banner_text())
	then_equal("every step is skipped", [step_state("set"), step_state("read"), step_state("partner")], [STEP_SKIPPED, STEP_SKIPPED, STEP_SKIPPED])
	then_step_says("the steps say that Presence needs an Epic account", "set", "Presence needs an Epic account")
	_begin("then", "the page says nothing ran here instead of Mission complete")
	await wait_until(func() -> bool: return complete_title() != "", CONTROL_LIMIT_S)
	check(complete_title() == "Nothing ran here", complete_title())
