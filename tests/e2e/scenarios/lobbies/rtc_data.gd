extends "../../scenario.gd"

const TITLE := "Two players in a lobby with a voice room send each other data messages up to the 1160 byte limit"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobby.rtc_send_data", "HLobby.rtc_send_data_raw", "HLobby.leave_async"]

var _values: Array = []
var _sizes: Dictionary = {}
var _senders: Dictionary = {}


func owner() -> void:
	given("the owner has a lobby with a voice room")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, rtc_room_enabled = true})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	lobby.rtc_data_received.connect(_on_data)
	await then_eventually("the owner is connected to the voice room", func() -> bool: return lobby.rtc_room_connected, 30.0)
	publish("lobby_id", lobby.lobby_id)
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	if not await then_eventually("the owner sees the member in the voice room", func() -> bool: return _in_room(lobby, member_id), 40.0):
		return
	await _exchange(lobby, member_id, "member")

	when("the owner sends a message of 1161 bytes, one more than a message can have")
	then_failed("rtc_send_data_raw fails with InvalidParameters and sends nothing", not lobby.rtc_send_data_raw(_pattern(HLobby.RTC_DATA_MAX_SIZE_BYTES + 1)), lobby, "HLobby.rtc_send_data_raw", EOS.Result.InvalidParameters)

	when("the owner sends a value that encodes to more than 1160 bytes")
	then_failed("rtc_send_data fails with InvalidParameters", not lobby.rtc_send_data({"text": "x".repeat(1200)}), lobby, "HLobby.rtc_send_data", EOS.Result.InvalidParameters)
	await sleep(1.5)
	publish("oversized_sent")
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	given("the member is in the owner's lobby and its voice room")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	lobby.rtc_data_received.connect(_on_data)
	await then_eventually("the member is connected to the voice room", func() -> bool: return lobby.rtc_room_connected, 30.0)
	publish("member_joined", HAuth.product_user_id)
	var owner_id: String = lobby.owner_product_user_id
	if not await then_eventually("the member sees the owner in the voice room", func() -> bool: return _in_room(lobby, owner_id), 40.0):
		return
	await _exchange(lobby, owner_id, "owner")
	if await receive("oversized_sent") == null:
		return
	then("the member got no message larger than the limit", _sizes.keys().all(func(size: int) -> bool: return size <= HLobby.RTC_DATA_MAX_SIZE_BYTES), str(_sizes.keys()))

	when("the member leaves the lobby and sends a message")
	then_done("leave_async returns true", await lobby.leave_async(), lobby)
	then_failed("rtc_send_data_raw fails with NotFound", not lobby.rtc_send_data_raw(_pattern(10)), lobby, "HLobby.rtc_send_data_raw", EOS.Result.NotFound)
	publish("member_done")


func _exchange(lobby: HLobby, other_id: String, other: String) -> void:
	var limit: int = HLobby.RTC_DATA_MAX_SIZE_BYTES
	var value := {"from": role, "run": tag, "numbers": [1, 2.5, true]}
	var theirs := {"from": other, "run": tag, "numbers": [1, 2.5, true]}
	when("%s sends %s a value and raw messages of 1 and %d bytes, repeated until they arrive since the channel is unreliable" % [role, other, limit])
	var sends := {"worked": 0, "failed": 0, "other_failures": []}
	var all_arrived := func() -> bool:
		for sent: bool in [lobby.rtc_send_data(value), lobby.rtc_send_data_raw(_pattern(1)), lobby.rtc_send_data_raw(_pattern(limit))]:
			if sent:
				sends.worked += 1
			else:
				sends.failed += 1
				if lobby.last_result != EOS.Result.UnexpectedError:
					sends.other_failures.append(result_of(lobby))
		return theirs in _values and _sizes.get(1, false) and _sizes.get(limit, false)
	await then_eventually("%s receives the value and both raw messages from %s unchanged" % [role, other], all_arrived, 40.0)
	then("the sends returned true, or now and then false with UnexpectedError right after joining (issue #712)", sends.worked >= 3 and sends.other_failures.is_empty(), "%d worked, %d failed, %s" % [sends.worked, sends.failed, str(sends.other_failures)])
	then("each message came with the sender's product user id", _senders.keys() == [other_id], "%d senders" % _senders.size())
	publish(role + "_received")
	var other_has_them := func() -> bool:
		if published(other + "_received"):
			return true
		all_arrived.call()
		return false
	await then_eventually("%s keeps sending until %s has them too" % [role, other], other_has_them, 40.0)
	forget_failures()


func _in_room(lobby: HLobby, product_user_id: String) -> bool:
	var found: HLobbyMember = lobby.get_member_by_product_user_id(product_user_id)
	return found != null and found.rtc_state.is_in_rtc_room


func _pattern(size: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(size)
	for index: int in size:
		bytes[index] = (index * 13 + size) & 0xff
	bytes[0] = 0xff
	return bytes


func _on_data(data: PackedByteArray, participant_id: String) -> void:
	_senders[participant_id] = true
	if data.size() > 0 and data[0] == 0xff:
		_sizes[data.size()] = data == _pattern(data.size())
	else:
		_values.append(bytes_to_var(data))
