extends "../../scenario.gd"

const TITLE := "A player who quick joins on EOS hosts when no game has a free slot, and the next player joins that game"
const PLAYERS := {"first": "device", "second": "device", "third": "device"}
const COVERS := ["HMultiplayer.quick_join_async", "HMultiplayer.is_host", "HMultiplayer.is_active", "HMultiplayer.get_peer_ids", "HMultiplayer.leave_async", "HLobbies.search_by_attribute_async"]
const TIMEOUT := 180

var _events := {"hosted": 0, "joined": 0, "join_failed": 0}


func first() -> void:
	_watch()
	HMultiplayer.quick_join_recheck_time = 0.0
	when("the first player quick joins a mode nobody plays, with the recheck turned off")
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async(_settings()), HMultiplayer):
		return
	cleanup("the first player leaves the game", _leave)
	then("it hosts a game: hosted was emitted once, joined not", HMultiplayer.is_host() and _events.hosted == 1 and _events.joined == 0)
	then("the game's lobby has the mode and two slots", HMultiplayer.lobby != null and HMultiplayer.lobby.get_attribute_value("e2e_mode") == "duel" and HMultiplayer.lobby.max_members == 2)
	publish("lobby_id", HMultiplayer.lobby.lobby_id)
	await then_eventually("the second player becomes its peer", func() -> bool: return HMultiplayer.get_peer_ids().size() == 1, 90.0)
	publish("first_has_peer")
	await receive("third_done")


func second() -> void:
	_watch()
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	given("a search for the mode finds the first player's game")
	if not await then_eventually("the search returns its lobby", _finds.bind(lobby_id), 40.0, "search indexes lag a few seconds"):
		return

	when("the second player quick joins the same mode")
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async(_settings()), HMultiplayer):
		return
	cleanup("the second player leaves the game", _leave)
	then("it joined instead of hosting: joined was emitted once, hosted not", not HMultiplayer.is_host() and _events.joined == 1 and _events.hosted == 0)
	then_equal("it is in the first player's lobby", HMultiplayer.lobby.lobby_id == lobby_id, true)
	await then_eventually("the first player is its peer 1", func() -> bool: return HMultiplayer.get_peer_ids() == ([1] as Array[int]), 40.0)
	if await receive("first_has_peer") == null:
		return
	publish("game_full")
	await receive("third_done")


func third() -> void:
	_watch()
	HMultiplayer.quick_join_recheck_time = 0.0
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "" or await receive("game_full", 150.0) == null:
		return
	given("the first game is full and a search shows it without an open slot")
	var full := func() -> bool:
		for candidate: HLobby in await HLobbies.search_by_attribute_async(_filters()):
			if candidate.lobby_id == lobby_id:
				return candidate.open_slots == 0
		return false
	if not await then_eventually("the search returns it with no open slot", full, 40.0, "search indexes lag a few seconds"):
		return

	when("the third player quick joins the same mode")
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async(_settings()), HMultiplayer):
		return
	cleanup("the third player leaves the game", _leave)
	then("it hosts a game of its own", HMultiplayer.is_host() and _events.hosted == 1 and _events.joined == 0 and HMultiplayer.lobby.lobby_id != lobby_id)
	then_no_failures("skipping the full game reported no failure")

	when("the third player quick joins with a setting HMultiplayer does not take")
	then_done("it leaves its game first", await HMultiplayer.leave_async(), HMultiplayer)
	then_failed("quick_join_async fails with InvalidParameters", not await HMultiplayer.quick_join_async({bucket_id = tag, permission_level = 0}), HMultiplayer, "HMultiplayer.quick_join_async", EOS.Result.InvalidParameters)
	then_equal("join_failed was emitted", _events.join_failed, 1)
	publish("third_done")


func _settings() -> Dictionary:
	return {max_players = 2, bucket_id = tag, attributes = {e2e_mode = "duel"}}


func _filters() -> Array:
	return [{key = EOS.Lobby.SEARCH_BUCKET_ID, value = tag}, {e2e_mode = "duel"}]


func _finds(lobby_id: String) -> bool:
	for candidate: HLobby in await HLobbies.search_by_attribute_async(_filters()):
		if candidate.lobby_id == lobby_id:
			return true
	return false


func _watch() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	HMultiplayer.hosted.connect(func() -> void: _events.hosted += 1)
	HMultiplayer.joined.connect(func() -> void: _events.joined += 1)
	HMultiplayer.join_failed.connect(func() -> void: _events.join_failed += 1)


func _leave() -> bool:
	if not HMultiplayer.is_active():
		return true
	return await HMultiplayer.leave_async()
