extends Mission

const BUCKET := "eosg-sample:voice"

var _lobby_id := ""
var _room_name := ""
var _invite_id := ""
var _notify_id := 0
var _devices: DataTable
var _voices: DataTable
var _states := {}


func lead() -> String:
	return "Every lobby can carry a voice room. You open one, %s joins it, you hear each other, then you mute them: first just for you, then for everyone as the owner." % partner_name()


func guest_lead() -> String:
	return "Player 1 opens a lobby with a voice room and invites you. Join it, pick a microphone and talk. Player 1 will mute you for everyone at the end."


func how_it_works() -> String:
	return "A lobby created with [code]enable_rtc_room[/code] gets its own voice room, and members join it automatically. [code]get_rtc_room_name[/code] tells you the room's name, which every RTC call needs.\n\nRTCAudio covers the audio side: [code]query_input_devices_information[/code] lists microphones, [code]add_notify_participant_updated[/code] reports who is speaking and whether their audio is enabled, [code]update_receiving[/code] mutes someone for you only and [code]update_sending[/code] mutes yourself. The lobby owner can call the Lobby interface's [code]hard_mute_member[/code] to silence someone for the whole room."


func docs() -> Array:
	return [
		["Voice", "https://dev.epicgames.com/docs/game-services/voice"],
		["RTCAudio API reference", "https://dev.epicgames.com/docs/api-ref/interfaces/rtc-audio"],
	]


func build() -> void:
	var create := add_step("create", "Open a voice lobby", "A lobby with a voice room that members join automatically.")
	create.add_action("Create lobby", _create, true)
	_add_mic_step()
	var invite := add_step("invite", "Bring %s in" % partner_name(), "Invite them; this completes when they join the lobby.")
	invite.add_action("Send invite", _invite, true)
	add_step("hear", "Hear %s" % partner_name(), "Talk in the other window. This completes when their voice state arrives through RTCAudio.")
	var mute := add_step("mute", "Mute %s" % partner_name(), "Mute them for yourself, then for the whole room.")
	mute.add_action("Mute for me", _mute_locally)
	mute.add_action("Mute for everyone", _hard_mute, true)
	_add_voices_panel()
	#region invite
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	#endregion
	IEOS.lobby_interface_rtc_room_connection_changed.connect(_on_room_connection)
	_connect_voice_signal()


func build_guest() -> void:
	var join := add_step("join", "Join the voice lobby", "Wait for Player 1's invite, then join. You enter the voice room with the lobby.")
	join.add_action("Join", _join, true)
	_add_mic_step()
	add_step("hear", "Hear Player 1", "This completes when Player 1's voice state arrives through RTCAudio.")
	add_step("muted", "Get muted for everyone", "Player 1 hard-mutes you. Your own participant update says so.")
	_add_voices_panel()
	IEOS.lobby_interface_lobby_invite_received.connect(_on_invite_received)
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	IEOS.lobby_interface_rtc_room_connection_changed.connect(_on_room_connection)
	_connect_voice_signal()


func _connect_voice_signal() -> void:
	#region hear
	IEOS.rtc_audio_interface_participant_updated.connect(_on_participant_updated)
	#endregion


func on_start() -> void:
	if guest:
		waiting("join", "Waiting for Player 1's invite")
		var ret: Dictionary = await EOS.Lobby.LobbyInterface.query_invites(EOS.Lobby.QueryInvitesOptions.new()).completed
		if ok(ret):
			for i in EOS.Lobby.LobbyInterface.get_invite_count(EOS.Lobby.GetInviteCountOptions.new()):
				var opts := EOS.Lobby.GetInviteIdByIndexOptions.new()
				opts.index = i
				_on_invite_received({invite_id = EOS.Lobby.LobbyInterface.get_invite_id_by_index(opts).invite_id})


func _add_mic_step() -> void:
	var mic := add_step("mic", "Pick your microphone", "List the input devices the SDK can see and choose one.")
	_devices = table(["Device", "Default", ""], "Query to list the microphones.")
	mic.add_body(_devices)
	mic.add_action("List devices", _list_devices, true)
	mic.repeatable = true


func _add_voices_panel() -> void:
	_voices = table(["Player", "Audio", "Speaking"], "Nobody in the voice room yet.")
	page.add_extra(_voices)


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
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.create_lobby(opts), "create_lobby").completed
	var room_opts := EOS.Lobby.GetRTCRoomNameOptions.new()
	room_opts.lobby_id = ret.get("lobby_id", "")
	var room_ret := EOS.Lobby.LobbyInterface.get_rtc_room_name(room_opts)
	#endregion
	if not ok(ret):
		failed("create", ret)
		return
	_lobby_id = ret.lobby_id
	_use_room(room_ret)
	done("create", "Lobby %s with a voice room." % short_id(_lobby_id))


func _use_room(room_ret: Dictionary) -> void:
	if not ok(room_ret) or room_ret.rtc_room_name == "":
		return
	_room_name = room_ret.rtc_room_name
	if _notify_id != 0:
		return
	var notify_opts := EOS.RTCAudio.AddNotifyParticipantUpdatedOptions.new()
	notify_opts.room_name = _room_name
	_notify_id = EOS.RTCAudio.RTCAudioInterface.add_notify_participant_updated(notify_opts)


func _on_room_connection(data: Dictionary) -> void:
	if data.lobby_id != _lobby_id or not data.is_connected:
		return
	var room_opts := EOS.Lobby.GetRTCRoomNameOptions.new()
	room_opts.lobby_id = _lobby_id
	_use_room(EOS.Lobby.LobbyInterface.get_rtc_room_name(room_opts))


func _list_devices() -> void:
	waiting("mic", "Asking the SDK for input devices")
	_devices.clear()
	#region mic
	var ret: Dictionary = await track(EOS.RTCAudio.RTCAudioInterface.query_input_devices_information(), "query_input_devices_information").completed
	for device: Dictionary in ret.get("input_devices", []):
		_devices.add_row([device.device_name, "Yes" if device.default_device else "", small_button("Use", _use_device.bind(device))])
	#endregion
	if not ok(ret):
		failed("mic", ret)
		return
	var count: int = ret.input_devices.size()
	_devices.set_empty_text("No microphones found.")
	done("mic", "%d input device%s found." % [count, "" if count == 1 else "s"] if count > 0 else "No microphones found. Voice still works for listening.")


func _use_device(device: Dictionary) -> void:
	#region mic
	var opts := EOS.RTCAudio.SetInputDeviceSettingsOptions.new()
	opts.real_device_id = device.device_id
	var ret: Dictionary = await track(EOS.RTCAudio.RTCAudioInterface.set_input_device_settings(opts), "set_input_device_settings").completed
	#endregion
	if ok(ret):
		done("mic", "Using %s." % device.device_name)
	else:
		failed("mic", ret)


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
	if guest:
		_on_guest_member_status(data)
		return
	if data.target_user_id != partner_user_id():
		return
	if data.current_status == EOS.Lobby.LobbyMemberStatus.Joined:
		done("invite", "%s joined the lobby and its voice room." % who(data.target_user_id))
		if not is_step_done("hear"):
			waiting("hear", "Waiting for %s's voice" % partner_name())
	elif data.current_status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected, EOS.Lobby.LobbyMemberStatus.Kicked]:
		_states.erase(data.target_user_id)
		_refresh_voices()
		if not is_step_done("mute"):
			step("invite").set_state(StepRow.State.TODO)
			step("mute").set_state(StepRow.State.TODO)
			page.update_flow()
			toast("%s left the lobby and its voice room. Send the invite again to bring them back." % partner_name())


func _on_guest_member_status(data: Dictionary) -> void:
	var status: int = data.current_status
	var target: String = data.target_user_id
	if status == EOS.Lobby.LobbyMemberStatus.Closed or (target == local_user_id() and status == EOS.Lobby.LobbyMemberStatus.Kicked):
		_lose_lobby("Player 1 closed the lobby, so its voice room closed too.")
	elif target == PlayerLink.host().get("product_user_id", "") and status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected]:
		var leave_opts := EOS.Lobby.LeaveLobbyOptions.new()
		leave_opts.lobby_id = _lobby_id
		Activity.track(EOS.Lobby.LobbyInterface.leave_lobby(leave_opts), "leave_lobby")
		_lose_lobby("Player 1 left the lobby, so you left it and its voice room too.")


func _lose_lobby(reason: String) -> void:
	_lobby_id = ""
	_invite_id = ""
	_room_name = ""
	if _notify_id != 0:
		EOS.RTCAudio.RTCAudioInterface.remove_notify_participant_updated(_notify_id)
		_notify_id = 0
	_states.clear()
	_refresh_voices()
	for id in ["hear", "muted"]:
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
	toast("Player 1 invited you to a voice lobby.")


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
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.join_lobby(opts), "join_lobby").completed
	var room_opts := EOS.Lobby.GetRTCRoomNameOptions.new()
	room_opts.lobby_id = ret.get("lobby_id", "")
	var room_ret := EOS.Lobby.LobbyInterface.get_rtc_room_name(room_opts)
	#endregion
	if ret.get("result_code") == EOS.Result.NotFound:
		_invite_id = ""
		failed("join", "Failed: NotFound. The lobby is gone because Player 1 closed it. Ask Player 1 to create a lobby and send a new invite.")
		return
	if not ok(ret):
		failed("join", ret)
		return
	_lobby_id = ret.lobby_id
	_use_room(room_ret)
	done("join", "In the lobby and its voice room.")
	if not is_step_done("hear"):
		waiting("hear", "Waiting for Player 1's voice")


func _on_participant_updated(data: Dictionary) -> void:
	if _room_name == "" or data.room_name != _room_name:
		return
	var participant: String = data.participant_id
	var status: int = data.audio_status
	_states[participant] = data
	_refresh_voices()
	var other: String = PlayerLink.host().get("product_user_id", "") if guest else partner_user_id()
	if participant == other and not is_step_done("hear"):
		var detail := "%s is speaking." % who(participant) if data.speaking else "%s is in the room, audio %s." % [who(participant), EOS.RTCAudio.RTCAudioStatus.find_key(status)]
		done("hear", detail)
	if guest and participant == local_user_id() and status == EOS.RTCAudio.RTCAudioStatus.AdminDisabled:
		done("muted", "rtc_audio_interface_participant_updated: your audio is AdminDisabled.")
	if not guest and participant == partner_user_id() and status == EOS.RTCAudio.RTCAudioStatus.AdminDisabled:
		done("mute", "%s is muted for everyone." % who(participant))


func _mute_locally() -> void:
	#region mute
	var opts := EOS.RTCAudio.UpdateReceivingOptions.new()
	opts.room_name = _room_name
	opts.participant_id = partner_user_id()
	opts.audio_enabled = false
	var ret: Dictionary = await track(EOS.RTCAudio.RTCAudioInterface.update_receiving(opts), "update_receiving").completed
	#endregion
	if ok(ret):
		toast("You no longer hear %s. They can still hear you." % partner_name())
	elif ret.get("result_code") == EOS.Result.NotFound:
		failed("mute", "Failed: NotFound. %s is not in the voice room anymore. Invite them again, then mute them." % partner_name())
	else:
		failed("mute", ret)


func _hard_mute() -> void:
	waiting("mute", "Muting for everyone")
	#region mute
	var opts := EOS.Lobby.HardMuteMemberOptions.new()
	opts.lobby_id = _lobby_id
	opts.target_user_id = partner_user_id()
	opts.hard_mute = true
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.hard_mute_member(opts), "hard_mute_member").completed
	#endregion
	if not ok(ret):
		failed("mute", ret)
		return
	done("mute", "%s is muted for everyone in the room." % partner_name())


func _refresh_voices() -> void:
	_voices.clear()
	for participant in _states:
		var data: Dictionary = _states[participant]
		_voices.add_row([who(participant), EOS.RTCAudio.RTCAudioStatus.find_key(data.audio_status), "Yes" if data.speaking else ""])


func cleanup() -> void:
	if _notify_id != 0:
		EOS.RTCAudio.RTCAudioInterface.remove_notify_participant_updated(_notify_id)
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
