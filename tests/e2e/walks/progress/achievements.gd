extends "../../walk.gd"

const TITLE: String = "Unlock an achievement: a new player loads the definitions and its progress, unlocks one and sees the count change"
const MISSION: String = "achievements"
const PLAYERS: Dictionary = {"player": "fresh"}
const COVERS: Array = ["EOS.Achievements.AchievementsInterface.query_definitions", "EOS.Achievements.AchievementsInterface.query_player_achievements", "EOS.Achievements.AchievementsInterface.unlock_achievements"]
const LEAVES: Array = ["an unlocked achievement on a throwaway player"]
const TIMEOUT: int = 240


func player() -> void:
	when("the player opens Unlock an achievement and presses Load")
	if not await open_mission(MISSION) or not await press("definitions", "Load"):
		return
	var loaded: int = await settled("definitions")
	if loaded == STEP_FAILED and "no achievements yet" in step_detail("definitions"):
		then_step_says("the step says the product has no achievements and where to add them", "definitions", "Add some in the Developer Portal")
		skip(NEEDS_PORTAL_SETUP, "the product has no achievements")
		return
	if not await then_step_done("the step counts the achievements", "definitions"):
		return
	var defined: int = table_rows("definitions")
	then("the table lists them, all locked for a new player", defined > 0 and not "| Unlocked |" in table_text("definitions") + " |", "%d rows" % defined)

	when("the player presses Load progress")
	if not await press("player", "Load progress"):
		return
	await then_step_done("the step says none is unlocked yet", "player")
	then_step_says("zero of all", "player", "0 of %d unlocked." % defined)

	var picker: OptionButton = control("unlock", "Achievement")
	then_equal("the picker offers every locked achievement", picker.item_count, defined)

	when("the player presses Unlock for the first one")
	if not await press("unlock", "Unlock"):
		return
	await then_step_done("the step says it is unlocked", "unlock", 40.0)
	then_step_says("it names the achievement", "unlock", "Unlocked ")
	await then_eventually("the progress step counts one unlocked", func() -> bool: return "1 of %d unlocked." % defined in step_detail("player"), 15.0, step_detail("player"))
	then_equal("the picker has one achievement less", picker.item_count, defined - 1)
	await then_complete()

