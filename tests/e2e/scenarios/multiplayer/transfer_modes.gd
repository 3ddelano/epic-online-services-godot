extends "../../scenario.gd"

const TITLE := "RPCs of every transfer mode and of several hundred kilobytes arrive whole over EOS"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.get_peer_ids"]
const RELIABLE_SIZE := 300000
const ORDERED_SIZE := 2000
const UNRELIABLE_SIZES: Array[int] = [1000, 1164, 3000]

var _received: Dictionary = {}


func host() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	given("the host has a game with the guest in it")
	if not done(await HMultiplayer.host_async({max_players = 2, bucket_id = tag}), HMultiplayer):
		return
	cleanup("the host leaves the game", _leave)
	publish("lobby_id", HMultiplayer.lobby.lobby_id)
	if not await then_eventually("the host sees the guest", func() -> bool: return HMultiplayer.get_peer_ids().size() == 1, 40.0):
		return
	await _exchange(HMultiplayer.get_peer_ids()[0], "guest")


func guest() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	if not done(await HMultiplayer.join_async(lobby_id), HMultiplayer):
		return
	cleanup("the guest leaves the game", _leave)
	if not await then_eventually("the guest sees the host as peer 1", func() -> bool: return HMultiplayer.get_peer_ids() == ([1] as Array[int]), 40.0):
		return
	await _exchange(1, "host")


func _exchange(peer_id: int, other: String) -> void:
	when("%s sends %s a reliable RPC of %d bytes" % [role, other, RELIABLE_SIZE])
	then_equal("rpc_id accepts it", rpc_id(peer_id, &"reliable_blob", RELIABLE_SIZE, _pattern(RELIABLE_SIZE)), OK)
	await then_eventually("%s receives the one from %s unchanged" % [role, other], func() -> bool: return _received.get("reliable:%d" % RELIABLE_SIZE, false), 60.0)

	when("%s sends an unreliable_ordered RPC of %d bytes, which EOS carries as reliable" % [role, ORDERED_SIZE])
	then_equal("rpc_id accepts it", rpc_id(peer_id, &"ordered_blob", ORDERED_SIZE, _pattern(ORDERED_SIZE)), OK)
	await then_eventually("%s receives the one from %s unchanged" % [role, other], func() -> bool: return _received.get("ordered:%d" % ORDERED_SIZE, false), 40.0)

	when("%s sends unreliable RPCs of %s bytes, again until they arrive since any of them can be lost" % [role, str(UNRELIABLE_SIZES)])
	var sends := {"error": OK}
	var all_arrived := func() -> bool:
		for size: int in UNRELIABLE_SIZES:
			var error: Error = rpc_id(peer_id, &"unreliable_blob", size, _pattern(size))
			if error != OK:
				sends.error = error
		return UNRELIABLE_SIZES.all(func(size: int) -> bool: return _received.get("unreliable:%d" % size, false))
	await then_eventually("%s receives every size from %s unchanged" % [role, other], all_arrived, 40.0)
	publish(role + "_done")
	await then_eventually("%s keeps sending until %s has them too" % [role, other], func() -> bool: return published(other + "_done") or not all_arrived.call(), 40.0)
	then_equal("every send returned OK", sends.error, OK)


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
func reliable_blob(size: int, bytes: PackedByteArray) -> void:
	_received["reliable:%d" % size] = bytes == _pattern(size)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func ordered_blob(size: int, bytes: PackedByteArray) -> void:
	_received["ordered:%d" % size] = bytes == _pattern(size)


@rpc("any_peer", "call_remote", "unreliable")
func unreliable_blob(size: int, bytes: PackedByteArray) -> void:
	_received["unreliable:%d" % size] = bytes == _pattern(size)
