extends Mission

var _status_table: DataTable


func lead() -> String:
	return "Your game knows when the network drops or the app goes to the background; EOS does not. You tell the platform, and it pauses or resumes its work to match."


func how_it_works() -> String:
	return "The platform keeps a [b]network status[/b] (Disabled, Offline or Online) and an [b]application status[/b] (Foreground or one of the background states). Desktop builds start Online and in the Foreground. Report network changes with [b]HPlatform.set_network_status[/b], for example when the OS says the connection is gone. On Android and iOS the [b]EOSGRuntime[/b] autoload sets the application status when the OS suspends and resumes the app; [b]set_application_status[/b] sets it by hand.\n\nWhile the status is Offline, calls that need the backend wait for the network and fail with TimedOut after 30 seconds. Set it back to Online and they work again."


func docs() -> Array:
	return [
		["Platform interface", "https://dev.epicgames.com/docs/game-services/eos-platform-interface"],
		["EOS_Platform_SetNetworkStatus", "https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-network-status"],
		["EOS_Platform_SetApplicationStatus", "https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-application-status"],
	]


func build() -> void:
	var read := add_step("read", "Read the current status", "Ask the platform what it thinks the network and app state are.")
	_status_table = table(["Status", "Value"], "Not read yet.")
	read.add_body(_status_table)
	read.add_action("Read status", _read, true)
	read.repeatable = true
	var offline := add_step("offline", "Go offline", "Pretend the connection dropped.")
	offline.add_action("Set Offline", _go_offline, true)
	var online := add_step("online", "Come back online", "Report that the connection is back.")
	online.add_action("Set Online", _go_online, true)
	var background := add_step("background", "Go to the background and back", "Report a suspended app, then bring it back to the foreground.")
	background.add_action("Background, then foreground", _background, true)


func cleanup() -> void:
	if Playground.platform_ready:
		HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online)
		EOS.Platform.PlatformInterface.set_application_status(EOS.Platform.ApplicationStatus.Foreground)


func _read() -> void:
	#region read
	var network := HPlatform.get_network_status()
	var application := EOS.Platform.PlatformInterface.get_application_status()
	#endregion
	_show(network, application)
	done("read", "Network is %s, app is in the %s." % [EOS.Platform.NetworkStatus.find_key(network), EOS.Platform.ApplicationStatus.find_key(application)])


func _go_offline() -> void:
	#region offline
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Offline)
	#endregion
	var result := HPlatform.last_result
	record("set_network_status", result, "Offline")
	_refresh()
	if ok(result):
		done("offline", "The platform is offline. Backend calls wait for the network until you go back online.")
	else:
		failed("offline", result)


func _go_online() -> void:
	#region online
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online)
	#endregion
	var result := HPlatform.last_result
	record("set_network_status", result, "Online")
	_refresh()
	if ok(result):
		done("online", "Back online.")
	else:
		failed("online", result)


func _background() -> void:
	#region background
	var suspended := EOS.Platform.PlatformInterface.set_application_status(EOS.Platform.ApplicationStatus.BackgroundSuspended)
	await get_tree().create_timer(1.0).timeout
	var resumed := EOS.Platform.PlatformInterface.set_application_status(EOS.Platform.ApplicationStatus.Foreground)
	#endregion
	record("set_application_status", suspended, "BackgroundSuspended")
	record("set_application_status", resumed, "Foreground")
	_refresh()
	if ok(suspended) and ok(resumed):
		done("background", "Suspended for a second, then back in the foreground.")
	else:
		failed("background", resumed if ok(suspended) else suspended)


func _refresh() -> void:
	_show(HPlatform.get_network_status(), EOS.Platform.PlatformInterface.get_application_status())


func _show(network: int, application: int) -> void:
	_status_table.clear()
	_status_table.add_row(["Network", EOS.Platform.NetworkStatus.find_key(network)])
	_status_table.add_row(["Application", EOS.Platform.ApplicationStatus.find_key(application)])
