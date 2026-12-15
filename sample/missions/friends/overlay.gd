extends Mission

const LOCATIONS := ["TopLeft", "TopRight", "BottomLeft", "BottomRight"]

var _location: OptionButton


func lead() -> String:
	return "The Epic social overlay draws friends, invites and notifications on top of your game, so players can manage them without leaving it. Your game decides when it opens and where its notifications appear."


func how_it_works() -> String:
	return "The overlay is drawn by the Epic Games Launcher's overlay process, which hooks into the game's renderer on Windows. The [b]UI[/b] interface is how the game talks to it: open or hide the friends list, read or change the key that toggles it, and choose where notifications pop up.\n\nWhen the overlay opens or closes, the SDK raises [code]display_settings_updated[/code]. Pause input to your game while [code]is_exclusive_input[/code] is true.\n\nOn other platforms the calls still exist but return an error, because there is no overlay to talk to.\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HUI[/b] autoload wraps them: [b]HUI.show_friends_async[/b] and [b]hide_friends_async[/b] open and close the friends list, its [b]overlay_visibility_changed[/b] signal reports the overlay opening and closing, and [b]set_toggle_friends_key[/b] and [b]set_notification_location[/b] change the settings."


func docs() -> Array:
	return [
		["UI interface", "https://dev.epicgames.com/docs/epic-account-services/eos-ui-interface"],
		["Social overlay", "https://dev.epicgames.com/docs/epic-account-services/social-overlay-overview"],
	]


func build() -> void:
	var key := add_step("toggle_key", "Read the overlay shortcut", "Ask which key combination opens the friends overlay.")
	key.add_action("Read shortcut", _read_toggle_key, true)

	var show := add_step("show_friends", "Open the friends overlay", "Ask the overlay to show your friends list.")
	show.add_action("Show friends", _show_friends, true)

	var visible := add_step("visibility", "Notice it opening and closing", "Close the overlay with its shortcut. The SDK tells you each time it changes.")
	visible.add_action("Check visibility", _check_visible, true)

	var where := add_step("notifications", "Move the notifications", "Choose the corner where overlay notifications appear.")
	_location = option_input(LOCATIONS, LOCATIONS.find("BottomRight"))
	where.add_body(field("Corner", _location))
	where.add_action("Apply", _set_location, true)

	IEOS.ui_interface_display_settings_updated.connect(_on_display_settings_updated)


func on_start() -> void:
	if OS.get_name() != "Windows":
		var reason := "The Epic overlay only runs on Windows, so there is nothing to open on %s. The code still shows how it works." % OS.get_name()
		skip("show_friends", reason)
		skip("visibility", reason)
	elif not HAuth.has_epic_account():
		skip("show_friends", "The friends overlay needs an Epic account. Sign in with the Dev Auth Tool or Account Portal.")
		skip("visibility", "The friends overlay needs an Epic account.")


func _read_toggle_key() -> void:
	#region toggle_key
	var key := EOS.UI.UIInterface.get_toggle_friends_key(EOS.UI.GetToggleFriendsKeyOptions.new())
	var names: PackedStringArray = []
	for modifier in ["Shift", "Control_", "Alt", "Meta"]:
		if key & EOS.UI.KeyCombination[modifier]:
			names.append(modifier.trim_suffix("_"))
	var key_type: int = key & EOS.UI.KeyCombination.KeyTypeMask
	if key_type != 0:
		names.append(str(EOS.UI.KeyCombination.find_key(key_type)))
	#endregion
	Activity.note("get_toggle_friends_key", " + ".join(names))
	if names.is_empty():
		done("toggle_key", "No shortcut set (the overlay is not configured here).")
	else:
		done("toggle_key", "Shortcut: %s" % " + ".join(names))


func _show_friends() -> void:
	waiting("show_friends", "Opening the overlay…")
	#region show_friends
	var opts := EOS.UI.ShowFriendsOptions.new()
	var ret: Dictionary = await track(EOS.UI.UIInterface.show_friends(opts), "show_friends").completed
	#endregion
	if ok(ret):
		done("show_friends", "The friends overlay is open.")
	else:
		failed("show_friends", "%s. Check that the overlay is enabled for your product and the Epic Games Launcher is installed." % result_text(ret))


func _check_visible() -> void:
	#region visibility
	var visible := EOS.UI.UIInterface.get_friends_visible(EOS.UI.GetFriendsVisibleOptions.new())
	#endregion
	Activity.note("get_friends_visible", str(visible))
	if not visible:
		done("visibility", "The overlay is closed.")
	else:
		waiting("visibility", "The overlay is open. Close it with its shortcut.")


func _on_display_settings_updated(data: Dictionary) -> void:
	#region visibility
	var is_open: bool = data.get("is_visible", false)
	var exclusive: bool = data.get("is_exclusive_input", false)
	#endregion
	if not is_open and step("visibility").state == StepRow.State.WAITING:
		done("visibility", "The overlay closed and the SDK told the game.")
	elif is_open:
		toast("Overlay opened%s" % (" (exclusive input)" if exclusive else ""))


func _set_location() -> void:
	var corner: String = LOCATIONS[_location.selected]
	#region notifications
	var opts := EOS.UI.SetDisplayPreferenceOptions.new()
	opts.notification_location = EOS.UI.NotificationLocation[corner]
	var result := EOS.UI.UIInterface.set_display_preference(opts)
	var current := EOS.UI.UIInterface.get_notification_location_preference()
	#endregion
	record("set_display_preference", result, corner)
	if ok(result):
		done("notifications", "Notifications now appear %s." % str(EOS.UI.NotificationLocation.find_key(current)))
	elif OS.get_name() != "Windows":
		skip("notifications", "set_display_preference returned %s: the Epic overlay only runs on Windows, so there are no notifications to place on %s. On Windows this moves them." % [result_text(result), OS.get_name()])
	else:
		failed("notifications", "%s. Check that the overlay is enabled for your product and the Epic Games Launcher is installed." % result_text(result))
