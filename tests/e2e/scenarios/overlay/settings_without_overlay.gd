extends "../../scenario.gd"

const TITLE := "Where the Epic overlay does not run, its settings fail with NotConfigured and the friends list still needs an Epic account"
const PLAYERS := {"player": "device"}
const PLATFORMS := ["linux", "macos"]
const COVERS := ["HUI.get_toggle_friends_key", "HUI.set_toggle_friends_key", "HUI.get_notification_location", "HUI.set_notification_location", "HUI.is_overlay_visible", "HUI.is_exclusive_input", "HUI.is_friends_visible", "HUI.show_friends_async", "HUI.hide_friends_async"]


func player() -> void:
	var events := {"visibility": 0}
	HUI.overlay_visibility_changed.connect(func(_visible: bool, _exclusive: bool) -> void: events.visibility += 1)

	given("the overlay runs only on Windows")
	then("is_overlay_visible and is_exclusive_input are false", not HUI.is_overlay_visible() and not HUI.is_exclusive_input())

	when("the game sets the key that toggles the friends list")
	var key: int = EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3
	then_failed("set_toggle_friends_key fails with NotConfigured", not HUI.set_toggle_friends_key(key), HUI, "HUI.set_toggle_friends_key", EOS.Result.NotConfigured)
	then_quiet("get_toggle_friends_key returns None without a failure", HUI.get_toggle_friends_key() == EOS.UI.KeyCombination.None, HUI, EOS.Result.Success)

	when("the game moves the overlay's notifications to the bottom right")
	then_failed("set_notification_location fails with NotConfigured", not HUI.set_notification_location(EOS.UI.NotificationLocation.BottomRight), HUI, "HUI.set_notification_location", EOS.Result.NotConfigured)
	then_quiet("get_notification_location returns a corner without a failure", HUI.get_notification_location() in EOS.UI.NotificationLocation.values(), HUI, EOS.Result.Success)

	when("a Device ID player uses the friends list")
	then_failed("show_friends_async fails with InvalidUser", not await HUI.show_friends_async(), HUI, "HUI.show_friends_async", EOS.Result.InvalidUser)
	then_failed("hide_friends_async fails with InvalidUser", not await HUI.hide_friends_async(), HUI, "HUI.hide_friends_async", EOS.Result.InvalidUser)
	then_failed("is_friends_visible returns false with InvalidUser", not HUI.is_friends_visible(), HUI, "HUI.is_friends_visible", EOS.Result.InvalidUser)
	then_equal("overlay_visibility_changed was never emitted", events.visibility, 0)
