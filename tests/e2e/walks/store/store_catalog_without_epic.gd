extends "../../walk.gd"

const TITLE: String = "Browse the store: a Device ID player is told that the store needs an Epic account"
const MISSION: String = "store_catalog"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HAuth.has_epic_account"]


func player() -> void:
	when("the player opens Browse the store without an Epic account")
	if not await open_mission(MISSION):
		return
	await then_step_failed("the account step says the player has no Epic account and how to get one", "account", "This player has no Epic account. Sign out and sign in with Dev Auth, Account Portal or Persistent Auth", 5.0)
	then_equal("the offers step stays closed", step_state("offers"), STEP_TODO)
	then("its button is disabled", (control("offers", "Query offers") as BaseButton).disabled)

	when("the player presses Check again")
	if not await press("account", "Check"):
		return
	await then_step_failed("the step still says so", "account", "This player has no Epic account", 5.0)
