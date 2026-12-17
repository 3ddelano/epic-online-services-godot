extends "../../scenario.gd"

const TITLE := "A player's Epic Game Services login is refreshed without a new logged_in, and other credentials are rejected while signed in"
const PLAYERS := {"player": "device"}
const COVERS := ["HAuth.login_game_services_async", "HAuth.logout_async", "HAuth.is_logged_in"]


func player() -> void:
	var events := {"logged_in": 0, "refreshed": 0, "expiring": 0, "connect_error": [], "login_error": []}
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)
	HAuth.login_refreshed.connect(func() -> void: events.refreshed += 1)
	HAuth.connect_auth_expiring.connect(func() -> void: events.expiring += 1)
	HAuth.login_connect_error.connect(func(code: EOS.Result) -> void: events.connect_error.append(EOS.result_str(code)))
	HAuth.login_error.connect(func(code: EOS.Result) -> void: events.login_error.append(EOS.result_str(code)))
	var first_id: String = HAuth.product_user_id

	when("the SDK announces that the login is about to expire")
	IEOS.connect_interface_auth_expiration.emit({"local_user_id": first_id})
	await then_eventually("HAuth refreshes the device id login and emits login_refreshed", func() -> bool: return events.refreshed == 1, 30.0)
	then_equal("logged_in was not emitted again and the game was not asked for credentials", [events.logged_in, events.expiring], [0, 0])
	then("the player is the same product user", HAuth.is_logged_in() and HAuth.product_user_id == first_id)

	when("the game logs in to Epic Game Services again with the device id while signed in")
	then_done("login_game_services_async returns true", await HAuth.login_game_services_async(_device_login()), HAuth)
	then_equal("login_refreshed was emitted and logged_in was not", [events.refreshed, events.logged_in], [2, 0])
	then("the player is the same product user with the same name", HAuth.product_user_id == first_id and HAuth.display_name == player_name())

	when("the game logs in with credentials of another type while signed in")
	forget_failures()
	var other := EOS.Connect.LoginOptions.new()
	other.credentials = EOS.Connect.Credentials.new()
	other.credentials.type = EOS.ExternalCredentialType.OpenidAccessToken
	other.credentials.token = "not-a-token"
	then_failed("login_game_services_async fails", not await HAuth.login_game_services_async(other), HAuth, "HAuth.login_game_services_async", EOS.Result.InvalidState)
	then_equal("login_error was emitted once", events.login_error, ["InvalidState"])
	then("the player is still signed in as the same product user", HAuth.is_logged_in() and HAuth.product_user_id == first_id)

	when("the player signs out and the game logs in with a token Epic rejects")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	events.login_error.clear()
	forget_failures()
	var rejected: bool = not await HAuth.login_game_services_async(other)
	var code: EOS.Result = HAuth.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("login_game_services_async fails", rejected, HAuth, "HAuth.login_game_services_async", code)
	then_equal("login_connect_error and login_error were emitted once each with that result", [events.connect_error, events.login_error], [[EOS.result_str(code)], [EOS.result_str(code)]])
	then("nobody is logged in", not HAuth.is_logged_in())

	when("the game logs in to Epic Game Services with the device id")
	then_done("login_game_services_async returns true", await HAuth.login_game_services_async(_device_login()), HAuth)
	then_equal("logged_in was emitted once", events.logged_in, 1)
	then("it is the same product user", HAuth.product_user_id == first_id)


func _device_login() -> EOS.Connect.LoginOptions:
	var opts := EOS.Connect.LoginOptions.new()
	opts.credentials = EOS.Connect.Credentials.new()
	opts.credentials.type = EOS.ExternalCredentialType.DeviceidAccessToken
	opts.credentials.token = null
	opts.user_login_info = EOS.Connect.UserLoginInfo.new()
	opts.user_login_info.display_name = player_name()
	return opts
