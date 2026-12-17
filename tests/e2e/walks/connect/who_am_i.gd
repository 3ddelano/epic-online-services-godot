extends "../../walk.gd"

const TITLE: String = "Who am I: a Device ID player has no Epic profile to read, and lists its linked accounts"
const MISSION: String = "who_am_i"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Connect.ConnectInterface.query_product_user_id_mappings", "EOS.Connect.ConnectInterface.copy_all_product_user_external_accounts"]


func player() -> void:
	when("the player opens Who am I")
	if not await open_mission(MISSION):
		return
	await then_step_skipped("the profile step is skipped, since there is no Epic account", "user_info", 5.0)
	then_step_says("it says why", "user_info", "Signed in without an Epic account")
	await then_step_skipped("the lookup step is skipped too", "lookup", 5.0)

	when("the player presses List accounts")
	if not await press("accounts", "List accounts"):
		return
	await then_step_done("the step counts the linked accounts", "accounts")
	then_step_says("it says how many there are", "accounts", " linked account")
	then("the table has a row for each", step_detail("accounts").begins_with("%d linked" % table_rows("accounts")), "%d rows" % table_rows("accounts"))
	await then_complete()
