extends "../../scenario.gd"

const TITLE := "With auto_connect_account off an Epic login stops after Epic Account Services, and a wrong Dev Auth credential fails"
const PLAYERS := {"player": "epic"}
const SIGN_IN := false
const COVERS := ["HAuth.login_devtool_async", "HAuth.has_epic_account", "HAuth.is_logged_in", "HAuth.logout_async"]


func player() -> void:
	var order: Array[String] = []
	var errors := {"login_error": [], "login_auth_error": []}
	for signal_name: String in ["logged_in_auth", "logged_in_connect", "logged_in", "logged_out_connect", "logged_out_auth", "logged_out"]:
		HAuth.connect(signal_name, func() -> void: order.append(signal_name))
	HAuth.login_error.connect(func(code: EOS.Result) -> void: errors.login_error.append(EOS.result_str(code)))
	HAuth.login_auth_error.connect(func(code: EOS.Result) -> void: errors.login_auth_error.append(EOS.result_str(code)))

	given("the platform is set up and auto_connect_account is off")
	if not await set_up_platform():
		return
	HAuth.auto_connect_account = false
	cleanup("player signs out of its Epic account", func() -> bool: return not HAuth.has_epic_account() or await HAuth.logout_async())

	when("the player signs in with a Dev Auth Tool credential that does not exist")
	var wrong_ok: bool = await HAuth.login_devtool_async(DEV_AUTH_URL, "e2e-no-such-credential")
	var code: EOS.Result = HAuth.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("login_devtool_async fails", not wrong_ok, HAuth, "HAuth.login_devtool_async", code)
	then_equal("login_auth_error and login_error were emitted once each with that result", [errors.login_auth_error, errors.login_error], [[EOS.result_str(code)], [EOS.result_str(code)]])
	then("nobody is logged in", not HAuth.has_epic_account() and not HAuth.is_logged_in())

	when("the player signs in with its Dev Auth Tool credential")
	order.clear()
	var ok: bool = await HAuth.login_devtool_async(DEV_AUTH_URL, credential)
	leaves_private(HAuth.display_name)
	if not then_done("login_devtool_async returns true", ok, HAuth):
		return
	then("the player has an Epic account", HAuth.has_epic_account() and HAuth.epic_account_id != "")
	then("the player is not logged in to Epic Game Services", not HAuth.is_logged_in() and HAuth.product_user_id == "")
	then("the display name is filled", HAuth.display_name != "")
	then_equal("logged_in_auth and logged_in were emitted, logged_in_connect was not", order, ["logged_in_auth", "logged_in"])

	when("the player signs out")
	order.clear()
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("logged_out_auth and logged_out were emitted", order, ["logged_out_auth", "logged_out"])
	then("nobody is logged in", not HAuth.has_epic_account())
