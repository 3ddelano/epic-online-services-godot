extends "../../scenario.gd"

const TITLE := "A player cannot sign in twice or without a name, and signs back in as the same user after signing out"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HAuth.login_anonymous_async", "HAuth.login_devtool_async", "HAuth.login_auto_async", "HAuth.logout_async", "HAuth.is_logged_in"]


func player() -> void:
	var order: Array[String] = []
	var errors: Array[String] = []
	for signal_name: String in ["logged_in_auth", "logged_in_connect", "logged_in", "logged_out_connect", "logged_out_auth", "logged_out", "display_name_changed"]:
		HAuth.connect(signal_name, func() -> void: order.append(signal_name))
	HAuth.login_error.connect(func(code: EOS.Result) -> void: errors.append(EOS.result_str(code)))

	given("the platform is set up and nobody is signed in")
	if not await set_up_platform():
		return

	when("the player signs in with a blank display name")
	then_failed("login_anonymous_async fails", not await HAuth.login_anonymous_async("   "), HAuth, "HAuth.login_anonymous_async", EOS.Result.InvalidParameters)
	then_equal("login_error was emitted once with the same result", errors, ["InvalidParameters"])
	then("nobody is logged in", not HAuth.is_logged_in())

	when("the player signs out while nobody is signed in")
	then_failed("logout_async fails", not await HAuth.logout_async(), HAuth, "HAuth.logout_async", EOS.Result.InvalidUser)

	when("the player signs in")
	order.clear()
	if not await sign_in():
		return
	var first_id: String = HAuth.product_user_id
	then_equal("the display name changed, then logged_in_connect and logged_in were emitted", order, ["display_name_changed", "logged_in_connect", "logged_in"])

	when("the game signs in again while the player is signed in")
	order.clear()
	errors.clear()
	then_failed("login_anonymous_async fails", not await HAuth.login_anonymous_async("someone-else"), HAuth, "HAuth.login_anonymous_async", EOS.Result.InvalidState)
	then_failed("login_devtool_async fails", not await HAuth.login_devtool_async(DEV_AUTH_URL, "nobody"), HAuth, "HAuth.login_devtool_async", EOS.Result.InvalidState)
	then_equal("login_error was emitted for each", errors, ["InvalidState", "InvalidState"])
	then_equal("no login signal was emitted", order, [])
	then("the player is still the same user with the same name", HAuth.product_user_id == first_id and HAuth.display_name == player_name())

	when("the game calls login_auto_async while the player is signed in")
	then_quiet("it returns true and changes nothing", await HAuth.login_auto_async("other") and HAuth.product_user_id == first_id and HAuth.display_name == player_name(), HAuth, EOS.Result.Success)
	then_equal("no login signal was emitted", order, [])

	when("the player signs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("logged_out_connect, the cleared display name and logged_out were emitted", order, ["logged_out_connect", "display_name_changed", "logged_out"])
	then("the ids and the display name are empty", HAuth.product_user_id == "" and HAuth.epic_account_id == "" and HAuth.display_name == "")

	when("the player signs in again")
	then_done("login_anonymous_async returns true", await HAuth.login_anonymous_async(player_name()), HAuth)
	then("it is the same product user", HAuth.product_user_id == first_id)
