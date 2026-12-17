extends "../../scenario.gd"

const TITLE := "Where the Epic overlay does not run, a player with an Epic account cannot open the friends list: the calls fail with NotConfigured"
const PLAYERS := {"player": "epic"}
const PLATFORMS := ["linux", "macos"]
const COVERS := ["HUI.get_toggle_friends_key", "HUI.set_toggle_friends_key", "HUI.get_notification_location", "HUI.set_notification_location", "HUI.is_overlay_visible", "HUI.is_exclusive_input", "HUI.is_friends_visible", "HUI.show_friends_async", "HUI.hide_friends_async"]


func player() -> void:
	var events := {"count": 0}
	HUI.overlay_visibility_changed.connect(func(_visible: bool, _exclusive_input: bool) -> void: events.count += 1)
	given("the player has an Epic account, on a platform without the overlay")
	then("the overlay is not open and takes no input", not HUI.is_overlay_visible() and not HUI.is_exclusive_input())

	when("the player reads the overlay settings")
	var key: EOS.UI.KeyCombination = HUI.get_toggle_friends_key()
	then_quiet("get_toggle_friends_key returns no key", key == EOS.UI.KeyCombination.None, HUI, EOS.Result.Success)
	var location: EOS.UI.NotificationLocation = HUI.get_notification_location()
	then_quiet("get_notification_location returns a corner", location in EOS.UI.NotificationLocation.values(), HUI, EOS.Result.Success)
	var visible: bool = HUI.is_friends_visible()
	then_quiet("is_friends_visible returns false", not visible, HUI, EOS.Result.Success)

	when("the player changes the overlay settings")
	then_failed("set_toggle_friends_key fails with NotConfigured", not HUI.set_toggle_friends_key(EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3), HUI, "HUI.set_toggle_friends_key", EOS.Result.NotConfigured)
	then_failed("set_notification_location fails with NotConfigured", not HUI.set_notification_location(EOS.UI.NotificationLocation.BottomRight), HUI, "HUI.set_notification_location", EOS.Result.NotConfigured)
	then("the settings are unchanged", HUI.get_toggle_friends_key() == key and HUI.get_notification_location() == location)

	when("the player opens and hides the friends list")
	then_failed("show_friends_async fails with NotConfigured", not await HUI.show_friends_async(), HUI, "HUI.show_friends_async", EOS.Result.NotConfigured)
	then_failed("hide_friends_async fails with NotConfigured", not await HUI.hide_friends_async(), HUI, "HUI.hide_friends_async", EOS.Result.NotConfigured)
	then("the overlay stays closed and overlay_visibility_changed was never emitted", not HUI.is_overlay_visible() and not HUI.is_friends_visible() and events.count == 0)
