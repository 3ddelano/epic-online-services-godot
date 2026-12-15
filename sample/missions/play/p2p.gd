extends Mission

const BUCKET := "eosg-sample:p2p"

var _map: OptionButton
var _results: DataTable
var _overlay: CanvasLayer
var _leave_lobby_btn: Button
var _in_match := false
var _map_name := ""


func lead() -> String:
	if _enet():
		return "Play the sample's little shooter with %s. This window runs on ENet, so HMultiplayer hosts with Godot's ENetMultiplayerPeer on port %d, with no lobby, and %s joins it on this machine. RPCs and MultiplayerSpawner work the same as over EOS P2P." % [partner_name(), HMultiplayer.enet_port, partner_name()]
	return "Play the sample's little shooter with %s. HMultiplayer gathers you in a lobby and runs Godot's high-level multiplayer over EOS P2P through EOSGMultiplayerPeer, so RPCs and MultiplayerSpawner work without any server or port forwarding." % partner_name()


func guest_lead() -> String:
	if _enet():
		return "Join Player 1's game on this machine. This window runs on ENet, so there is no lobby to find: it connects to 127.0.0.1 on port %d and follows Player 1 into the match." % HMultiplayer.enet_port
	return "Find Player 1's match lobby and join it. This window connects to theirs over EOS P2P and follows them into the match."


func how_it_works() -> String:
	return "[b]HMultiplayer[/b] hosts and joins games with the same calls on two networks. With the [code]eosg/multiplayer/transport[/code] Project Setting on EOS (as in this sample), [code]host_async[/code] creates a lobby and starts an [b]EOSGMultiplayerPeer[/b] server; [code]join_async[/code] joins the lobby and starts a client that connects to the lobby owner's product user id. EOS finds a route between the two players (directly through NAT, or relayed), and everything above that is plain Godot: [code]@rpc[/code], [code]MultiplayerSpawner[/code] and [code]MultiplayerSynchronizer[/code].\n\nSet the transport to ENet (or start the game with [code]--eosg-transport=enet[/code]) and the same calls use Godot's ENetMultiplayerPeer on a local port, with no EOS login, so two local instances can test the game. The lobby only gathers players and stores the map."


func docs() -> Array:
	return [
		["P2P interface", "https://dev.epicgames.com/docs/game-services/p-2-p"],
		["Godot high-level multiplayer", "https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html"],
	]


func needs_login() -> bool:
	return not _enet() and super()


func banners() -> Array:
	if _enet():
		return [["BannerInfo", "ENet transport (--eosg-transport=enet): both windows must run on this machine. Start the sample without the flag to play over EOS P2P."]]
	return []


func build() -> void:
	var open := add_step("open", "Host a match", "Listen for ENet connections on port %d." % HMultiplayer.enet_port if _enet() else "Create a public lobby and listen for P2P connections.")
	_map = option_input(MyNetwork.Maps.keys())
	open.add_body(field("Map", _map))
	open.add_action("Host", _open, true)
	add_step("partner", "Wait for %s" % partner_name(), "They join your port from the other window. This completes when HMultiplayer.peer_joined fires for them." if _enet() else "They find your lobby in the other window and connect over P2P. This completes when HMultiplayer.peer_joined fires for them.", "partner")
	var start := add_step("start", "Start the match", "Load the map. MultiplayerSpawner sends it and the players to everyone connected.")
	start.add_action("Start match", _start, true)
	var back := add_step("back", "Back to the playground", "Close the match and the lobby. Esc in the match does the same.")
	back.add_action("End match", _end, true)
	_connect_signals()
	_build_overlay()


func build_guest() -> void:
	if _enet():
		var connect := add_step("find", "Join Player 1's game", "ENet has no lobbies to search. Join connects to 127.0.0.1 on port %d, where Player 1 hosts." % HMultiplayer.enet_port)
		connect.add_action("Join", _join.bind(null), true)
		connect.repeatable = true
	else:
		var find := add_step("find", "Find and join Player 1's lobby", "Search for lobbies Player 1 is in, then join. Joining connects to Player 1 over P2P.")
		_results = table(["Lobby", "Map", "Players", ""], "Search to list Player 1's lobbies.")
		find.add_body(_results)
		find.add_action("Search", _find, true)
		find.repeatable = true
	var wait := add_step("wait", "Wait for the match to start", "The map arrives through Player 1's MultiplayerSpawner.")
	_leave_lobby_btn = small_button("Leave the game" if _enet() else "Leave the lobby", _leave_lobby)
	_leave_lobby_btn.set_meta("always_enabled", true)
	_leave_lobby_btn.hide()
	wait.add_body(_leave_lobby_btn)
	var back := add_step("back", "Back to the playground", "Leave the match and the lobby. Esc in the match does the same.")
	back.add_action("Leave match", _end, true)
	_connect_signals()
	_build_overlay()


func _enet() -> bool:
	return HMultiplayer.transport == HMultiplayer.Transport.ENET


func _transport_name() -> String:
	return "ENet" if _enet() else "EOS P2P"


func _connect_signals() -> void:
	HMultiplayer.peer_joined.connect(_on_peer_joined)
	HMultiplayer.peer_left.connect(_on_peer_left)
	HMultiplayer.ended.connect(_on_ended)
	Store.network.game_shown.connect(_on_game_shown)


func _open() -> void:
	waiting("open", "Hosting")
	var map_name: String = MyNetwork.Maps.keys()[_map.selected]
	_map_name = map_name
	#region open
	HMultiplayer.display_name = PlayerLink.display_name()
	var hosted := await HMultiplayer.host_async({
		bucket_id = BUCKET,
		max_players = 4,
		attributes = {MyNetwork.MAP_ATTRIBUTE_KEY: map_name},
	})
	#endregion
	record("HMultiplayer.host_async", HMultiplayer.last_result)
	if not hosted:
		failed("open", "Could not host: %s." % EOS.result_str(HMultiplayer.last_result))
		return
	if HMultiplayer.lobby == null:
		done("open", "Listening on port %d over ENet, on %s." % [HMultiplayer.enet_port, map_name])
	else:
		done("open", "Lobby %s on %s. Listening for P2P connections." % [short_id(HMultiplayer.lobby.lobby_id), map_name])
	if HMultiplayer.get_peer_ids().is_empty():
		waiting("partner", "Waiting for %s to connect" % partner_name())


func _on_peer_joined(peer_id: int) -> void:
	if guest or is_step_done("partner"):
		return
	#region partner
	var user_id := HMultiplayer.get_peer_user_id(peer_id)
	var player_name := HMultiplayer.get_peer_display_name(peer_id)
	#endregion
	if user_id == "":
		done("partner", "Peer %d is %s, connected over %s." % [peer_id, player_name, _transport_name()])
	else:
		done("partner", "Peer %d is %s, signed in as %s, connected over %s." % [peer_id, player_name, who(user_id), _transport_name()])


func _on_peer_left(peer_id: int) -> void:
	if not guest:
		_after_peer_left.call_deferred(HMultiplayer.get_peer_display_name(peer_id))


func _after_peer_left(player_name: String) -> void:
	if not HMultiplayer.is_active():
		return
	if _in_match:
		toast("%s left the match." % player_name)
	elif HMultiplayer.get_peer_ids().is_empty() and is_step_done("partner"):
		step("partner").set_state(StepRow.State.TODO)
		waiting("partner", "%s left the %s. Waiting for %s to connect" % [player_name, "game" if _enet() else "lobby", partner_name()])


func _start() -> void:
	if not HMultiplayer.is_host():
		failed("start", "Host a match first.")
		return
	#region start
	var map_name := _map_name
	if HMultiplayer.lobby != null:
		map_name = HMultiplayer.lobby.get_attribute_value(MyNetwork.MAP_ATTRIBUTE_KEY, map_name)
	Store.network.start_game(MyNetwork.Maps[map_name])
	#endregion
	_in_match = true
	_overlay.show()
	done("start", "Match started on %s." % map_name)


func _find() -> void:
	var host_id: String = PlayerLink.host().get("product_user_id", "")
	if host_id == "":
		failed("find", "Player 1 is not signed in yet.")
		return
	waiting("find", "Searching")
	_results.clear()
	var joined_id := HMultiplayer.lobby.lobby_id if HMultiplayer.lobby else ""
	var already_in := false
	#region find
	var lobbies = await HLobbies.search_by_product_user_id_async(host_id)
	for lobby: HLobby in lobbies if lobbies else []:
		if lobby.bucket_id != BUCKET:
			continue
		var joined := lobby.lobby_id == joined_id
		already_in = already_in or joined
		_results.add_row([short_id(lobby.lobby_id), lobby.get_attribute_value(MyNetwork.MAP_ATTRIBUTE_KEY, "-"), "%d / %d" % [lobby.max_members - lobby.open_slots, lobby.max_members], "Joined" if joined else small_button("Join", _join.bind(lobby))])
	#endregion
	if _results.row_count() == 0:
		failed("find", "No match lobby from Player 1 yet. Host one in Player 1's window, then search again.")
	elif already_in:
		done("find", "You already joined this lobby (%s)." % short_id(joined_id))
	else:
		done("find", "Found Player 1's lobby. Use Join.")


func _join(found: HLobby) -> void:
	if HMultiplayer.is_active():
		return
	step("wait").set_state(StepRow.State.TODO)
	step("back").set_state(StepRow.State.TODO)
	waiting("find", "Connecting to 127.0.0.1:%d over ENet" % HMultiplayer.enet_port if _enet() else "Joining and connecting over P2P")
	#region find
	HMultiplayer.display_name = PlayerLink.display_name()
	var joined := await HMultiplayer.join_async(found)
	#endregion
	record("HMultiplayer.join_async", HMultiplayer.last_result)
	if not joined and _enet():
		failed("find", "Could not connect to 127.0.0.1:%d: %s. Host the match in Player 1's window first, then Join again." % [HMultiplayer.enet_port, EOS.result_str(HMultiplayer.last_result)])
		return
	if not joined and HMultiplayer.last_result == EOS.Result.NoConnection:
		failed("find", "Could not join: Player 1 is reconnecting to its lobby, for example after its app was in the background. Try Join again in a few seconds.")
		return
	if not joined and HMultiplayer.last_result == EOS.Result.NotFound:
		_clear_results()
		failed("find", "Could not join: NotFound. That lobby is gone because Player 1 closed it. Search again to find Player 1's current match.")
		return
	if not joined:
		failed("find", "Could not join: %s. Is Player 1's match still open?" % EOS.result_str(HMultiplayer.last_result))
		return
	if HMultiplayer.lobby == null:
		done("find", "Connected to Player 1 at 127.0.0.1:%d over ENet as peer %d." % [HMultiplayer.enet_port, multiplayer.get_unique_id()])
	else:
		_show_joined(HMultiplayer.lobby)
		done("find", "Joined lobby %s and connected to Player 1 over EOS P2P as peer %d." % [short_id(HMultiplayer.lobby.lobby_id), multiplayer.get_unique_id()])
	if not is_step_done("wait"):
		_leave_lobby_btn.show()
		waiting("wait", "Waiting for Player 1 to start the match")


func _show_joined(lobby: HLobby) -> void:
	_clear_results()
	if _results and lobby:
		_results.add_row([short_id(lobby.lobby_id), lobby.get_attribute_value(MyNetwork.MAP_ATTRIBUTE_KEY, "-"), "%d / %d" % [lobby.members.size(), lobby.max_members], "Joined"])


func _leave_lobby() -> void:
	_leave_lobby_btn.hide()
	if HMultiplayer.is_active():
		await HMultiplayer.leave_async()
	_clear_results()
	skip("wait", "You left before the match started.")
	done("back", "Left Player 1's game. %s" % _again_text())


func _on_game_shown() -> void:
	if not guest or not HMultiplayer.is_active():
		return
	_in_match = true
	_overlay.show()
	_leave_lobby_btn.hide()
	done("wait", "The map arrived. You are in the match.")


func _on_ended(reason: HMultiplayer.EndReason) -> void:
	if reason == HMultiplayer.EndReason.LEFT:
		if _in_match:
			_leave_match()
		return
	var text := "Player 1 ended the match." if reason == HMultiplayer.EndReason.HOST_LEFT else "The match ended: %s." % HMultiplayer.EndReason.find_key(reason)
	toast(text)
	_leave_match()
	if not guest:
		return
	_leave_lobby_btn.hide()
	_clear_results()
	if not is_step_done("wait"):
		skip("wait", "The match ended before it started.")
	done("back", "%s %s" % [text, _again_text()])


func _again_text() -> String:
	return "Join again once Player 1 hosts the next match." if _enet() else "Search again to join Player 1's next match."


func _clear_results() -> void:
	if _results:
		_results.clear()


func _end() -> void:
	waiting("back", "Closing")
	_leave_match()
	_clear_results()
	var closed := true
	#region back
	if HMultiplayer.is_active():
		closed = await HMultiplayer.leave_async()
	#endregion
	done("back", "Match closed." if closed else "Match closed. The lobby call failed; see Activity.")


func _leave_match() -> void:
	_in_match = false
	_overlay.hide()
	Store.network.leave_game()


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
	if HMultiplayer.is_active():
		HMultiplayer.leave_async()
