extends "../../walk.gd"

const TITLE: String = "Find your friends: an Epic account fetches its friends, lists them and checks how it stands with Player 2"
const MISSION: String = "friends_list"
const PLAYERS: Dictionary = {"player": "epic", "other": "epic"}
const COVERS: Array = ["EOS.Friends.FriendsInterface.query_friends", "EOS.Friends.FriendsInterface.get_all_friends", "EOS.Friends.FriendsInterface.get_status"]
const TIMEOUT: int = 240


func player() -> void:
	when("the player opens Find your friends and presses Query friends")
	if not await open_mission(MISSION) or not await press("query", "Query friends"):
		return
	await then_step_done("the step counts the friends of the account", "query")
	then_step_says("it says how many", "query", " on this account.")

	when("the player presses Read list")
	if not await press("list", "Read list"):
		return
	await then_step_done("the step lists them", "list", 60.0)
	var listed: int = table_rows("list")
	then("the table has a row for each friend, with the names hidden", listed == 0 or (step_detail("list").begins_with("%d friend" % listed) and "Friend 1 | " in table_text("list")), "%d rows; %s" % [listed, step_detail("list")])

	if not await given_partner_signed_in():
		return
	when("the player presses Check status")
	if not await press("partner", "Check status"):
		return
	await then_step_done("the step says how the player stands with Player 2", "partner", 5.0)
	then("it says they are friends, or names the status", "You and Player 2 are friends" in step_detail("partner") or "Status with Player 2: " in step_detail("partner"), step_detail("partner"))
	await then_complete()
	publish("checked")


func other() -> void:
	given("Player 2 stays signed in while Player 1 checks")
	await receive("checked", 180.0)
