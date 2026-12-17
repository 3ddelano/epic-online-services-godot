extends "../../scenario.gd"

const TITLE := "A dedicated server sets up without a login, verifies a joining player's id token and registers the player in its session"
const PLAYERS := {"server": "device", "client": "device"}
const SIGN_IN := false
const COVERS := ["HPlatform.setup_eos_async", "HPlatform.is_ready", "HAuth.is_logged_in", "HSessions.create_session_async", "HSession.register_players_async", "HSession.unregister_players_async", "HSession.destroy_async", "HStats.get_stats_async", "EOS.Connect.ConnectInterface.copy_id_token", "EOS.Connect.ConnectInterface.verify_id_token"]
const SESSION_NAME := "E2EServer"


func server() -> void:
	given("a dedicated server sets up the platform with the server client's credentials")
	var creds: HCredentials = credentials()
	creds.client_id = _env("SERVER_CLIENT_ID")
	creds.client_secret = _env("SERVER_CLIENT_SECRET")
	if creds.client_id == "" or creds.client_secret == "":
		skip(NEEDS_PORTAL_SETUP, "sample/.env has no SERVER_CLIENT_ID and SERVER_CLIENT_SECRET; add a client with a server policy in the Developer Portal")
		return
	HPlatform.is_server = true
	HPlatform.flags = EOS.Platform.PlatformFlags.DisableOverlay
	if not then_done("setup_eos_async returns true", await HPlatform.setup_eos_async(creds), HPlatform):
		return
	then("the platform is ready and nobody is logged in", HPlatform.is_ready() and not HAuth.is_logged_in() and not HAuth.has_epic_account())

	when("the server creates a session without a login")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 4, bucket_id = tag, host_address = "127.0.0.1:7777", attributes = {e2e_mode = "server"}})
	if not done(session != null, HSessions):
		return
	cleanup("the server destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	then("the session is active with four open slots", session.is_active() and session.open_slots == 4)
	publish("server_ready")

	given("a player sent its product user id and id token to the server")
	var joining: Variant = await receive("client_token")
	if not joining is Dictionary:
		return
	var player_id: String = joining.get("product_user_id", "")
	var player_token: String = joining.get("json_web_token", "")

	when("the server verifies a changed copy of the token")
	var tampered: Dictionary = await _verify(player_id, player_token.left(-6) + "AAAAAA")
	then("verify_id_token fails, so the server would turn the player away", not EOS.is_success(tampered), EOS.result_str(tampered))

	when("the server verifies the player's token")
	var verified: Dictionary = await _verify(player_id, player_token)
	if not then_equal("verify_id_token completes with Success", EOS.result_str(verified), "Success"):
		return
	then("the verified product user id is the one the player sent", verified.get("product_user_id") == player_id)

	when("the server registers the verified player in the session")
	var ids := PackedStringArray([str(verified.product_user_id)])
	then_done("register_players_async returns true", await session.register_players_async(ids), session)
	then("the player is registered and one slot is taken", player_id in session.registered_players and session.open_slots == 3)

	when("the server makes a call that needs a logged in player")
	forget_failures()
	then_failed("get_stats_async fails with InvalidUser", (await HStats.get_stats_async(player_id)).is_empty(), HStats, "HStats.get_stats_async", EOS.Result.InvalidUser)

	when("the player leaves and the server unregisters it")
	publish("registered")
	await receive("client_left")
	then_done("unregister_players_async returns true", await session.unregister_players_async(ids), session)
	then("no player is registered", session.registered_players.is_empty() and session.open_slots == 4)

	when("the server shuts the session down")
	then_done("destroy_async returns true", await session.destroy_async(), session)


func client() -> void:
	given("the server is up")
	if await receive("server_ready") == null:
		return
	if not await sign_in():
		return

	when("the player copies its id token and sends it to the server")
	var copied: Dictionary = EOS.Connect.ConnectInterface.copy_id_token(EOS.Connect.CopyIdTokenOptions.new())
	if not then_equal("copy_id_token returns Success", EOS.result_str(copied), "Success"):
		return
	publish("client_token", {"product_user_id": HAuth.product_user_id, "json_web_token": copied.id_token.json_web_token})
	then("the server registers the player", await receive("registered") != null)
	publish("client_left")


func _verify(product_user_id: String, json_web_token: String) -> Dictionary:
	var opts := EOS.Connect.VerifyIdTokenOptions.new()
	opts.id_token = EOS.Connect.IdToken.new()
	opts.id_token.product_user_id = product_user_id
	opts.id_token.json_web_token = json_web_token
	return await EOS.Connect.ConnectInterface.verify_id_token(opts).completed
