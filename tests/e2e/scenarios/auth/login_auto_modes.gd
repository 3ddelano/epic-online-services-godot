extends "../../scenario.gd"

const TITLE := "login_auto_async signs a player in with the device id when no Epic login is stored"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HAuth.login_auto_async", "HAuth.logout_async", "HAuth.has_epic_account"]


func player() -> void:
	var events := {"logged_in": 0, "login_error": 0, "login_auth_error": 0}
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)
	HAuth.login_error.connect(func(_code: EOS.Result) -> void: events.login_error += 1)
	HAuth.login_auth_error.connect(func(_code: EOS.Result) -> void: events.login_auth_error += 1)

	given("the platform is set up and this device stores no Epic login")
	if not await set_up_platform():
		return
	cleanup("player signs out", sign_out)

	when("the mode is ANONYMOUS and the game calls login_auto_async without a name")
	HAuth.auto_login_mode = HAuth.AutoLoginMode.ANONYMOUS
	if not then_done("login_auto_async returns true", await HAuth.login_auto_async(), HAuth):
		return
	_signed_in = true
	var first_id: String = HAuth.product_user_id
	then("the player is logged in without an Epic account", HAuth.is_logged_in() and not HAuth.has_epic_account())
	then_equal("the display name is Player", HAuth.display_name, "Player")
	then_equal("logged_in was emitted once and no error signal", [events.logged_in, events.login_error, events.login_auth_error], [1, 0, 0])
	then_done("the player signs out", await HAuth.logout_async(), HAuth)

	when("the mode is EPIC_ACCOUNT_IF_STORED and the game calls login_auto_async with a name")
	HAuth.auto_login_mode = HAuth.AutoLoginMode.EPIC_ACCOUNT_IF_STORED
	forget_failures()
	then_quiet("it returns true, and the failed try at the stored login is not reported", await HAuth.login_auto_async(player_name()), HAuth, EOS.Result.Success)
	then("it is the same device id player, without an Epic account", HAuth.product_user_id == first_id and not HAuth.has_epic_account())
	then_equal("the display name is the one passed in", HAuth.display_name, player_name())
	then_equal("logged_in was emitted once more and no error signal", [events.logged_in, events.login_error, events.login_auth_error], [2, 0, 0])
