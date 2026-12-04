extends Mission

const BUCKET := "eosg-sample:p2p"
const JOIN_GAME := 2

var _lobby: HLobby
var _host_id := ""
var _map: OptionButton
var _results: DataTable
var _overlay: CanvasLayer
var _in_match := false


func lead() -> String:
	return "Play the sample's little shooter with %s. The lobby gathers you, then Godot's high-level multiplayer runs over EOS P2P through EOSGMultiplayerPeer, so RPCs and MultiplayerSpawner work without any server or port forwarding." % partner_name()


func guest_lead() -> String:
	return "Find Player 1's match lobby and join it. When Player 1 starts the match, this window connects to theirs over EOS P2P."


func how_it_works() -> String:
	return "[b]EOSGMultiplayerPeer[/b] is a Godot [code]MultiplayerPeer[/code] built on the P2P interface. The host calls [code]create_server(socket_name)[/code]; clients call [code]create_client(socket_name, host_product_user_id)[/code]. EOS finds a route between the two players (directly through NAT, or relayed), and everything above that is plain Godot: [code]multiplayer.peer_connected[/code], [code]@rpc[/code] and [code]MultiplayerSpawner[/code].\n\nThe lobby only coordinates: it stores the map, tells players who the host is, and its RTC data channel carries the \"start\" message. This mission uses the plugin's high-level [code]HLobbies[/code] and [code]HLobby[/code] helpers, which wrap the Lobby calls you saw in the earlier missions."


func docs() -> Array:
	return [
		["P2P interface", "https://dev.epicgames.com/docs/game-services/p-2-p"],
		["Godot high-level multiplayer", "https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html"],
	]


func build() -> void:
	var open := add_step("open", "Open a match lobby", "A public lobby with a data channel. Your window starts listening for P2P connections.")
	_map = option_input(MyNetwork.Maps.keys())
	open.add_body(field("Map", _map))
	open.add_action("Open lobby", _open, true)
	add_step("partner", "Wait for %s" % partner_name(), "They find your lobby in the other window and join it.", "open")
	var start := add_step("start", "Start the match", "Load the map and tell the lobby to come along.")
	start.add_action("Start match", _start, true)
	add_step("connected", "%s connects over P2P" % partner_name(), "This completes when multiplayer.peer_connected fires for them.")
	var back := add_step("back", "Back to the playground", "Close the match and the lobby. Esc in the match does the same.")
	back.add_action("End match", _end, true)
	multiplayer.peer_connected.connect(_on_peer_connected)
	_build_overlay()


func build_guest() -> void:
	var find := add_step("find", "Find Player 1's lobby", "Search for lobbies Player 1 is in, then join.")
	_results = table(["Lobby", "Map", "Players", ""], "Search to list Player 1's lobbies.")
	find.add_body(_results)
	find.add_action("Search", _find, true)
	find.repeatable = true
	add_step("wait", "Wait for the match to start", "Player 1's start message arrives over the lobby's data channel.", "start")
	var connected := add_step("connected", "Connect over P2P", "This completes when multiplayer.connected_to_server fires.")
	connected.add_action("Connect again", _connect, true)
	var back := add_step("back", "Back to the playground", "Leave the match and the lobby. Esc in the match does the same.")
	back.add_action("Leave match", _end, true)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	_build_overlay()


func _open() -> void:
	waiting("open", "Opening the lobby")
	var map_name: String = MyNetwork.Maps.keys()[_map.selected]
	#region open
	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.bucket_id = BUCKET
	opts.max_lobby_members = 4
	opts.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised
	opts.presence_enabled = false
	opts.enable_rtc_room = true
	opts.local_rtc_options = {flags = EOS.RTC.JoinRoomFlags.EnableDataChannel}
	var lobby: HLobby = await HLobbies.create_lobby_async(opts)
	#endregion
	if lobby == null:
		failed("open", "Could not create the lobby. The Activity panel has the result.")
		return
	#region open
	lobby.add_attribute(MyNetwork.MAP_ATTRIBUTE_KEY, map_name)
	lobby.add_current_member_attribute(MyNetwork.USERNAME_ATTRIBUTE_KEY, PlayerLink.display_name())
	await lobby.update_async()
	Store.network.create_server()
	#endregion
	_use_lobby(lobby)
	done("open", "Lobby %s on %s. Listening for P2P connections." % [short_id(lobby.lobby_id), map_name])
	_check_partner()


func _use_lobby(lobby: HLobby) -> void:
	_lobby = lobby
	Store.current_lobby = lobby
	lobby.lobby_updated.connect(_check_partner)
	lobby.rtc_data_received.connect(_on_rtc_data)
	lobby.kicked_from_lobby.connect(_on_lobby_closed)


func _check_partner() -> void:
	if guest or _lobby == null or is_step_done("partner"):
		return
	if _lobby.members.size() >= 2:
		done("partner", "%s joined the lobby." % who(partner_user_id()))
	elif step("partner").state != StepRow.State.WAITING:
		waiting("partner", "Waiting for %s to join" % partner_name())


func _start() -> void:
	waiting("start", "Starting")
	#region start
	var map_name: String = _lobby.get_attribute(MyNetwork.MAP_ATTRIBUTE_KEY).value
	Store.network.start_game(MyNetwork.Maps[map_name])
	var sent := _lobby.rtc_send_data({t = JOIN_GAME})
	#endregion
	record("send_data", EOS.Result.Success if sent else EOS.Result.UnexpectedError, "start message")
	if not sent:
		failed("start", "The start message did not go out. Try again once the lobby's room is connected.")
		return
	_in_match = true
	_overlay.show()
	done("start", "Match started on %s." % map_name)
	if not is_step_done("connected"):
		waiting("connected", "Waiting for %s to connect" % partner_name())


func _on_peer_connected(peer_id: int) -> void:
	if guest or not _in_match:
		return
	#region connected
	var peer := multiplayer.multiplayer_peer as EOSGMultiplayerPeer
	var user_id := peer.get_peer_user_id(peer_id)
	#endregion
	done("connected", "Peer %d is %s, connected over EOS P2P." % [peer_id, who(user_id)])


func _find() -> void:
	var host_id: String = PlayerLink.host().get("product_user_id", "")
	if host_id == "":
		failed("find", "Player 1 is not signed in yet.")
		return
	waiting("find", "Searching")
	_results.clear()
	#region find
	var lobbies = await HLobbies.search_by_product_user_id_async(host_id)
	for lobby: HLobby in lobbies if lobbies else []:
		if lobby.bucket_id != BUCKET:
			continue
		var map_attr = lobby.get_attribute(MyNetwork.MAP_ATTRIBUTE_KEY)
		_results.add_row([short_id(lobby.lobby_id), map_attr.value if map_attr else "-", "%d / %d" % [lobby.max_members - lobby.available_slots, lobby.max_members], small_button("Join", _join.bind(lobby))])
	#endregion
	if _results.row_count() == 0:
		failed("find", "No match lobby from Player 1 yet. Open one in Player 1's window, then search again.")
	else:
		done("find", "Found Player 1's lobby. Use Join.")


func _join(found: HLobby) -> void:
	if _lobby != null:
		return
	#region find
	var lobby: HLobby = await HLobbies.join_async(found)
	#endregion
	if lobby == null:
		failed("find", "Could not join. The Activity panel has the result.")
		return
	#region find
	lobby.add_current_member_attribute(MyNetwork.USERNAME_ATTRIBUTE_KEY, PlayerLink.display_name())
	await lobby.update_async()
	#endregion
	_use_lobby(lobby)
	done("find", "Joined lobby %s." % short_id(lobby.lobby_id))
	waiting("wait", "Waiting for Player 1 to start the match")


func _on_rtc_data(raw: PackedByteArray, _participant_id: String) -> void:
	var data = bytes_to_var(raw)
	if not guest or not data is Dictionary or data.get("t") != JOIN_GAME:
		return
	#region start
	_host_id = _lobby.owner_product_user_id
	#endregion
	done("wait", "Start message received over the data channel.")
	_connect()


func _connect() -> void:
	if _lobby == null or _host_id == "":
		toast("Wait for Player 1 to start the match.")
		return
	#region start
	Store.network.join_game.call_deferred(_host_id)
	#endregion
	_in_match = true
	_overlay.show()
	waiting("connected", "Connecting to Player 1 over P2P")


func _on_connected_to_server() -> void:
	if not _in_match:
		return
	#region connected
	var peer := multiplayer.multiplayer_peer as EOSGMultiplayerPeer
	print("Connected to the host as peer ", peer.get_unique_id())
	#endregion
	done("connected", "Connected to Player 1 over EOS P2P as peer %d." % multiplayer.get_unique_id())


func _on_connection_failed() -> void:
	if not _in_match:
		return
	_leave_match()
	failed("connected", "Could not reach Player 1 over P2P. Connect again while their match is running.")


func _on_server_disconnected() -> void:
	if _in_match:
		toast("Player 1 ended the match.")
		_leave_match()


func _end() -> void:
	waiting("back", "Closing")
	#region back
	Store.network.leave_game()
	var closed := true
	if _lobby and _lobby.is_owner():
		closed = await _lobby.destroy_async()
	elif _lobby:
		closed = await _lobby.leave_async()
	#endregion
	_in_match = false
	_overlay.hide()
	_lobby = null
	_host_id = ""
	Store.current_lobby = null
	done("back", "Match closed." if closed else "Match closed. The lobby call failed; see Activity.")


func _leave_match() -> void:
	_in_match = false
	_overlay.hide()
	Store.network.leave_game()


func _on_lobby_closed() -> void:
	_lobby = null
	Store.current_lobby = null
	if _in_match:
		toast("The lobby closed.")
		_leave_match()


func _build_overlay() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 30
	_overlay.visible = false
	var anchor := MarginContainer.new()
	anchor.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	anchor.position = Vector2(16, 16)
	var b := Button.new()
	b.name = "BackToPlayground"
	b.text = "Back to the playground (Esc)"
	b.theme_type_variation = &"SmallButton"
	b.pressed.connect(_end)
	anchor.add_child(b)
	_overlay.add_child(anchor)
	Appearance.follow_theme(anchor)
	add_child(_overlay)


func _unhandled_input(event: InputEvent) -> void:
	if _in_match and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_end()


func cleanup() -> void:
	if _in_match:
		Store.network.leave_game()
	elif Store.network and Store.network.peer:
		Store.network.close_peer()
	if _lobby:
		if _lobby.is_owner():
			_lobby.destroy_async()
		else:
			_lobby.leave_async()
	Store.current_lobby = null
