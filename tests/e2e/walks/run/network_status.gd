extends "../../walk.gd"

const TITLE: String = "Handle going offline: the status is read, set to offline and back, and the app goes to the background and returns"
const MISSION: String = "network_status"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HPlatform.get_network_status", "HPlatform.set_network_status", "EOS.Platform.PlatformInterface.set_application_status", "EOS.Platform.PlatformInterface.get_application_status"]
const SIGN_IN: bool = false


func player() -> void:
	when("the player opens Handle going offline without signing in and presses Read status")
	if not await open_mission(MISSION) or not await press("read", "Read status"):
		return
	await then_step_done("the step shows the network and app state", "read", 5.0)
	then_step_says("the platform is online and in the foreground", "read", "Network is Online, app is in the Foreground")
	then_equal("the table has the two rows", table_rows("read"), 2)

	when("the player presses Set Offline")
	if not await press("offline", "Set Offline"):
		return
	await then_step_done("the step says the platform is offline", "offline", 5.0)
	then("the table shows the network as offline", "Network | Offline" in table_text("read"), table_text("read"))
	then_equal("the platform reports offline", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Offline)

	when("the player presses Set Online")
	if not await press("online", "Set Online"):
		return
	await then_step_done("the step says the platform is back online", "online", 5.0)
	then("the table shows the network as online", "Network | Online" in table_text("read"), table_text("read"))

	when("the player presses Background, then foreground")
	if not await press("background", "Background, then foreground"):
		return
	await then_step_done("the step says the app was suspended for a second and is back", "background", 10.0)
	then("the table shows the app in the foreground", "Application | Foreground" in table_text("read"), table_text("read"))
	await then_complete()

	when("the player presses Start over while the platform is online")
	if not await start_over():
		return
	then_equal("the first step is open again", step_state("read"), STEP_ACTIVE)
