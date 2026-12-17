extends "../../walk.gd"

const TITLE: String = "Host a lobby: an empty bucket is refused, then the lobby is created, given a map, found by search and destroyed"
const MISSION: String = "host_lobby"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Lobby.LobbyInterface.create_lobby", "EOS.Lobby.LobbyInterface.update_lobby", "EOS.Lobby.LobbyInterface.create_lobby_search", "EOS.Lobby.LobbyInterface.destroy_lobby"]


func player() -> void:
	when("the player opens Host a lobby")
	if not await open_mission(MISSION):
		return
	then_equal("the first step is open and the later ones wait", [step_state("create"), step_state("map"), step_state("search"), step_state("close")], [STEP_ACTIVE, STEP_TODO, STEP_TODO, STEP_TODO])

	when("the player clears the bucket and presses Create lobby")
	if not await fill("create", "Bucket", "") or not await press("create", "Create lobby"):
		return
	await then_step_failed("the step asks for a bucket ID and nothing is created", "create", "Type a bucket ID", 5.0)

	when("the player types a bucket of this run, sets six members and presses Create lobby")
	if not await fill("create", "Bucket", "%s:walk" % tag) or not await enter("create", "Max members", "6") or not await press("create", "Create lobby"):
		return
	if not await then_step_done("the step says the lobby was created and the player owns it", "create"):
		return
	then_step_says("the step names the owner", "create", "You are its owner")

	when("the player picks the map Bellandur and presses Update lobby")
	if not await choose("map", "Map", "Bellandur") or not await press("map", "Update lobby"):
		return
	await then_step_done("the step shows the attribute", "map")
	then_step_says("the attribute is LEVEL = Bellandur", "map", "LEVEL = Bellandur")

	when("the player searches the bucket until the lobby shows up")
	var found: bool = false
	for attempt: int in 8:
		if not await press("search", "Search"):
			return
		await wait_until(func() -> bool: return step_state("search") in [STEP_DONE, STEP_FAILED], 30.0)
		if step_state("search") == STEP_DONE:
			found = true
			break
		await sleep(2.0)
	_begin("then", "the search lists the lobby with its map, its size and its owner")
	if not arrived(found, "the lobby was not in the results after 8 searches: %s" % step_summary("search")):
		return
	then_equal("the table has one row", table_rows("search"), 1)
	then("the row shows the map, one of six members and the player as owner", "Bellandur" in table_text("search") and "1 / 6" in table_text("search") and "(you)" in table_text("search"), table_text("search"))

	when("the player presses Destroy lobby")
	if not await press("close", "Destroy lobby"):
		return
	await then_step_done("the step says the lobby is destroyed", "close")
	await then_complete()
