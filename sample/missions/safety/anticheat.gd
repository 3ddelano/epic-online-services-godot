extends Mission

var _peer_handle := ""
var _messages := 0


func lead() -> String:
	return "Easy Anti-Cheat protects a match by watching each game client and passing integrity messages between players. This mission walks through the client calls for a peer-to-peer match."


func how_it_works() -> String:
	return "A protected game is started through the Easy Anti-Cheat bootstrapper, which loads the anti-cheat module before your game runs. Only then does the SDK hand out the anti-cheat client interface. [b]HPlatform.is_anticheat_client_available()[/b] tells whether it did, without the engine error an anti-cheat call logs when the interface is missing.\n\nIn a peer-to-peer match every player calls [b]begin_session[/b] in PeerToPeer mode, then [b]register_peer[/b] for each other player. The SDK raises [code]message_to_peer[/code] with bytes your game sends to that player over its own connection, and the receiver passes them to [b]receive_message_from_peer[/b]. When the match ends, [b]unregister_peer[/b] and [b]end_session[/b].\n\nA build run from the Godot editor is not started by the bootstrapper, so the interface is missing and these calls are skipped. Set up Easy Anti-Cheat for your product in the Developer Portal and package the game with the bootstrapper to run them for real."


func docs() -> Array:
	return [
		["Anti-cheat overview", "https://dev.epicgames.com/docs/game-services/anti-cheat"],
		["Using anti-cheat", "https://dev.epicgames.com/docs/game-services/anti-cheat/using-anti-cheat"],
		["Anti-cheat interfaces", "https://dev.epicgames.com/docs/game-services/anti-cheat/anti-cheat-interfaces"],
	]


func build() -> void:
	var check := add_step("available", "Check for the anti-cheat client", "Only games started by the anti-cheat bootstrapper get this interface.")
	check.add_action("Check", _check, true)
	var begin := add_step("begin", "Begin a peer-to-peer session", "Start protecting this player for a match without a server.")
	begin.add_action("Begin session", _begin, true)
	var register := add_step("register", "Register the other player", "Tell anti-cheat about the second player in the match.")
	register.add_action("Register peer", _register, true)
	add_step("messages", "Pass messages between players", "Anti-cheat produces messages for each peer that your game must deliver.")
	var finish := add_step("end", "End the session", "Unregister the peer and stop protecting the match.")
	finish.add_action("End session", _end, true)
	IEOS.anticheat_client_interface_message_to_peer.connect(_on_message_to_peer)


func on_start() -> void:
	_check()


func cleanup() -> void:
	if IEOS.anticheat_client_interface_message_to_peer.is_connected(_on_message_to_peer):
		IEOS.anticheat_client_interface_message_to_peer.disconnect(_on_message_to_peer)


func _check() -> void:
	#region available
	var available := HPlatform.is_anticheat_client_available()
	#endregion
	if available:
		done("available", "The anti-cheat client is running.")
		return
	skip("available", "Not available: this game was not started through the Easy Anti-Cheat bootstrapper.")
	var reason := "Skipped: needs a build started by the anti-cheat bootstrapper. The code still shows how it works."
	for id in ["begin", "register", "messages", "end"]:
		skip(id, reason)


func _begin() -> void:
	#region begin
	var opts := EOS.AntiCheatClient.BeginSessionOptions.new()
	opts.mode = EOS.AntiCheatClientMode.PeerToPeer
	var result := EOS.AntiCheatClient.AntiCheatClientInterface.begin_session(opts)
	#endregion
	record("begin_session", result, "PeerToPeer")
	if ok(result):
		done("begin", "Session started in peer-to-peer mode.")
	else:
		failed("begin", result)


func _register() -> void:
	var peer := partner_user_id()
	if peer == "":
		failed("register", "Add Player 2 from the top bar and let it sign in, then register it.")
		return
	#region register
	var opts := EOS.AntiCheatClient.RegisterPeerOptions.new()
	opts.peer_handle = peer
	opts.peer_product_user_id = peer
	opts.client_type = EOS.AntiCheatCommonClientType.ProtectedClient
	opts.client_platform = _platform()
	var result := EOS.AntiCheatClient.AntiCheatClientInterface.register_peer(opts)
	#endregion
	record("register_peer", result)
	if ok(result):
		_peer_handle = peer
		done("register", "Registered %s." % who(peer))
		waiting("messages", "Waiting for anti-cheat to produce a message for %s…" % who(peer))
	else:
		failed("register", result)


func _on_message_to_peer(data: Dictionary) -> void:
	_messages += 1
	var bytes: PackedByteArray = data.get("message_data", PackedByteArray())
	if not is_step_done("messages"):
		done("messages", "Anti-cheat produced a %d-byte message for %s. A real game sends it over P2P, and the receiver calls receive_message_from_peer." % [bytes.size(), who(str(data.get("client_handle", "")))])


func _end() -> void:
	#region end
	if _peer_handle != "":
		var unregister := EOS.AntiCheatClient.UnregisterPeerOptions.new()
		unregister.peer_handle = _peer_handle
		EOS.AntiCheatClient.AntiCheatClientInterface.unregister_peer(unregister)
	var result := EOS.AntiCheatClient.AntiCheatClientInterface.end_session()
	#endregion
	record("end_session", result)
	if ok(result):
		done("end", "Session ended after %d message%s." % [_messages, "" if _messages == 1 else "s"])
	else:
		failed("end", result)


func _platform() -> EOS.AntiCheatCommonClientPlatform:
	match OS.get_name():
		"Windows":
			return EOS.AntiCheatCommonClientPlatform.Windows
		"macOS":
			return EOS.AntiCheatCommonClientPlatform.Mac
		"Linux":
			return EOS.AntiCheatCommonClientPlatform.Linux
	return EOS.AntiCheatCommonClientPlatform.Unknown
