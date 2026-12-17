extends "../../walk.gd"

const TITLE: String = "Gate by age: the age gate is read, or the page says Kids Web Services must be enabled for the product"
const MISSION: String = "kws"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.KWS.KWSInterface.query_age_gate"]


func player() -> void:
	when("the player opens Gate by age")
	if not await open_mission(MISSION):
		return
	then("a banner says the feature needs portal setup", "must be set up for your deployment in the Epic Developer Portal" in banner_text(), banner_text())

	when("the player presses Query age gate")
	if not await press("age_gate", "Query age gate"):
		return
	var asked: int = await settled("age_gate")
	if asked < 0:
		return
	if asked == STEP_DONE:
		then_step_says("the step shows the age of consent for the player's country", "age_gate", "Age of consent in ")
		then_equal("the next step is open", step_state("create_user"), STEP_ACTIVE)
		return
	then_step_says("the step says the call failed and that KWS must be enabled and configured in the Developer Portal", "age_gate", "KWS must be enabled and configured for this product in the Developer Portal")
	then_equal("the later steps stay closed", [step_state("create_user"), step_state("permissions"), step_state("request")], [STEP_TODO, STEP_TODO, STEP_TODO])
	then("their buttons are disabled", (control("create_user", "Create KWS user") as BaseButton).disabled)
