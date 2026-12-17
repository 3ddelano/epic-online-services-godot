extends "../../scenario.gd"

const TITLE := "A player signs in with an exchange code, as a game started by the Epic Games Launcher does"
const PLAYERS := {"player": "epic"}
const SIGN_IN := false
const COVERS := ["HAuth.login_async", "HAuth.has_epic_account", "HAuth.is_logged_in", "HAuth.logout_async"]


func player() -> void:
	var events := {"login_error": [], "login_auth_error": [], "logged_in": 0}
	HAuth.login_error.connect(func(code: EOS.Result) -> void: events.login_error.append(EOS.result_str(code)))
	HAuth.login_auth_error.connect(func(code: EOS.Result) -> void: events.login_auth_error.append(EOS.result_str(code)))
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)

	given("the platform is set up and the Dev Auth Tool hands out an exchange code")
	if not await set_up_platform():
		return
	var exchange_code: String = await _exchange_code()
	if exchange_code == "":
		skip("dev_auth_down", "the Dev Auth Tool on %s gave no exchange code for this credential" % DEV_AUTH_URL)
		return
	cleanup("player signs out", func() -> bool: return not (HAuth.has_epic_account() or HAuth.is_logged_in()) or await HAuth.logout_async())

	when("the player signs in with the exchange code")
	var ok: bool = await HAuth.login_async(_options(exchange_code))
	leaves_private(HAuth.display_name)
	if not then_done("login_async returns true", ok, HAuth):
		return
	_signed_in = true
	then("the player has an Epic account and a product user", HAuth.has_epic_account() and HAuth.is_logged_in())
	then("the display name is filled", HAuth.display_name != "")
	then_equal("logged_in was emitted once and no error signal", [events.logged_in, events.login_error, events.login_auth_error], [1, [], []])

	when("the player signs out and the game uses the same exchange code again")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	forget_failures()
	var again: bool = await HAuth.login_async(_options(exchange_code))
	var code: EOS.Result = HAuth.last_result
	then("the result is not Success, since a code works once", code != EOS.Result.Success)
	then_failed("login_async fails", not again, HAuth, "HAuth.login_async", code)
	then_equal("login_auth_error and login_error were emitted once each with that result", [events.login_auth_error, events.login_error], [[EOS.result_str(code)], [EOS.result_str(code)]])
	then("nobody is logged in", not HAuth.has_epic_account() and not HAuth.is_logged_in())


func _options(exchange_code: String) -> EOS.Auth.LoginOptions:
	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.ExchangeCode
	opts.credentials.token = exchange_code
	opts.scope_flags = HAuth.auth_login_scope_flags
	return opts


func _exchange_code() -> String:
	var request := HTTPRequest.new()
	request.timeout = 15.0
	add_child(request)
	if request.request("http://%s/%s/exchange_code" % [DEV_AUTH_URL, credential.uri_encode()]) != OK:
		request.queue_free()
		return ""
	var response: Array = await request.request_completed
	request.queue_free()
	var body: PackedByteArray = response[3]
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response[1] != 200 or not parsed is Dictionary:
		return ""
	var holder: Dictionary = parsed
	return str(holder.get("exchange_code", ""))
