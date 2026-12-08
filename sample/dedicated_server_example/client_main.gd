extends Control

@onready var PRODUCT_NAME: String = Env.get_var("PRODUCT_NAME")
@onready var PRODUCT_VERSION: String = Env.get_var("PRODUCT_VERSION")
@onready var PRODUCT_ID: String = Env.get_var("PRODUCT_ID")
@onready var SANDBOX_ID: String = Env.get_var("SANDBOX_ID")
@onready var DEPLOYMENT_ID: String = Env.get_var("DEPLOYMENT_ID")
@onready var ENCRYPTION_KEY: String = Env.get_var("ENCRYPTION_KEY")

@onready var CLIENT_ID: String = Env.get_var("CLIENT_ID")
@onready var CLIENT_SECRET: String = Env.get_var("CLIENT_SECRET")

const SESSION_SEARCH_TIMEOUT_SEC = 60.0
const SESSION_SEARCH_MAX_DELAY_SEC = 8.0

signal _connection_settled(connected: bool)

func _log(msg: String):
	print_rich("[color=WEB_GREEN]Client " + HAuth.product_user_id + ": " + msg + "[/color]")


func _ready() -> void:
	var credentials = HCredentials.new()
	credentials.product_name = PRODUCT_NAME
	credentials.product_version = PRODUCT_VERSION
	credentials.product_id = PRODUCT_ID
	credentials.sandbox_id = SANDBOX_ID
	credentials.deployment_id = DEPLOYMENT_ID
	credentials.client_id = CLIENT_ID
	credentials.client_secret = CLIENT_SECRET
	credentials.encryption_key = ENCRYPTION_KEY
	
	_log("Setting up EOS for dedicated client...")
	var setup_success := await HPlatform.setup_eos_async(credentials)
	if not setup_success:
		_log("Failed to setup EOS. See logs for error details")
		return
	
	if not await _login():
		_log("Login failed: %s" % EOS.result_str(HAuth.last_result))
		return
	_log("Client logged in")

	var sessions: Array[HSession] = await _find_sessions()
	if sessions.is_empty():
		_log("No session with open slots found within %s seconds" % SESSION_SEARCH_TIMEOUT_SEC)
		return
	for found in sessions:
		if await _join_server(found):
			return
	_log("Could not connect to any server")


func _login() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--devuser="):
			var username := arg.trim_prefix("--devuser=")
			_log("Logging in with the Dev Auth Tool as %s..." % username)
			return await HAuth.login_devtool_async("localhost:4545", username)
	_log("Logging in anonymously (start with -- --devuser=<credential> to use the Dev Auth Tool)...")
	return await HAuth.login_anonymous_async("Dedicated client")


func _join_server(found: HSession) -> bool:
	_log("Joining session: session_id=%s" % found.session_id)
	var session := await HSessions.join_async(found, "Party")
	if not session:
		return false

	var address := session.host_address.rsplit(":", true, 1)
	var peer := ENetMultiplayerPeer.new()
	if address.size() != 2 or not address[1].is_valid_int() or peer.create_client(address[0], address[1].to_int()) != OK:
		_log("The session's host_address is not a valid host:port, leaving the session")
		await session.leave_async()
		return false
	multiplayer.multiplayer_peer = peer

	var on_connected := func() -> void: _connection_settled.emit(true)
	var on_failed := func() -> void: _connection_settled.emit(false)
	multiplayer.connected_to_server.connect(on_connected)
	multiplayer.connection_failed.connect(on_failed)
	var connected: bool = await _connection_settled
	multiplayer.connected_to_server.disconnect(on_connected)
	multiplayer.connection_failed.disconnect(on_failed)
	if not connected:
		_log("Could not connect to %s, leaving the session" % session.host_address)
		multiplayer.multiplayer_peer = null
		await session.leave_async()
		return false

	var id_token_ret := EOS.Connect.ConnectInterface.copy_id_token(EOS.Connect.CopyIdTokenOptions.new())
	if not EOS.is_success(id_token_ret):
		_log("Failed to copy id token: result_code=%s" % EOS.result_str(id_token_ret))
		return true
	c_s_register_player.rpc_id(1, id_token_ret.id_token.product_user_id, id_token_ret.id_token.json_web_token)
	return true


func _find_sessions() -> Array[HSession]:
	var deadline := Time.get_ticks_msec() + SESSION_SEARCH_TIMEOUT_SEC * 1000
	var delay := 1.0
	while true:
		var found: Array[HSession] = await HSessions.search_by_attribute_async({level = "margao"})
		var sessions: Array[HSession] = []
		for session in found:
			if session.open_slots > 0:
				sessions.append(session)
		if not sessions.is_empty():
			sessions.sort_custom(func(a: HSession, b: HSession) -> bool: return int(a.get_attribute_value("started_at", 0)) > int(b.get_attribute_value("started_at", 0)))
			return sessions
		if Time.get_ticks_msec() + delay * 1000 > deadline:
			return []
		if found.is_empty():
			_log("No session found yet, searching again in %s seconds" % delay)
		else:
			_log("Found %d session(s), all full, searching again in %s seconds" % [found.size(), delay])
		await get_tree().create_timer(delay).timeout
		delay = minf(delay * 2, SESSION_SEARCH_MAX_DELAY_SEC)
	return []

	
@rpc("any_peer", "reliable")
func c_s_register_player(_product_user_id: String, _json_web_token: String):
	pass


@rpc("reliable")
func s_c_register_player_completed(is_success: bool):
	_log("Got register player completed response from server: register_success=%s" % str(is_success))
