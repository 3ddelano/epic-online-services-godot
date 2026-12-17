extends "../../scenario.gd"

const TITLE := "A new player signs in with a Device ID, signs out and gets a new identity after deleting it"
const PLAYERS := {"player": "fresh"}
const SIGN_IN := false
const TIMEOUT := 240
const COVERS := ["HPlatform.setup_eos_async", "HPlatform.is_ready", "HAuth.login_anonymous_async", "HAuth.is_logged_in", "HAuth.has_epic_account", "HAuth.logout_async", "HAuth.delete_device_id_async"]
const LEAVES := ["a second throwaway product user from signing in again after deleting the device id"]


func player() -> void:
	var events := {"logged_in": 0, "logged_out": 0}
	HAuth.logged_in.connect(func() -> void: events.logged_in += 1)
	HAuth.logged_out.connect(func() -> void: events.logged_out += 1)

	given("the EOS platform is set up with the sample's credentials")
	if not await set_up_platform():
		return
	then("the platform is ready", HPlatform.is_ready())
	then("nobody is logged in yet", not HAuth.is_logged_in())

	when("the player signs in without credentials")
	if not await sign_in():
		return
	var first_id: String = HAuth.product_user_id
	then("the player is logged in", HAuth.is_logged_in(), result_of(HAuth))
	then("the player has a product user id", first_id != "")
	then("the player has no Epic account", not HAuth.has_epic_account())
	then_equal("the display name is the one passed in", HAuth.display_name, player_name())
	then_equal("logged_in was emitted once", events.logged_in, 1)

	when("the player signs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then("nobody is logged in", not HAuth.is_logged_in())
	then_equal("logged_out was emitted once", events.logged_out, 1)

	when("the player signs in again on the same device")
	if not done(await HAuth.login_anonymous_async(player_name()), HAuth):
		return
	then("it is the same product user", HAuth.product_user_id == first_id)

	when("the player signs out and deletes the device id")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_done("delete_device_id_async returns true", await HAuth.delete_device_id_async(), HAuth)

	when("the player signs in once more")
	if not done(await HAuth.login_anonymous_async(player_name()), HAuth):
		return
	then("it is a new product user", HAuth.product_user_id != "" and HAuth.product_user_id != first_id)
