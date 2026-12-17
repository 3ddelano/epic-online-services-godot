extends "../../scenario.gd"

const TITLE := "Three players in an HMultiplayer game on EOS see each other join and leave, and the game ends for a guest when the host leaves"
const PLAYERS := {"host": "device", "first_guest": "device", "second_guest": "device"}
const COVERS := ["HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.leave_async", "HMultiplayer.get_peer_ids", "HMultiplayer.get_peer_user_id", "HMultiplayer.get_peer_display_name", "HMultiplayer.is_active", "HMultiplayer.is_host", "HLobbies.search_by_bucket_id_async"]
const TIMEOUT := 180

var _events := {"hosted": 0, "joined": 0, "join_failed": 0, "peer_joined": [], "peer_left": [], "ended": []}


func host() -> void:
	_watch()
	when("the host starts a game for three players under a name of its own")
	if not then_done("host_async returns true", await HMultiplayer.host_async({max_players = 3, bucket_id = tag, attributes = {e2e_mode = "coop"}}), HMultiplayer):
		return
	cleanup("the host leaves the game", _leave)
	then_equal("hosted was emitted once", _events.hosted, 1)
	var lobby: HLobby = HMultiplayer.lobby
	then("the game's lobby is public, has three slots and the attribute, and no host migration", lobby != null and lobby.max_members == 3 and lobby.get_attribute_value("e2e_mode") == "coop" and not lobby.allow_host_migration and lobby.permission_level == EOS.Lobby.LobbyPermissionLevel.PublicAdvertised)
	then("the host is peer 1 and knows itself by id and name", HMultiplayer.get_peer_user_id(1) == HAuth.product_user_id and HMultiplayer.get_peer_display_name(1) == "host")
	publish("lobby_id", lobby.lobby_id)

	given("both guests joined")
	if not await then_eventually("peer_joined was emitted for two peers", func() -> bool: return _events.peer_joined.size() == 2, 60.0):
		return
	var first_id: String = await receive_text("first_guest_id")
	var second_id: String = await receive_text("second_guest_id")
	var peers: Array[int] = HMultiplayer.get_peer_ids()
	then_equal("get_peer_ids returns the two peers", peers.size(), 2)
	var names: Array = peers.map(func(peer_id: int) -> String: return HMultiplayer.get_peer_display_name(peer_id))
	names.sort()
	then_equal("each peer has the name its player set", names, ["first_guest", "second_guest"])
	var user_ids: Array = peers.map(func(peer_id: int) -> String: return HMultiplayer.get_peer_user_id(peer_id))
	then("and the product user id of its player", first_id in user_ids and second_id in user_ids)
	then("an unknown peer has neither", HMultiplayer.get_peer_user_id(12345) == "" and HMultiplayer.get_peer_display_name(12345) == "")
	then_equal("the lobby has three members", lobby.members.size(), 3)

	when("the host hosts or joins again while the game runs")
	then_failed("host_async fails with AlreadyPending", not await HMultiplayer.host_async({bucket_id = tag}), HMultiplayer, "HMultiplayer.host_async", EOS.Result.AlreadyPending)
	then_failed("join_async fails with AlreadyPending", not await HMultiplayer.join_async(lobby.lobby_id), HMultiplayer, "HMultiplayer.join_async", EOS.Result.AlreadyPending)
	then("the game still runs", HMultiplayer.is_active() and HMultiplayer.is_host() and HMultiplayer.get_peer_ids().size() == 2)
	publish("all_connected")

	given("the second guest left")
	if await receive("second_guest_left") == null:
		return
	await then_eventually("peer_left was emitted for it on the host", func() -> bool: return _events.peer_left.size() == 1, 40.0)
	then("one peer is left, the first guest", HMultiplayer.get_peer_ids().size() == 1 and HMultiplayer.get_peer_user_id(HMultiplayer.get_peer_ids()[0]) == first_id)
	await then_eventually("the lobby has two members", func() -> bool: return lobby.members.size() == 2, 20.0)

	if await receive("first_guest_saw_it") == null:
		return

	when("the host leaves the game")
	then_done("leave_async returns true", await HMultiplayer.leave_async(), HMultiplayer)
	then_equal("ended was emitted once with LEFT", _events.ended, [HMultiplayer.EndReason.LEFT])
	then_equal("peer_left was emitted for the remaining guest too", _events.peer_left.size(), 2)
	then("no game is active and its lobby is gone", not HMultiplayer.is_active() and HMultiplayer.lobby == null and HLobbies.get_joined_lobbies().is_empty())
	then_failed("leaving again fails with InvalidState", not await HMultiplayer.leave_async(), HMultiplayer, "HMultiplayer.leave_async", EOS.Result.InvalidState)
	publish("host_left")
	await receive("first_guest_done")


func first_guest() -> void:
	_watch()
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	when("the first guest joins the game by its lobby id")
	if not then_done("join_async returns true", await HMultiplayer.join_async(lobby_id), HMultiplayer):
		return
	cleanup("the first guest leaves the game", _leave)
	then("joined was emitted once and neither hosted nor join_failed", _events.joined == 1 and _events.hosted == 0 and _events.join_failed == 0)
	publish("first_guest_id", HAuth.product_user_id)
	if not await then_eventually("the first guest sees the host and the other guest", func() -> bool: return _events.peer_joined.size() == 2, 60.0):
		return
	then("the host is peer 1 with the host's name and the lobby owner's id", HMultiplayer.get_peer_display_name(1) == "host" and HMultiplayer.get_peer_user_id(1) == HMultiplayer.lobby.owner_product_user_id)
	var others: Array = HMultiplayer.get_peer_ids().filter(func(peer_id: int) -> bool: return peer_id != 1)
	then("the other peer has the second guest's name", others.size() == 1 and HMultiplayer.get_peer_display_name(others[0]) == "second_guest")

	given("the second guest left")
	if await receive("second_guest_left") == null:
		return
	await then_eventually("peer_left was emitted for it on the first guest", func() -> bool: return _events.peer_left == others, 40.0)
	then("the game goes on with the host", HMultiplayer.is_active() and HMultiplayer.get_peer_ids() == ([1] as Array[int]))
	publish("first_guest_saw_it")

	given("the host left")
	if await receive("host_left") == null:
		return
	await then_eventually("ended is emitted for the first guest", func() -> bool: return not _events.ended.is_empty(), 40.0)
	then_equal("once, with HOST_LEFT", _events.ended, [HMultiplayer.EndReason.HOST_LEFT])
	then("peer_left was emitted for the host", 1 in _events.peer_left)
	await then_eventually("no game is active and the guest is in no lobby", func() -> bool: return not HMultiplayer.is_active() and HMultiplayer.lobby == null and HLobbies.get_joined_lobbies().is_empty(), 20.0)
	then_no_failures("the host leaving reported no failure to the guest")
	publish("first_guest_done")


func second_guest() -> void:
	_watch()
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	when("the second guest finds the game in the bucket and joins the search result")
	var search := {"found": null}
	var bucket_search := func() -> bool:
		for candidate: HLobby in await HLobbies.search_by_bucket_id_async(tag):
			if candidate.lobby_id == lobby_id:
				search.found = candidate
		return search.found != null
	if not await then_eventually("the search finds the game's lobby", bucket_search, 40.0, "search indexes lag a few seconds"):
		return
	if not then_done("join_async returns true", await HMultiplayer.join_async(search.found), HMultiplayer):
		return
	cleanup("the second guest leaves the game", _leave)
	publish("second_guest_id", HAuth.product_user_id)
	if not await then_eventually("the second guest sees the host and the other guest", func() -> bool: return _events.peer_joined.size() == 2, 60.0):
		return
	if await receive("all_connected") == null:
		return

	when("the second guest leaves the game")
	then_done("leave_async returns true", await HMultiplayer.leave_async(), HMultiplayer)
	then_equal("ended was emitted once with LEFT", _events.ended, [HMultiplayer.EndReason.LEFT])
	then_equal("peer_left was emitted for both other players", _events.peer_left.size(), 2)
	then("no game is active", not HMultiplayer.is_active() and HMultiplayer.get_peer_ids().is_empty())
	publish("second_guest_left")
	await receive("host_left")


func _watch() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	HMultiplayer.display_name = role
	HMultiplayer.hosted.connect(func() -> void: _events.hosted += 1)
	HMultiplayer.joined.connect(func() -> void: _events.joined += 1)
	HMultiplayer.join_failed.connect(func() -> void: _events.join_failed += 1)
	HMultiplayer.peer_joined.connect(func(peer_id: int) -> void: _events.peer_joined.append(peer_id))
	HMultiplayer.peer_left.connect(func(peer_id: int) -> void: _events.peer_left.append(peer_id))
	HMultiplayer.ended.connect(func(reason: HMultiplayer.EndReason) -> void: _events.ended.append(reason))


func _leave() -> bool:
	if not HMultiplayer.is_active():
		return true
	return await HMultiplayer.leave_async()
