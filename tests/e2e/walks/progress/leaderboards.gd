extends "../../walk.gd"

const TITLE: String = "Climb the leaderboard: the leaderboards are listed, the top ranks of one are loaded and the player looks for its row"
const MISSION: String = "leaderboards"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_definitions", "EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_ranks", "EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_user_id"]


func player() -> void:
	when("the player opens Climb the leaderboard and presses List")
	if not await open_mission(MISSION) or not await press("definitions", "List"):
		return
	var listed: int = await settled("definitions")
	if listed == STEP_FAILED and "no leaderboards yet" in step_detail("definitions"):
		then_step_says("the step says the product has no leaderboards and where to add one", "definitions", "Add one in the Developer Portal")
		skip(NEEDS_PORTAL_SETUP, "the product has no leaderboards")
		return
	if not await then_step_done("the step counts the leaderboards", "definitions"):
		return
	var boards: int = table_rows("definitions")
	var picker: OptionButton = control("ranks", "Leaderboard")
	then("the table and the picker list the same leaderboards", boards > 0 and picker.item_count == boards, "%d rows, %d items" % [boards, picker.item_count])

	when("the player presses Load ranks for the first leaderboard")
	if not await press("ranks", "Load ranks"):
		return
	await then_step_done("the step counts the records", "ranks")
	then_step_says("it names the leaderboard", "ranks", " on %s." % picker.get_item_text(picker.selected))
	then("the table shows at most the top ten", table_rows("ranks") >= 0 and table_rows("ranks") <= 10, "%d rows" % table_rows("ranks"))

	when("the player presses Find me")
	if not await press("mine", "Find me"):
		return
	await then_step_done("the step shows the player's rank, or says it has no score yet", "mine", 5.0)
	then("it says one or the other", step_detail("mine").begins_with("You are #") or "You are not in the loaded ranks yet" in step_detail("mine"), step_detail("mine"))
	await then_complete()
