extends Mission

const BUCKET := "eosg-sample:data"

var _lobby_id := ""
var _room_name := ""
var _invite_id := ""
var _notify_id := 0
var _message: LineEdit
var _log: DataTable


func lead() -> String:
	return "A lobby's room can carry small data packets as well as voice. You open a room with a data channel, %s joins, and you swap short messages through it." % partner_name()


func guest_lead() -> String:
	return "Player 1 opens a lobby whose room has a data channel and invites you. Join it, listen, and answer Player 1's message."


func how_it_works() -> String:
	return "RTC data rides on the same room as lobby voice. The room only opens a data channel when the members ask for it: set [code]EnableDataChannel[/code] in [code]local_rtc_options.flags[/code] when you create or join the lobby.\n\n[code]send_data[/code] sends up to [code]EOS.RTCData.MAX_PACKET_SIZE_BYTES[/code] bytes to everyone in the room. Each receiver registers [code]add_notify_data_received[/code] for the room and gets the bytes, with the sender's id, in [code]rtc_data_interface_data_received[/code]. It suits small, frequent, loss-tolerant messages such as chat or pings; game state belongs on P2P."


func docs() -> Array:
	return [
		["Voice and RTC data", "https://dev.epicgames.com/docs/game-services/voice"],
		["RTCData API reference", "https://dev.epicgames.com/docs/api-ref/interfaces/rtc-data"],
	]


func build() -> void:
	var create := add_step("create", "Open a room with a data channel", "Create a lobby whose room accepts data.")
	create.add_action("Create lobby", _create, true)
	var invite := add_step("invite", "Bring %s in" % partner_name(), "Invite them; this completes when they join.")
	invite.add_action("Send invite", _invite, true)
	_add_listen_step()
	_add_send_step("Send a message", "Hello from Player 1")
	add_step("reply", "Get a reply", "This completes when %s's packet arrives in rtc_data_interface_data_received." % partner_name(), "listen")
	_add_log()
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	_connect_data_signal()


func build_guest() -> void:
	var join := add_step("join", "Join the room", "Wait for Player 1's invite, then join with the data channel on.")
	join.add_action("Join", _join, true)
	_add_listen_step()
	add_step("receive", "Receive Player 1's message", "This completes when the packet arrives in rtc_data_interface_data_received.", "listen")
	_add_send_step("Reply", "Hi back from Player 2")
	_add_log()
	IEOS.lobby_interface_lobby_invite_received.connect(_on_invite_received)
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	_connect_data_signal()


func _connect_data_signal() -> void:
	#region listen
	IEOS.rtc_data_interface_data_received.connect(_on_data)
	#endregion


func on_start() -> void:
	if guest:
		waiting("join", "Waiting for Player 1's invite")
		var ret: Dictionary = await EOS.Lobby.LobbyInterface.query_invites(EOS.Lobby.QueryInvitesOptions.new()).completed
		if ok(ret):
			for invite_id in EOS.Lobby.LobbyInterface.get_all_invite_ids(EOS.Lobby.GetAllInviteIdsOptions.new()):
				_on_invite_received({invite_id = invite_id})


func _add_listen_step() -> void:
	var listen := add_step("listen", "Listen to the room", "Register for data packets in this lobby's room.")
	listen.add_action("Listen", _listen, true)


func _add_send_step(title: String, text: String) -> void:
	var send := add_step("send", title, "Send a short text as bytes to everyone in the room.")
	_message = text_input("Message", text)
	send.add_body(field("Message", _message))
	send.add_action("Send", _send, true)
	send.repeatable = true


func _add_log() -> void:
	_log = table(["From", "Message"], "No packets yet.")
	page.add_extra(_log)


func _create() -> void:
	waiting("create", "Creating the lobby")
	#region create
	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.bucket_id = BUCKET
	opts.max_lobby_members = 4
	opts.permission_level = EOS.Lobby.LobbyPermissionLevel.InviteOnly
	opts.allow_invites = true
	opts.presence_enabled = false
	opts.enable_rtc_room = true
	opts.local_rtc_options = {flags = EOS.RTC.JoinRoomFlags.EnableDataChannel}
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.create_lobby(opts), "create_lobby").completed
	#endregion
	if not ok(ret):
		failed("create", ret)
		return
	_lobby_id = ret.lobby_id
	done("create", "Lobby %s with a data channel." % short_id(_lobby_id))


func _invite() -> void:
	if partner_user_id() == "":
		failed("invite", "Add Player 2 from the top bar and wait until it is signed in.")
		return
	waiting("invite", "Sending the invite")
	#region invite
	var opts := EOS.Lobby.SendInviteOptions.new()
	opts.lobby_id = _lobby_id
	opts.target_user_id = partner_user_id()
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.send_invite(opts), "send_invite").completed
	#endregion
	if not ok(ret):
		failed("invite", ret)
		return
	waiting("invite", "Invite sent. Waiting for %s to join." % partner_name())


func _on_member_status(data: Dictionary) -> void:
	if data.lobby_id != _lobby_id or _lobby_id == "":
		return
	var status: int = data.current_status
	var target: String = data.target_user_id
	if guest:
		if status == EOS.Lobby.LobbyMemberStatus.Closed or (target == local_user_id() and status == EOS.Lobby.LobbyMemberStatus.Kicked):
			_lose_lobby("Player 1 closed the lobby, so its room and data channel closed too.")
		elif target == PlayerLink.host().get("product_user_id", "") and status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected]:
			var leave_opts := EOS.Lobby.LeaveLobbyOptions.new()
			leave_opts.lobby_id = _lobby_id
			Activity.track(EOS.Lobby.LobbyInterface.leave_lobby(leave_opts), "leave_lobby")
			_lose_lobby("Player 1 left the lobby, so you left it and its room too.")
		return
	if target != partner_user_id():
		return
	if status == EOS.Lobby.LobbyMemberStatus.Joined:
		done("invite", "%s joined the lobby and its room." % who(target))
	elif status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected, EOS.Lobby.LobbyMemberStatus.Kicked] and not is_step_done("reply"):
		step("invite").set_state(StepRow.State.TODO)
		page.update_flow()
		toast("%s left the lobby and its room. Send the invite again to bring them back." % partner_name())


func _lose_lobby(reason: String) -> void:
	_lobby_id = ""
	_invite_id = ""
	_room_name = ""
	if _notify_id != 0:
		EOS.RTCData.RTCDataInterface.remove_notify_data_received(_notify_id)
		_notify_id = 0
	for id in ["listen", "receive", "send"]:
		step(id).set_state(StepRow.State.TODO)
	step("join").set_state(StepRow.State.TODO)
	waiting("join", "%s Waiting for a new invite from Player 1." % reason)
	toast(reason)


func _on_invite_received(data: Dictionary) -> void:
	if _lobby_id != "":
		return
	var copy_opts := EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions.new()
	copy_opts.invite_id = data.invite_id
	var copy_ret := EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(copy_opts)
	if not ok(copy_ret) or copy_ret.lobby_details.copy_info().lobby_details_info.bucket_id != BUCKET:
		return
	_invite_id = data.invite_id
	step("join").set_state(StepRow.State.ACTIVE)
	page.update_flow()
	toast("Player 1 invited you to a lobby with a data channel.")


func _join() -> void:
	if _invite_id == "":
		waiting("join", "No invite yet. Waiting for Player 1 to send one.")
		return
	waiting("join", "Joining")
	#region join
	var copy_opts := EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions.new()
	copy_opts.invite_id = _invite_id
	var opts := EOS.Lobby.JoinLobbyOptions.new()
	opts.lobby_details = EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(copy_opts).lobby_details
	opts.presence_enabled = false
	opts.local_rtc_options = {flags = EOS.RTC.JoinRoomFlags.EnableDataChannel}
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.join_lobby(opts), "join_lobby").completed
	#endregion
	if ret.get("result_code") == EOS.Result.NotFound:
		_invite_id = ""
		failed("join", "Failed: NotFound. The lobby is gone because Player 1 closed it. Ask Player 1 to create a lobby and send a new invite.")
		return
	if not ok(ret):
		failed("join", ret)
		return
	_lobby_id = ret.lobby_id
	done("join", "In the lobby. Its room opens the data channel for you.")


func _listen() -> void:
	#region listen
	var room_opts := EOS.Lobby.GetRTCRoomNameOptions.new()
	room_opts.lobby_id = _lobby_id
	var room_ret := EOS.Lobby.LobbyInterface.get_rtc_room_name(room_opts)
	var notify_opts := EOS.RTCData.AddNotifyDataReceivedOptions.new()
	notify_opts.room_name = room_ret.get("rtc_room_name", "")
	var notify_id := EOS.RTCData.RTCDataInterface.add_notify_data_received(notify_opts)
	#endregion
	if not ok(room_ret) or notify_id == 0:
		failed("listen", "The room is not connected yet. Wait a moment and try again.")
		return
	if _notify_id != 0:
		EOS.RTCData.RTCDataInterface.remove_notify_data_received(_notify_id)
	_notify_id = notify_id
	_room_name = room_ret.rtc_room_name
	Activity.record_result("add_notify_data_received", EOS.Result.Success)
	done("listen", "Listening to the room.")
	if guest and not is_step_done("receive"):
		waiting("receive", "Waiting for Player 1's message")


func _send() -> void:
	var text := _message.text.strip_edges()
	if text == "":
		return
	if _room_name == "":
		failed("send", "Not in a room. Join Player 1's lobby and listen to its room first.")
		return
	#region send
	var opts := EOS.RTCData.SendDataOptions.new()
	opts.room_name = _room_name
	opts.data = text.to_utf8_buffer()
	var result := EOS.RTCData.RTCDataInterface.send_data(opts)
	#endregion
	record("send_data", result, "%d bytes" % opts.data.size())
	if not ok(result) and opts.data.size() > EOS.RTCData.MAX_PACKET_SIZE_BYTES:
		failed("send", "Failed: %s. A message can be at most %d bytes and this one is %d. Send a shorter one." % [result_text(result), EOS.RTCData.MAX_PACKET_SIZE_BYTES, opts.data.size()])
		return
	if result == EOS.Result.NotFound:
		failed("send", "Failed: NotFound. The room is gone, so the lobby probably closed. %s" % ("Wait for a new invite from Player 1." if guest else "Use Start over to open a new one."))
		return
	if not ok(result):
		failed("send", result)
		return
	_log.add_row(["You", text])
	done("send", "Sent %d bytes." % opts.data.size())
	if not guest and not is_step_done("reply"):
		waiting("reply", "Waiting for %s's reply" % partner_name())


func _on_data(data: Dictionary) -> void:
	if _room_name == "" or data.room_name != _room_name:
		return
	#region listen
	var text: String = data.data.get_string_from_utf8()
	#endregion
	_log.add_row([who(data.participant_id), text])
	if guest and not is_step_done("receive"):
		done("receive", "rtc_data_interface_data_received: \"%s\"" % text)
	elif not guest and not is_step_done("reply"):
		done("reply", "rtc_data_interface_data_received: \"%s\"" % text)


func cleanup() -> void:
	if _notify_id != 0:
		EOS.RTCData.RTCDataInterface.remove_notify_data_received(_notify_id)
	if _lobby_id == "":
		return
	if guest:
		var leave_opts := EOS.Lobby.LeaveLobbyOptions.new()
		leave_opts.lobby_id = _lobby_id
		Activity.track(EOS.Lobby.LobbyInterface.leave_lobby(leave_opts), "leave_lobby")
	else:
		var destroy_opts := EOS.Lobby.DestroyLobbyOptions.new()
		destroy_opts.lobby_id = _lobby_id
		Activity.track(EOS.Lobby.LobbyInterface.destroy_lobby(destroy_opts), "destroy_lobby")
