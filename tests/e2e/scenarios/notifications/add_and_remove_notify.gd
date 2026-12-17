extends "../../scenario.gd"

const TITLE := "A game adds and removes its own notification subscription, and the default one keeps its signal working"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.Platform.PlatformInterface.get_notification_ids", "EOS.Connect.ConnectInterface.add_notify_login_status_changed", "EOS.Connect.ConnectInterface.remove_notify_login_status_changed", "HAuth.login_game_services_async", "HAuth.logout_async"]
const SIGNAL_NAME := "connect_interface_login_status_changed"

var _events: int = 0


func player() -> void:
	IEOS.connect_interface_login_status_changed.connect(func(_data: Dictionary) -> void: _events += 1)

	when("the game reads the ids of the notifications the platform subscribed to")
	var ids: Dictionary = EOS.Platform.PlatformInterface.get_notification_ids()
	then("each signal name has an id above 0", not ids.is_empty() and ids.values().all(func(id: Variant) -> bool: return id is int and id > 0), str(ids.size()))
	then("the login status, auth expiration and achievement notifications are among them", ids.has(SIGNAL_NAME) and ids.has("connect_interface_auth_expiration") and ids.has("achievements_interface_achievements_unlocked_v2"))
	then("every name is a signal of IEOS", ids.keys().all(func(signal_name: String) -> bool: return IEOS.has_signal(signal_name)))

	when("the player signs out and in with only the default subscription")
	var base: int = await _cycle()
	then("the login status signal fires", base > 0, str(base))

	when("the game adds a second subscription to the same notification")
	var own_id: int = EOS.Connect.ConnectInterface.add_notify_login_status_changed()
	then("add_notify returns a new id", own_id > 0 and own_id != ids.get(SIGNAL_NAME))
	then_equal("the signal fires twice per event", await _cycle(), base * 2)

	when("the game removes its own subscription")
	EOS.Connect.ConnectInterface.remove_notify_login_status_changed(own_id)
	then_equal("the signal fires once per event again", await _cycle(), base)

	when("the game removes the default subscription")
	EOS.Connect.ConnectInterface.remove_notify_login_status_changed(ids[SIGNAL_NAME])
	then_equal("the signal no longer fires", await _cycle(), 0)
	then("HAuth still tracks its own logout and login", HAuth.is_logged_in())

	when("the game subscribes again")
	var restored_id: int = EOS.Connect.ConnectInterface.add_notify_login_status_changed()
	cleanup("the game removes the subscription it added", func() -> bool:
		EOS.Connect.ConnectInterface.remove_notify_login_status_changed(restored_id)
		return true)
	then_equal("the signal fires once per event", await _cycle(), base)
	then_equal("get_notification_ids still lists the default id", EOS.Platform.PlatformInterface.get_notification_ids().get(SIGNAL_NAME), ids[SIGNAL_NAME])


func _cycle() -> int:
	_events = 0
	if not done(await HAuth.logout_async(), HAuth):
		return -1
	var opts := EOS.Connect.LoginOptions.new()
	opts.credentials = EOS.Connect.Credentials.new()
	opts.credentials.type = EOS.ExternalCredentialType.DeviceidAccessToken
	opts.credentials.token = null
	opts.user_login_info = EOS.Connect.UserLoginInfo.new()
	opts.user_login_info.display_name = player_name()
	if not done(await HAuth.login_game_services_async(opts), HAuth):
		return -1
	await sleep(0.5)
	return _events
