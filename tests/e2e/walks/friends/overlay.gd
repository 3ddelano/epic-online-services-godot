extends "../../walk.gd"

const TITLE: String = "Open the overlay: the shortcut is read, and away from Windows the page skips the overlay steps and says why"
const MISSION: String = "overlay"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.UI.UIInterface.get_toggle_friends_key", "EOS.UI.UIInterface.set_display_preference"]


func player() -> void:
	when("the player opens Open the overlay")
	if not await open_mission(MISSION):
		return
	then("a banner says where the overlay runs", "The Epic overlay only runs on Windows" in banner_text(), banner_text())
	await then_step_skipped("the step that opens the friends overlay is skipped", "show_friends", 5.0)
	if OS.get_name() == "Windows":
		then_step_says("it says the overlay needs an Epic account", "show_friends", "needs an Epic account")
	else:
		then_step_says("it says the overlay only runs on Windows and names this platform", "show_friends", "only runs on Windows, so there is nothing to open on %s" % OS.get_name())
	then_equal("the visibility step is skipped too", step_state("visibility"), STEP_SKIPPED)

	when("the player presses Read shortcut")
	if not await press("toggle_key", "Read shortcut"):
		return
	await then_step_done("the step shows the shortcut, or says none is set", "toggle_key", 5.0)
	then("it says one or the other", step_detail("toggle_key").begins_with("Shortcut: ") or "No shortcut set" in step_detail("toggle_key"), step_detail("toggle_key"))

	when("the player picks the top left corner and presses Apply")
	if not await choose("notifications", "Corner", "TopLeft") or not await press("notifications", "Apply"):
		return
	var applied: int = await settled("notifications", 5.0)
	if applied == STEP_DONE:
		then_step_says("the step says where notifications appear now", "notifications", "Notifications now appear TopLeft")
		await then_complete()
	elif OS.get_name() != "Windows":
		then_equal("the step is skipped", applied, STEP_SKIPPED)
		then_step_says("it says there are no notifications to place on this platform", "notifications", "the Epic overlay only runs on Windows")
		await then_complete()
	else:
		then_step_says("the step says the overlay must be enabled and the launcher installed", "notifications", "Check that the overlay is enabled")
