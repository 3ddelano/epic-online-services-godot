extends Control


@onready var PRODUCT_NAME: String = Env.get_var("PRODUCT_NAME")
@onready var PRODUCT_VERSION: String = Env.get_var("PRODUCT_VERSION")
@onready var PRODUCT_ID: String = Env.get_var("PRODUCT_ID")
@onready var SANDBOX_ID: String = Env.get_var("SANDBOX_ID")
@onready var DEPLOYMENT_ID: String = Env.get_var("DEPLOYMENT_ID")
@onready var ENCRYPTION_KEY: String = Env.get_var("ENCRYPTION_KEY")

@onready var SERVER_CLIENT_ID: String = Env.get_var("SERVER_CLIENT_ID")
@onready var SERVER_CLIENT_SECRET: String = Env.get_var("SERVER_CLIENT_SECRET")


const PORT = 5412
var peer = ENetMultiplayerPeer.new()
var _registered_players: Dictionary = {}


func _log(msg: String):
	print_rich("[color=cyan]Server: " + msg + "[/color]")


func _ready() -> void:
	var err = peer.create_server(PORT)
	if err != OK:
		_log("Could not start the ENet server on port %d: %s (%d). Is another server already running? Stopping without creating a session." % [PORT, error_string(err), err])
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	var credentials = HCredentials.new()
	credentials.product_name = PRODUCT_NAME
	credentials.product_version = PRODUCT_VERSION
	credentials.product_id = PRODUCT_ID
	credentials.sandbox_id = SANDBOX_ID
	credentials.deployment_id = DEPLOYMENT_ID
	credentials.client_id = SERVER_CLIENT_ID
	credentials.client_secret = SERVER_CLIENT_SECRET
	credentials.encryption_key = ENCRYPTION_KEY
	
	print("Setting up EOS for dedicated server...")
	HPlatform.cache_directory = ProjectSettings.globalize_path("user://eosg-server-cache")
	HPlatform.is_server = true
	HPlatform.flags = EOS.Platform.PlatformFlags.DisableOverlay
	
	var setup_success := await HPlatform.setup_eos_async(credentials)
	if not setup_success:
		_log("Failed to setup EOS. See logs for error details")
		return
	
	var session := await HSessions.create_session_async("Party", {
		max_players = 4,
		bucket_id = "party-bucket",
		host_address = "localhost:" + str(PORT),
		attributes = {level = "margao", started_at = int(Time.get_unix_time_from_system())},
	})
	if not session:
		return
	
	_log("Created the session, waiting for players on port %d" % PORT)



@rpc("any_peer", "reliable")
func c_s_register_player(product_user_id: String, json_web_token: String):
	var peerid = multiplayer.get_remote_sender_id()

	var id_token = EOS.Connect.IdToken.new()
	id_token.product_user_id = product_user_id
	id_token.json_web_token = json_web_token
	var verify_opts = EOS.Connect.VerifyIdTokenOptions.new()
	verify_opts.id_token = id_token
	var verify_ret: Dictionary = await EOS.Connect.ConnectInterface.verify_id_token(verify_opts).completed
	if not EOS.is_success(verify_ret):
		_log("Failed to verify id token: peer=%s, result_code=%s" % [peerid, EOS.result_str(verify_ret)])
		s_c_register_player_completed.rpc_id(peerid, false)
		peer.disconnect_peer(peerid)
		return

	var puid: String = verify_ret.product_user_id
	var session := HSessions.get_session("Party")
	if not session or not await session.register_players_async([puid]):
		_log("Failed to register a player: result_code=%s" % EOS.result_str(HSessions.last_result if not session else session.last_result))
		s_c_register_player_completed.rpc_id(peerid, false)
		return
	
	_log("Registered a player")
	if not peerid in multiplayer.get_peers():
		await _unregister_player(puid)
		return
	_registered_players[peerid] = puid
	s_c_register_player_completed.rpc_id(peerid, true)


func _on_peer_disconnected(peerid: int) -> void:
	if not _registered_players.has(peerid):
		return
	var puid: String = _registered_players[peerid]
	_registered_players.erase(peerid)
	await _unregister_player(puid)


func _unregister_player(puid: String) -> void:
	var session := HSessions.get_session("Party")
	if not session or not await session.unregister_players_async([puid]):
		_log("Failed to unregister a player who left: result_code=%s" % EOS.result_str(HSessions.last_result if not session else session.last_result))
		return
	_log("Unregistered a player who left")


@rpc("reliable")
func s_c_register_player_completed(is_success: bool):
	pass
