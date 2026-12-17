extends "../../scenario.gd"

const TITLE := "A player signs in with an Epic account through the Dev Auth Tool and signs out"
const PLAYERS := {"player": "epic"}
const SIGN_IN := false
const COVERS := ["HAuth.login_devtool_async", "HAuth.is_logged_in", "HAuth.has_epic_account", "HAuth.get_user_info_async", "HAuth.get_external_account_by_type_async", "HAuth.logout_async"]


func player() -> void:
	var events := {"logged_in": 0, "logged_out": 0}
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)
	HAuth.logged_out.connect(func() -> void: events.logged_out += 1)

	given("the EOS platform is set up with the sample's credentials")
	if not await set_up_platform():
		return

	when("the player signs in with a Dev Auth Tool credential")
	if not await sign_in():
		return
	then("the player is logged in", HAuth.is_logged_in())
	then("the player has an Epic account", HAuth.has_epic_account())
	then("the player has an Epic account id and a product user id", HAuth.epic_account_id != "" and HAuth.product_user_id != "")
	then("the player has a display name", HAuth.display_name != "")
	then_equal("logged_in was emitted once", events.logged_in, 1)

	when("the player reads its own user info")
	var info: HUserInfo = await HAuth.get_user_info_async()
	if then("get_user_info_async returns the user", info != null, result_of(HAuth)):
		then("it is the logged in account", info.user_id == HAuth.epic_account_id)
		then("its display name matches the login", info.display_name == HAuth.display_name)

	when("the player looks up the Epic account linked to its product user")
	var account: HExternalAccount = await HAuth.get_external_account_by_type_async(EOS.ExternalAccountType.Epic)
	if then("get_external_account_by_type_async returns the account", account != null, result_of(HAuth)):
		then("it is the logged in Epic account", account.account_id == HAuth.epic_account_id)

	when("the player signs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then("nobody is logged in", not HAuth.is_logged_in() and not HAuth.has_epic_account())
	then_equal("logged_out was emitted once", events.logged_out, 1)
