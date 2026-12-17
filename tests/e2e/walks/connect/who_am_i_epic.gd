extends "../../walk.gd"

const TITLE: String = "Who am I: an Epic account reads its profile, lists its linked accounts and maps back to its product user"
const MISSION: String = "who_am_i"
const PLAYERS: Dictionary = {"player": "epic"}
const COVERS: Array = ["EOS.UserInfo.UserInfoInterface.query_user_info", "EOS.UserInfo.UserInfoInterface.copy_user_info", "EOS.Connect.ConnectInterface.query_external_account_mappings", "EOS.Connect.ConnectInterface.get_external_account_mapping"]


func player() -> void:
	when("the player opens Who am I and presses Read profile")
	if not await open_mission(MISSION) or not await press("user_info", "Read profile"):
		return
	await then_step_done("the step says the profile was copied", "user_info")
	then_equal("the table has the four profile rows", table_rows("user_info"), 4)
	then("the display name is hidden, since the sample runs with --anonymize", "Display name | hidden" in table_text("user_info"), table_text("user_info"))

	when("the player presses List accounts")
	if not await press("accounts", "List accounts"):
		return
	await then_step_done("the step counts the linked accounts", "accounts")
	then("the table lists at least the Epic account", table_rows("accounts") >= 1 and "Epic" in table_text("accounts"), table_text("accounts"))

	when("the player presses Look up")
	if not await press("lookup", "Look up"):
		return
	await then_step_done("the Epic account maps back to the player's own product user", "lookup")
	then_step_says("the step says so", "lookup", "maps back to your own product user ID")
	await then_complete()
