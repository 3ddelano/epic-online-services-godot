extends "../../scenario.gd"

const TITLE := "Two players in an HMultiplayer game on EOS send each other an RPC larger than one P2P packet"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.is_active", "HMultiplayer.is_host", "HMultiplayer.get_peer_ids", "HMultiplayer.leave_async"]
const SIZES: Array[int] = [1165, 5000]

var _received: Dictionary = {}


func host() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS

	when("the host starts a game for two players")
	if not then_done("host_async returns true", await HMultiplayer.host_async({max_players = 2, bucket_id = tag}), HMultiplayer):
		return
	cleanup("the host leaves the game", _leave)
	then("the game is active and this player hosts it", HMultiplayer.is_active() and HMultiplayer.is_host())
	publish("lobby_id", HMultiplayer.lobby.lobby_id)

	given("the guest is connected")
	if not await then_eventually("the host sees one peer", func() -> bool: return HMultiplayer.get_peer_ids().size() == 1, 40.0):
		return
	await _exchange(HMultiplayer.get_peer_ids()[0], "guest")


func guest() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return

	when("the guest joins the host's game")
	if not then_done("join_async returns true", await HMultiplayer.join_async(lobby_id), HMultiplayer):
		return
	cleanup("the guest leaves the game", _leave)
	then("the game is active and this player is not the host", HMultiplayer.is_active() and not HMultiplayer.is_host())
	if not await then_eventually("the guest sees the host as peer 1", func() -> bool: return HMultiplayer.get_peer_ids() == [1], 40.0):
		return
	await _exchange(1, "host")


func _exchange(peer_id: int, other: String) -> void:
	when("%s sends %s an RPC of %d bytes and one of %d bytes" % [role, other, SIZES[0], SIZES[1]])
	for size: int in SIZES:
		then_equal("rpc_id accepts %d bytes" % size, rpc_id(peer_id, &"blob", size, _pattern(size)), OK)
	for size: int in SIZES:
		await then_eventually("%s receives the %d bytes from %s unchanged" % [role, size, other], func() -> bool: return _received.get(size, false), 40.0)
	publish(role + "_done")
	await receive(other + "_done")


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
func blob(size: int, bytes: PackedByteArray) -> void:
	_received[size] = bytes == _pattern(size)
