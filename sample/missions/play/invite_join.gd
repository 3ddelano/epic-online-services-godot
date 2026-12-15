extends Mission

const BUCKET := "eosg-sample:invite"
const MAPS := ["Margao", "Bellandur", "NewYork"]
const MAP_KEY := "LEVEL"

var _lobby_id := ""
var _invite_id := ""
var _host_left := false
var _guest_id := ""
var _map: OptionButton
var _members: DataTable


func lead() -> String:
	return "You host, %s joins. The invite travels through EOS to the other window, and every change to the lobby reaches both of you as a notification." % partner_name()


func guest_lead() -> String:
	return "Player 1 hosts a lobby and invites you. Accept the invite here, then watch the lobby change as Player 1 edits it."


func how_it_works() -> String:
	return "[b]send_invite[/b] asks EOS to deliver an invite to another product user. Their game hears about it through [code]lobby_invite_received[/code], copies the lobby with [code]copy_lobby_details_handle_by_invite_id[/code] and joins with [code]join_lobby[/code]. Invites that arrived while the game was not listening, or within a moment of sign-in, can be fetched with [code]query_invites[/code]. The high-level API wraps these as [code]HLobby.invite_async()[/code] for sending, and [code]HLobbies[/code]' [code]lobby_invite_received[/code] signal, [code]query_invites_async()[/code] and [code]join_by_invite_async()[/code] for receiving.\n\nOnce both players are members, EOS pushes changes to everyone: [code]lobby_member_status_received[/code] when someone joins, leaves or is promoted, and [code]lobby_update_received[/code] when the owner changes the lobby. Each window re-reads what it needs with [code]copy_lobby_details_handle[/code]."


func docs() -> Array:
	return [
		["Lobby interface", "https://dev.epicgames.com/docs/game-services/lobbies-and-sessions/lobbies"],
		["Lobby API reference", "https://dev.epicgames.com/docs/api-ref/interfaces/lobby"],
	]


func build() -> void:
	var create := add_step("create", "Create a lobby", "An invite-only lobby with room for four.")
	create.add_action("Create lobby", _create, true)
	var invite := add_step("invite", "Invite %s" % partner_name(), "EOS delivers the invite to the other window.")
	invite.add_action("Send invite", _invite, true)
	add_step("joined", "%s joins" % partner_name(), "Click Join in the other window. This completes when the member update arrives here.")
	var map := add_step("map", "Change the map for everyone", "Update a lobby attribute and watch it arrive in both windows.")
	_map = option_input(MAPS, 1)
	map.add_body(field("Map", _map))
	map.add_action("Update lobby", _set_map, true)
	var promote := add_step("promote", "Promote %s to owner" % partner_name(), "Hand the lobby over. Only the owner can change it.")
	promote.add_action("Promote", _promote, true)
	_members = table(["Member", "Role"], "Nobody in the lobby yet.")
	page.add_extra(_members)
	#region joined
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	#endregion


func build_guest() -> void:
	var receive := add_step("receive", "Receive the invite", "Wait for Player 1 to send it, or check for invites that already arrived.")
	receive.add_action("Check invites", _query_invites)
	receive.actions_while_waiting = true
	var join := add_step("join", "Join the lobby", "Copy the lobby from the invite and join it.")
	join.add_action("Join", _join, true)
	add_step("see_map", "See the map change", "Player 1 changes the map. This completes when lobby_update_received arrives here.")
	add_step("owner", "Become the owner", "Player 1 promotes you. This completes when the member update says so.")
	var leave := add_step("leave", "Leave the lobby", "Leaving tells everyone else through the same notifications.")
	leave.add_action("Leave", _leave, true)
	_members = table(["Member", "Role"], "Not in a lobby yet.")
	page.add_extra(_members)
	#region receive
	IEOS.lobby_interface_lobby_invite_received.connect(_on_invite_received)
	#endregion
	#region see_map
	IEOS.lobby_interface_lobby_update_received.connect(_on_lobby_update)
	#endregion
	#region owner
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	#endregion


func on_start() -> void:
	if guest:
		_query_invites()


func _create() -> void:
	waiting("create", "Creating the lobby")
	#region create
	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.bucket_id = BUCKET
	opts.max_lobby_members = 4
	opts.permission_level = EOS.Lobby.LobbyPermissionLevel.InviteOnly
	opts.allow_invites = true
	opts.presence_enabled = false
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.create_lobby(opts), "create_lobby").completed
	#endregion
	if not ok(ret):
		failed("create", ret)
		return
	_lobby_id = ret.lobby_id
	_refresh_members()
	done("create", "Lobby %s created." % short_id(_lobby_id))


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
	done("invite", "Sent. %s gets lobby_invite_received." % partner_name())
	if not is_step_done("joined"):
		waiting("joined", "Waiting for %s to join" % partner_name())


func _set_map() -> void:
	var map_name: String = MAPS[_map.selected]
	waiting("map", "Updating the lobby")
	#region map
	var mod_opts := EOS.Lobby.UpdateLobbyModificationOptions.new()
	mod_opts.lobby_id = _lobby_id
	var modification: EOSGLobbyModification = EOS.Lobby.LobbyInterface.update_lobby_modification(mod_opts).lobby_modification
	var attr_opts := EOS.Lobby.LobbyModificationAddAttributeOptions.new()
	attr_opts.key = MAP_KEY
	attr_opts.value = map_name
	attr_opts.value_type = EOS.AttributeType.String
	attr_opts.visibility = EOS.Lobby.LobbyAttributeVisibility.Public
	modification.add_attribute(attr_opts)
	var update_opts := EOS.Lobby.UpdateLobbyOptions.new()
	update_opts.lobby_modification = modification
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.update_lobby(update_opts), "update_lobby").completed
	#endregion
	if not ok(ret):
		failed("map", ret)
		return
	done("map", "Map is now %s. %s gets lobby_update_received." % [map_name, partner_name()])


func _promote() -> void:
	waiting("promote", "Promoting")
	#region promote
	var opts := EOS.Lobby.PromoteMemberOptions.new()
	opts.lobby_id = _lobby_id
	opts.target_user_id = partner_user_id()
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.promote_member(opts), "promote_member").completed
	#endregion
	if ret.get("result_code") == EOS.Result.NotFound:
		failed("promote", "Failed: NotFound. %s is not in the lobby. Send the invite again and wait for them to join." % partner_name())
	elif not ok(ret):
		failed("promote", ret)


func _query_invites() -> void:
	#region receive
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.query_invites(EOS.Lobby.QueryInvitesOptions.new()), "query_invites").completed
	for invite_id in EOS.Lobby.LobbyInterface.get_all_invite_ids(EOS.Lobby.GetAllInviteIdsOptions.new()):
		_accept_if_ours(invite_id)
	#endregion
	if not ok(ret):
		failed("receive", ret)
	elif _invite_id == "":
		waiting("receive", "No invite yet. Waiting for Player 1 to send one.")


func _on_invite_received(data: Dictionary) -> void:
	_accept_if_ours(data.invite_id)


func _accept_if_ours(invite_id: String) -> void:
	if _invite_id != "" or _lobby_id != "":
		return
	var copy_opts := EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions.new()
	copy_opts.invite_id = invite_id
	var copy_ret := EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(copy_opts)
	if not ok(copy_ret):
		return
	var info: Dictionary = copy_ret.lobby_details.copy_info().lobby_details_info
	if info.bucket_id != BUCKET:
		return
	_invite_id = invite_id
	done("receive", "Invite from %s to lobby %s." % [who(info.lobby_owner_user_id), short_id(info.lobby_id)])


func _join() -> void:
	waiting("join", "Joining")
	#region join
	var copy_opts := EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions.new()
	copy_opts.invite_id = _invite_id
	var details: EOSGLobbyDetails = EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(copy_opts).lobby_details
	var opts := EOS.Lobby.JoinLobbyOptions.new()
	opts.lobby_details = details
	opts.presence_enabled = false
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.join_lobby(opts), "join_lobby").completed
	#endregion
	if ret.get("result_code") == EOS.Result.NotFound:
		_invite_id = ""
		failed("join", "Failed: NotFound. The lobby is gone because Player 1 left or closed it. Ask Player 1 to create a lobby and send a new invite.")
		step("receive").set_state(StepRow.State.TODO)
		waiting("receive", "Waiting for a new invite from Player 1.")
		return
	if not ok(ret):
		failed("join", ret)
		return
	_lobby_id = ret.lobby_id
	_refresh_members()
	done("join", "You are in lobby %s." % short_id(_lobby_id))
	if not is_step_done("see_map"):
		waiting("see_map", "Waiting for Player 1 to change the map")


func _on_lobby_update(data: Dictionary) -> void:
	if data.lobby_id != _lobby_id:
		return
	#region see_map
	var opts := EOS.Lobby.CopyLobbyDetailsHandleOptions.new()
	opts.lobby_id = data.lobby_id
	var details: EOSGLobbyDetails = EOS.Lobby.LobbyInterface.copy_lobby_details_handle(opts).lobby_details
	var map_opts := EOS.Lobby.LobbyDetailsCopyAttributeByKeyOptions.new()
	map_opts.attr_key = MAP_KEY
	var map_attr := details.copy_attribute_by_key(map_opts)
	#endregion
	_refresh_members()
	if ok(map_attr) and not is_step_done("see_map"):
		done("see_map", "lobby_update_received: map is now %s." % map_attr.attribute.data.value)


func _on_member_status(data: Dictionary) -> void:
	if data.lobby_id != _lobby_id:
		return
	_refresh_members()
	var status: int = data.current_status
	var target: String = data.target_user_id
	if not guest:
		if target == partner_user_id() and status == EOS.Lobby.LobbyMemberStatus.Joined:
			_guest_id = target
			done("joined", "lobby_member_status_received: %s joined." % who(target))
		elif target == partner_user_id() and status == EOS.Lobby.LobbyMemberStatus.Promoted:
			done("promote", "%s is the owner now." % who(target))
		elif target == _guest_id and status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected, EOS.Lobby.LobbyMemberStatus.Kicked]:
			_guest_id = ""
			if not is_step_done("promote"):
				step("invite").set_state(StepRow.State.TODO)
				failed("joined", "lobby_member_status_received: %s left the lobby. Send the invite again to bring them back." % partner_name())
	elif target != local_user_id() and status in [EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected, EOS.Lobby.LobbyMemberStatus.Kicked]:
		_host_left = true
		if not is_step_done("see_map"):
			skip("see_map", "Player 1 left before changing the map, so no lobby update is coming.")
	elif target == local_user_id() and status == EOS.Lobby.LobbyMemberStatus.Promoted:
		done("owner", "lobby_member_status_received: Player 1 left, so EOS made you the owner." if _host_left else "lobby_member_status_received: you were promoted.")
	elif target == local_user_id() and status in [EOS.Lobby.LobbyMemberStatus.Kicked, EOS.Lobby.LobbyMemberStatus.Closed]:
		_lobby_id = ""
		_refresh_members()


func _leave() -> void:
	waiting("leave", "Leaving")
	#region leave
	var opts := EOS.Lobby.LeaveLobbyOptions.new()
	opts.lobby_id = _lobby_id
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.leave_lobby(opts), "leave_lobby").completed
	#endregion
	if not ok(ret):
		failed("leave", ret)
		return
	_lobby_id = ""
	_refresh_members()
	done("leave", "You left. You were the last member, so EOS closed the lobby." if _host_left else "You left. Player 1 gets lobby_member_status_received with Left.")


func _refresh_members() -> void:
	_members.clear()
	if _lobby_id == "":
		return
	var opts := EOS.Lobby.CopyLobbyDetailsHandleOptions.new()
	opts.lobby_id = _lobby_id
	var copy_ret := EOS.Lobby.LobbyInterface.copy_lobby_details_handle(opts)
	if not ok(copy_ret):
		return
	var details: EOSGLobbyDetails = copy_ret.lobby_details
	var owner_id := details.get_lobby_owner()
	for member in details.get_all_members():
		_members.add_row([who(member), "Owner" if member == owner_id else "Member"])


func cleanup() -> void:
	if _lobby_id == "":
		return
	var opts := EOS.Lobby.LeaveLobbyOptions.new()
	opts.lobby_id = _lobby_id
	Activity.track(EOS.Lobby.LobbyInterface.leave_lobby(opts), "leave_lobby")
