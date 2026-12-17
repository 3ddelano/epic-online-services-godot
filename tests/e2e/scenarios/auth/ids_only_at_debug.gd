extends "../../scenario.gd"

const TITLE := "The plugin prints a player's ids only at the DEBUG log level"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HAuth.login_anonymous_async", "HAuth.logout_async", "HStats.get_stats_async", "HStorage.exists_async", "HAuth.get_external_accounts_async"]


func player() -> void:
	given("the plugin logs at INFO and the SDK log is at Info")
	HLog.log_level = HLog.LogLevel.INFO
	if not await set_up_platform():
		return

	when("the player signs in, makes some calls and signs out")
	if not await _play("info"):
		return
	var user_id: String = HAuth.product_user_id
	then_done("the player signs out", await HAuth.logout_async(), HAuth)
	var info_log: String = own_log()
	then("the log has the INFO line for the login", info_log.contains("[INFO] [HAuth] Logged into Epic Games Services"))
	then("the log does not have the product user id", user_id != "" and not info_log.contains(user_id))

	when("the plugin logs at DEBUG and the player does the same")
	HLog.log_level = HLog.LogLevel.DEBUG
	if not await _play("debug"):
		return
	then("the log now has the product user id", own_log().contains(user_id))
	HLog.log_level = HLog.LogLevel.INFO


func _play(marker: String) -> bool:
	if not await sign_in():
		return false
	await HStats.get_stats_async()
	await HStorage.exists_async(tag + "-none.dat")
	await HAuth.get_external_accounts_async()
	await HStats.get_stats_async("not-an-id")
	forget_failures()
	print("e2e-marker-" + marker)
	return await wait_until(func() -> bool: return own_log().contains("e2e-marker-" + marker), 5.0)
