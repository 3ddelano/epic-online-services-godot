extends "../../scenario.gd"

const TITLE := "Three players without a login play an HMultiplayer game over ENet: quick join, names, RPCs of every size and the host leaving"
const PLAYERS := {"first": "device", "second": "device", "third": "device"}
const COVERS := ["HMultiplayer.quick_join_async", "HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.leave_async", "HMultiplayer.get_peer_ids", "HMultiplayer.get_peer_display_name", "HMultiplayer.get_peer_user_id", "HMultiplayer.is_host", "HMultiplayer.is_active"]
const SIGN_IN := false
const SIZES: Array[int] = [100, 1165, 60000]

var _received: Dictionary = {}
var _events := {"hosted": 0, "joined": 0, "join_failed": 0, "peer_joined": [], "peer_left": [], "ended": []}


func first() -> void:
	_watch()
	when("the first player, with no platform set up and no login, quick joins on a free port")
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async({port = _port(), max_players = 3}), HMultiplayer):
		return
	cleanup("the first player leaves the game", _leave)
	then("it hosts: hosted was emitted and it has no lobby", HMultiplayer.is_host() and _events.hosted == 1 and HMultiplayer.lobby == null)
	then("its default name is Player 1 and it has no product user id", HMultiplayer.get_peer_display_name(1) == "Player 1" and HMultiplayer.get_peer_user_id(1) == "")

	when("the first player hosts on the port it already uses")
	then_failed("host_async fails with AlreadyPending", not await HMultiplayer.host_async({port = _port()}), HMultiplayer, "HMultiplayer.host_async", EOS.Result.AlreadyPending)
	publish("hosting")
	if not await then_eventually("the first player sees two peers", func() -> bool: return _events.peer_joined.size() == 2, 40.0):
		return
	var names: Array = HMultiplayer.get_peer_ids().map(func(peer_id: int) -> String: return HMultiplayer.get_peer_display_name(peer_id))
	names.sort()
	then_equal("with the names their players set", names, ["second", "third"])
	await _exchange()
	if await receive("second_done") == null or await receive("third_done") == null:
		return

	when("the first player leaves the game")
	then_done("leave_async returns true", await HMultiplayer.leave_async(), HMultiplayer)
	then_equal("ended was emitted once with LEFT", _events.ended, [HMultiplayer.EndReason.LEFT])
	publish("first_left")
	await receive("second_saw_end")
	await receive("third_saw_end")


func second() -> void:
	_watch()
	HMultiplayer.display_name = "second"
	if await receive("hosting") == null:
		return
	when("the second player quick joins on the same port")
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async({port = _port(), max_players = 3}), HMultiplayer):
		return
	cleanup("the second player leaves the game", _leave)
	then("it joined the first player's game: joined was emitted, hosted not", not HMultiplayer.is_host() and _events.joined == 1 and _events.hosted == 0)
	await _guest_plays()


func third() -> void:
	_watch()
	HMultiplayer.display_name = "third"
	if await receive("hosting") == null:
		return
	when("the third player joins by address and port")
	if not then_done("join_async returns true", await HMultiplayer.join_async("127.0.0.1:%d" % _port()), HMultiplayer):
		return
	cleanup("the third player leaves the game", _leave)
	await _guest_plays()

	when("the third player joins an address that is not one")
	then_failed("join_async fails with InvalidParameters", not await HMultiplayer.join_async("127.0.0.1:99999"), HMultiplayer, "HMultiplayer.join_async", EOS.Result.InvalidParameters)

	then_failed("a port that is not a number fails the same way", not await HMultiplayer.join_async("localhost:abc"), HMultiplayer, "HMultiplayer.join_async", EOS.Result.InvalidParameters)
	then_failed("and so does a target that is not a String", not await HMultiplayer.join_async(7777), HMultiplayer, "HMultiplayer.join_async", EOS.Result.InvalidParameters)

	when("the third player joins a port nobody listens on, with a join timeout of 2 seconds")
	HMultiplayer.join_timeout = 2.0
	then_failed("join_async fails with NoConnection", not await HMultiplayer.join_async("127.0.0.1:%d" % _port()), HMultiplayer, "HMultiplayer.join_async", EOS.Result.NoConnection)
	then("no game is active", not HMultiplayer.is_active())


func _guest_plays() -> void:
	if not await then_eventually("%s sees the host and the other guest" % role, func() -> bool: return _events.peer_joined.size() == 2, 40.0):
		return
	then("the host is peer 1, named Player 1", 1 in HMultiplayer.get_peer_ids() and HMultiplayer.get_peer_display_name(1) == "Player 1")
	await _exchange()
	publish(role + "_done")
	if await receive("first_left") == null:
		return
	await then_eventually("ended is emitted for %s" % role, func() -> bool: return not _events.ended.is_empty(), 30.0)
	then_equal("once, with HOST_LEFT", _events.ended, [HMultiplayer.EndReason.HOST_LEFT])
	then_equal("peer_left was emitted for both other players", _events.peer_left.size(), 2)
	then("no game is active", not HMultiplayer.is_active())
	then_no_failures("the host leaving reported no failure")
	publish(role + "_saw_end")


func _exchange() -> void:
	when("%s sends every other player RPCs of %s bytes" % [role, str(SIZES)])
	for size: int in SIZES:
		then_equal("rpc accepts %d bytes" % size, rpc(&"blob", role, size, _pattern(size)), OK)
	var all_arrived := func() -> bool:
		return _received.size() == 2 and _received.values().all(func(sizes: Dictionary) -> bool: return sizes.size() == SIZES.size() and sizes.values().all(func(same: bool) -> bool: return same))
	await then_eventually("%s receives every size from both other players unchanged" % role, all_arrived, 40.0)


func _port() -> int:
	return 20000 + (tag.hash() % 20000)


func _watch() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.ENET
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


func _pattern(size: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(size)
	for index: int in size:
		bytes[index] = (index * 31 + size * 7 + (index >> 8)) & 0xff
	return bytes


@rpc("any_peer", "call_remote", "reliable")
func blob(sender: String, size: int, bytes: PackedByteArray) -> void:
	var sizes: Dictionary = _received.get(sender, {})
	sizes[size] = bytes == _pattern(size)
	_received[sender] = sizes
