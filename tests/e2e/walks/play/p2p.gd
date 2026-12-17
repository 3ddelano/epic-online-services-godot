extends "../../walk.gd"

const TITLE: String = "Play a P2P match: Player 2 joins Player 1's lobby, leaves before the start and joins again, the map arrives and Player 1 ends the match"
const MISSION: String = "p2p"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.leave_async", "HLobbies.search_by_product_user_id_async", "HMultiplayer.get_peer_user_id", "HMultiplayer.get_peer_display_name"]
const TIMEOUT: int = 360


func host() -> void:
	if not await given_partner_signed_in():
		return
	when("Player 1 opens Play a P2P match and presses Host")
	if not await open_mission(MISSION) or not await press("open", "Host"):
		return
	if not await then_step_done("the step says a lobby listens for P2P connections", "open", 60.0):
		return
	then_step_says("it names the transport's lobby", "open", "Listening for P2P connections")
	publish("hosting")
	await then_step_done("the next step completes when Player 2 connects", "partner", 150.0)
	then_step_says("it says Player 2 connected over EOS P2P", "partner", "is Player 2, signed in as Player 2, connected over EOS P2P")
	publish("connected once")

	when("Player 2 leaves the lobby before the match starts")
	await then_eventually("Player 1's step waits again and says Player 2 left the lobby", func() -> bool: return step_state("partner") == STEP_WAITING and "left the lobby. Waiting for Player 2 to connect" in step_detail("partner"), 60.0, step_summary("partner"))
	publish("host saw the leave")
	await then_step_done("the step completes again when Player 2 comes back", "partner", 150.0)

	when("Player 1 presses Start match")
	if not await press("start", "Start match"):
		return
	await then_step_done("the step says the match started on the map", "start", 20.0)
	then("the match is shown instead of the playground", not page().is_visible_in_tree())
	await receive("guest in match", 90.0)

	when("Player 1 presses Back to the playground over the match")
	if not await press_over_the_match("BackToPlayground"):
		return
	await then_step_done("the last step says the match is closed", "back", 60.0)
	then("the playground is shown again", page().is_visible_in_tree())
	then("nothing is hosted any more", not HMultiplayer.is_active())
	await then_complete()
	await receive("guest back", 90.0)


func guest() -> void:
	if not await then_follows(MISSION):
		return
	await receive("hosting", 120.0)
	if not await _find_and_join("Player 2 searches until Player 1's lobby shows up, then presses Join"):
		return
	await then_step_waiting("the next step waits for Player 1 to start the match", "wait", 10.0)
	await receive("connected once", 60.0)

	when("Player 2 presses Leave the lobby")
	if not await press("wait", "Leave the lobby"):
		return
	await then_step_skipped("the step is skipped, since Player 2 left before the match started", "wait", 30.0)
	await then_step_done("the last step says Player 2 left and to search again", "back", 10.0)
	then_step_says("it says how to join the next match", "back", "Left Player 1's game. Search again to join Player 1's next match")
	await receive("host saw the leave", 90.0)

	if not await _find_and_join("Player 2 searches again and presses Join"):
		return
	await then_step_done("the wait step completes when the map arrives through Player 1's spawner", "wait", 150.0)
	then_step_says("it says Player 2 is in the match", "wait", "The map arrived. You are in the match")
	publish("guest in match")
	await then_step_done("the last step completes when Player 1 ends the match", "back", 120.0)
	then_step_says("it says Player 1 ended the match", "back", "Player 1 ended the match")
	await then_eventually("the playground is shown again", func() -> bool: return page().is_visible_in_tree(), 15.0)
	await then_complete()
	publish("guest back")


func _find_and_join(text: String) -> bool:
	when(text)
	var found: bool = false
	for attempt: int in 10:
		if not await press("find", "Search"):
			return false
		if await settled("find", 40.0) < 0:
			return false
		if row_button("find", " / 4", "Join") != null:
			found = true
			break
		await sleep(2.0)
	_begin("then", "the search lists Player 1's lobby with a Join button")
	if not arrived(found, "no lobby of Player 1 after 10 searches: %s" % step_summary("find")):
		return false
	if not await press_in_row("find", " / 4", "Join"):
		return false
	if not await then_step_done("the step says Player 2 joined the lobby and connected to Player 1 over EOS P2P", "find", 90.0):
		return false
	return then_step_says("it names the transport and the peer", "find", "connected to Player 1 over EOS P2P as peer")
