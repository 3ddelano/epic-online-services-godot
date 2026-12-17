extends "../../scenario.gd"

const TITLE := "A player gets an id token for its product user and the token verifies"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.Connect.ConnectInterface.copy_id_token", "EOS.Connect.ConnectInterface.verify_id_token", "EOS.Connect.ConnectInterface.get_logged_in_users_count", "EOS.Connect.ConnectInterface.get_logged_in_user_by_index", "EOS.Connect.ConnectInterface.get_login_status", "HAuth.logout_async"]


func player() -> void:
	var user_id: String = HAuth.product_user_id

	when("the game asks the SDK who is logged in")
	then_equal("one product user is logged in", EOS.Connect.ConnectInterface.get_logged_in_users_count(), 1)
	then("it is the player", EOS.Connect.ConnectInterface.get_logged_in_user_by_index(0) == user_id)
	then_equal("its login status is LoggedIn", EOS.Connect.ConnectInterface.get_login_status(), EOS.LoginStatus.LoggedIn)
	then_equal("another user's status is NotLoggedIn", EOS.Connect.ConnectInterface.get_login_status("0".repeat(31) + "1"), EOS.LoginStatus.NotLoggedIn)

	when("the player copies its id token")
	var copied: Dictionary = EOS.Connect.ConnectInterface.copy_id_token(EOS.Connect.CopyIdTokenOptions.new())
	if not then_equal("copy_id_token returns Success", EOS.result_str(copied), "Success"):
		return
	var token: Dictionary = copied.id_token
	then("the token is for the player and is a JWT of three parts", token.product_user_id == user_id and str(token.json_web_token).split(".").size() == 3)

	when("the game verifies the token")
	var verify := EOS.Connect.VerifyIdTokenOptions.new()
	verify.id_token = EOS.Connect.IdToken.new()
	verify.id_token.product_user_id = user_id
	verify.id_token.json_web_token = token.json_web_token
	var verified: Dictionary = await EOS.Connect.ConnectInterface.verify_id_token(verify).completed
	if then_equal("verify_id_token completes with Success", EOS.result_str(verified), "Success"):
		then("the result names the player and this product", verified.product_user_id == user_id and verified.product_id == credentials().product_id and verified.deployment_id == credentials().deployment_id)

	when("the game verifies a token that was changed")
	verify.id_token.json_web_token = str(token.json_web_token).left(-6) + "AAAAAA"
	var tampered: Dictionary = await EOS.Connect.ConnectInterface.verify_id_token(verify).completed
	then("verify_id_token fails", not EOS.is_success(tampered), EOS.result_str(tampered))

	when("the game verifies the token for another product user")
	verify.id_token.json_web_token = token.json_web_token
	verify.id_token.product_user_id = "0".repeat(31) + "1"
	var other: Dictionary = await EOS.Connect.ConnectInterface.verify_id_token(verify).completed
	then("verify_id_token fails", not EOS.is_success(other), EOS.result_str(other))

	when("the player signs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("no product user is logged in", EOS.Connect.ConnectInterface.get_logged_in_users_count(), 0)
	then_equal("the player's status is NotLoggedIn", EOS.Connect.ConnectInterface.get_login_status(user_id), EOS.LoginStatus.NotLoggedIn)
	var opts := EOS.Connect.CopyIdTokenOptions.new()
	opts.local_user_id = user_id
	then("copy_id_token no longer returns a token", not EOS.is_success(EOS.Connect.ConnectInterface.copy_id_token(opts)))
