extends "../../scenario.gd"

const TITLE := "A host and a guest who leave an EOS game at the same moment both leave cleanly"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HMultiplayer.leave_async", "HMultiplayer.host_async", "HMultiplayer.join_async"]
const ROUNDS := 3


func host() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	cleanup("the host leaves the game", _leave)
	for index: int in ROUNDS:
		given("round %d: the host has a game with the guest in it" % (index + 1))
		if not done(await HMultiplayer.host_async({max_players = 2, bucket_id = tag}), HMultiplayer):
			return
		publish("lobby_id_%d" % index, HMultiplayer.lobby.lobby_id)
		if not await then_eventually("the host sees the guest", func() -> bool: return HMultiplayer.get_peer_ids().size() == 1, 40.0):
			return
		if await receive("guest_in_%d" % index) == null:
			return
		publish("leave_at_%d" % index, Time.get_unix_time_from_system() + 1.5)
		await _leave_at(index)
		await receive("guest_left_%d" % index)


func guest() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	cleanup("the guest leaves the game", _leave)
	for index: int in ROUNDS:
		var lobby_id: String = await receive_text("lobby_id_%d" % index)
		if lobby_id == "":
			return
		if not done(await HMultiplayer.join_async(lobby_id), HMultiplayer):
			return
		if not await then_eventually("round %d: the guest sees the host" % (index + 1), func() -> bool: return HMultiplayer.get_peer_ids() == ([1] as Array[int]), 40.0):
			return
		publish("guest_in_%d" % index)
		await _leave_at(index)
		publish("guest_left_%d" % index)


func _leave_at(index: int) -> void:
	var leave_at: Variant = await receive("leave_at_%d" % index)
	if leave_at == null:
		return
	var reasons: Array[int] = []
	var on_ended := func(reason: HMultiplayer.EndReason) -> void: reasons.append(reason)
	HMultiplayer.ended.connect(on_ended)
	await wait_until(func() -> bool: return Time.get_unix_time_from_system() >= float(leave_at), 30.0, 0.005)
	when("round %d: %s leaves at the agreed moment" % [index + 1, role])
	var left: bool = not HMultiplayer.is_active() or await HMultiplayer.leave_async()
	then("leave_async returns true, or the game had just ended because the other player was faster", left, result_of(HMultiplayer))
	await sleep(1.0)
	then_equal("ended was emitted once", reasons.size(), 1)
	then("no game is active and the player is in no lobby", not HMultiplayer.is_active() and HLobbies.get_joined_lobbies().is_empty())
	then_no_failures("no call reported a failure")
	HMultiplayer.ended.disconnect(on_ended)


func _leave() -> bool:
	if not HMultiplayer.is_active():
		return true
	return await HMultiplayer.leave_async()
