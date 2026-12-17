extends "../../scenario.gd"

const TITLE := "A game cancels an Account Portal login that waits for the player in the browser"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const PLATFORMS := ["linux"]
const COVERS := ["HAuth.cancel_login_async", "HAuth.login_account_portal_async", "HAuth.login_auto_async", "HAuth.login_anonymous_async"]
const EXPECTED_ERRORS := ["BUG: Unreferenced static string to 0", "RID allocations of type", "were leaked at exit", "ObjectDB instances leaked at exit", "Resources still in use at exit", "Pages in use exist at exit"]
const HIDDEN_DESKTOP: Array[String] = ["DISPLAY", "WAYLAND_DISPLAY", "XDG_RUNTIME_DIR", "DBUS_SESSION_BUS_ADDRESS", "XDG_CURRENT_DESKTOP", "DESKTOP_SESSION", "KDE_FULL_SESSION", "GNOME_DESKTOP_SESSION_ID"]


func player() -> void:
	var events := {"login_error": [], "login_auth_error": [], "logged_in": 0}
	HAuth.login_error.connect(func(code: EOS.Result) -> void: events.login_error.append(EOS.result_str(code)))
	HAuth.login_auth_error.connect(func(code: EOS.Result) -> void: events.login_auth_error.append(EOS.result_str(code)))
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)

	given("the platform is set up, and this process is cut off from the desktop so no browser window opens")
	for variable: String in HIDDEN_DESKTOP:
		OS.unset_environment(variable)
	OS.set_environment("BROWSER", "true")
	if not await set_up_platform():
		return

	when("the game cancels while no login is waiting")
	then_quiet("cancel_login_async returns true", await HAuth.cancel_login_async(), HAuth, EOS.Result.Success)

	when("the player starts an Account Portal login and does not finish it")
	var portal := {"done": false, "ok": true}
	var start_portal := func() -> void:
		portal.ok = await HAuth.login_account_portal_async()
		portal.done = true
	start_portal.call()
	await sleep(3.0)
	then("the login is still waiting after three seconds", not portal.done, result_of(HAuth))

	when("the game cancels the login")
	var cancelled: bool = await HAuth.cancel_login_async()
	then("cancel_login_async returns true", cancelled, result_of(HAuth))
	await then_eventually("the waiting login call returns", func() -> bool: return portal.done, 15.0)
	then_failed("it returned false with Canceled", not portal.ok, HAuth, "HAuth.login_account_portal_async", EOS.Result.Canceled)
	then_equal("login_auth_error and login_error were emitted once each with Canceled", [events.login_auth_error, events.login_error], [["Canceled"], ["Canceled"]])
	then("nobody is logged in", not HAuth.is_logged_in() and not HAuth.has_epic_account())

	when("login_auto_async opens the Account Portal in the EPIC_ACCOUNT mode and the game cancels it")
	events.login_error.clear()
	events.login_auth_error.clear()
	HAuth.auto_login_mode = HAuth.AutoLoginMode.EPIC_ACCOUNT
	var auto := {"done": false, "ok": true}
	var start_auto := func() -> void:
		auto.ok = await HAuth.login_auto_async(player_name())
		auto.done = true
	start_auto.call()
	await sleep(4.0)
	then("the login is still waiting after four seconds", not auto.done, result_of(HAuth))
	then("cancel_login_async returns true", await HAuth.cancel_login_async(), result_of(HAuth))
	await then_eventually("the waiting login call returns", func() -> bool: return auto.done, 15.0)
	then_failed("it returned false with Canceled, reported under its own name", not auto.ok, HAuth, "HAuth.login_auto_async", EOS.Result.Canceled)
	then_equal("login_auth_error and login_error were emitted once each with Canceled", [events.login_auth_error, events.login_error], [["Canceled"], ["Canceled"]])

	when("the player signs in with the device id after the cancelled logins")
	then_done("the player is signed in", await sign_in(), HAuth)
	then_equal("logged_in was emitted once", events.logged_in, 1)
