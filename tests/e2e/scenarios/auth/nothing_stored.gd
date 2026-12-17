extends "../../scenario.gd"

const TITLE := "On a device that never signed in, deleting the stored logins succeeds and the stored-login and launcher logins fail cleanly"
const PLAYERS := {"player": "fresh"}
const SIGN_IN := false
const COVERS := ["HAuth.delete_persistent_auth_async", "HAuth.delete_device_id_async", "HAuth.login_persistent_auth_async", "HAuth.login_launcher_async"]


func player() -> void:
	var events := {"login_error": [], "login_auth_error": []}
	HAuth.login_error.connect(func(code: EOS.Result) -> void: events.login_error.append(EOS.result_str(code)))
	HAuth.login_auth_error.connect(func(code: EOS.Result) -> void: events.login_auth_error.append(EOS.result_str(code)))

	given("the platform is set up on a device with no device id and no stored Epic login")
	if not await set_up_platform():
		return

	when("the game deletes the stored Epic login")
	then_quiet("delete_persistent_auth_async returns true", await HAuth.delete_persistent_auth_async(), HAuth, EOS.Result.Success)

	when("the game deletes the device id")
	then_quiet("delete_device_id_async returns true", await HAuth.delete_device_id_async(), HAuth, EOS.Result.Success)

	when("the game logs in with the stored Epic login")
	var stored_ok: bool = await HAuth.login_persistent_auth_async()
	var code: EOS.Result = HAuth.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("login_persistent_auth_async fails", not stored_ok, HAuth, "HAuth.login_persistent_auth_async", code)
	then_equal("login_auth_error and login_error were emitted once each with that result", [events.login_auth_error, events.login_error], [[EOS.result_str(code)], [EOS.result_str(code)]])

	when("the game logs in through the launcher without an exchange code on the command line")
	events.login_error.clear()
	then_failed("login_launcher_async fails", not await HAuth.login_launcher_async(), HAuth, "HAuth.login_launcher_async", EOS.Result.InvalidParameters)
	then_equal("login_error was emitted once", events.login_error, ["InvalidParameters"])
	then("nobody is logged in", not HAuth.is_logged_in() and not HAuth.has_epic_account())
