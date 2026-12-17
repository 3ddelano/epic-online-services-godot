extends "../../walk.gd"

const TITLE: String = "Find your friends: a Device ID player sees every step skipped and is told that Friends needs an Epic account"
const MISSION: String = "friends_list"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HAuth.has_epic_account"]


func player() -> void:
	when("the player opens Find your friends without an Epic account")
	if not await open_mission(MISSION):
		return
	then("a banner says the mission needs an Epic account", "Needs a player signed in with an Epic account" in banner_text(), banner_text())
	then_equal("every step is skipped", [step_state("query"), step_state("list"), step_state("partner")], [STEP_SKIPPED, STEP_SKIPPED, STEP_SKIPPED])
	then_step_says("the steps say how to sign in to use Friends", "query", "Sign in with the Dev Auth Tool or Account Portal to use Friends")
	_begin("then", "the page says nothing ran here instead of Mission complete")
	await wait_until(func() -> bool: return complete_title() != "", CONTROL_LIMIT_S)
	check(complete_title() == "Nothing ran here", complete_title())
