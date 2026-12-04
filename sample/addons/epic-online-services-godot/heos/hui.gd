## Autoload for the Epic social overlay: opens and hides the friends list, reports when the overlay opens or closes, and sets the key that toggles it and where its notifications appear. The overlay runs on Windows with the Epic Games Launcher; opening the friends list needs an Epic account login.
extends Node

#region Signals

## Emitted when the overlay opens or closes. While [param exclusive_input] is [code]true[/code] the overlay takes all input, so pause the game's input
signal overlay_visibility_changed(visible: bool, exclusive_input: bool)

#endregion


#region Public vars

## Read-only. Result of the last call on HUI that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars

var _overlay_visible := false
var _exclusive_input := false

var _log := HLog.logger("HUI")

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.ui_interface_display_settings_updated.connect(_on_ui_interface_display_settings_updated)

#endregion


#region Public methods

## Opens the friends list in the overlay. Returns [code]true[/code] when it worked.[br]
## Needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func show_friends_async() -> bool:
	var operation := "HUI.show_friends_async"
	if not HAuth.has_epic_account():
		return _report(operation, EOS.Result.InvalidUser)
	var ret: Dictionary = await EOS.UI.UIInterface.show_friends(EOS.UI.ShowFriendsOptions.new()).completed
	return _report(operation, ret.result_code)


## Hides the friends list in the overlay. Returns [code]true[/code] when it worked.[br]
## Needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func hide_friends_async() -> bool:
	var operation := "HUI.hide_friends_async"
	if not HAuth.has_epic_account():
		return _report(operation, EOS.Result.InvalidUser)
	var ret: Dictionary = await EOS.UI.UIInterface.hide_friends(EOS.UI.HideFriendsOptions.new()).completed
	return _report(operation, ret.result_code)


## Returns [code]true[/code] when the friends list is open in the overlay. Without an Epic account login it returns [code]false[/code] and fails with [code]EOS.Result.InvalidUser[/code]
func is_friends_visible() -> bool:
	if not HAuth.has_epic_account():
		_report("HUI.is_friends_visible", EOS.Result.InvalidUser)
		return false
	_report("HUI.is_friends_visible", EOS.Result.Success)
	return EOS.UI.UIInterface.get_friends_visible(EOS.UI.GetFriendsVisibleOptions.new())


## Returns [code]true[/code] while the overlay is open, as last reported by [signal overlay_visibility_changed]
func is_overlay_visible() -> bool:
	return _overlay_visible


## Returns [code]true[/code] while the open overlay takes all input, as last reported by [signal overlay_visibility_changed]
func is_exclusive_input() -> bool:
	return _exclusive_input


## Returns the key combination that toggles the friends overlay: an [enum EOS.UI.KeyCombination] key, combined with modifiers such as [code]EOS.UI.KeyCombination.Shift[/code]. Returns [code]EOS.UI.KeyCombination.None[/code] when the platform is not set up
func get_toggle_friends_key() -> EOS.UI.KeyCombination:
	if not _check_platform("HUI.get_toggle_friends_key"):
		return EOS.UI.KeyCombination.None
	return EOS.UI.UIInterface.get_toggle_friends_key()


## Sets the key combination that toggles the friends overlay, like [code]EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3[/code]. Returns [code]true[/code] when it worked. A combination the overlay can't use fails with [code]EOS.Result.InvalidParameters[/code]
func set_toggle_friends_key(key_combination: EOS.UI.KeyCombination) -> bool:
	var operation := "HUI.set_toggle_friends_key"
	if not _check_platform(operation):
		return false
	var opts := EOS.UI.SetToggleFriendsKeyOptions.new()
	opts.key_combination = key_combination
	return _report(operation, EOS.UI.UIInterface.set_toggle_friends_key(opts))


## Returns the corner where overlay notifications appear. Returns [code]EOS.UI.NotificationLocation.TopLeft[/code] when the platform is not set up
func get_notification_location() -> EOS.UI.NotificationLocation:
	if not _check_platform("HUI.get_notification_location"):
		return EOS.UI.NotificationLocation.TopLeft
	return EOS.UI.UIInterface.get_notification_location_preference()


## Sets the corner where overlay notifications appear. Returns [code]true[/code] when it worked
func set_notification_location(location: EOS.UI.NotificationLocation) -> bool:
	var operation := "HUI.set_notification_location"
	if not _check_platform(operation):
		return false
	var opts := EOS.UI.SetDisplayPreferenceOptions.new()
	opts.notification_location = location
	return _report(operation, EOS.UI.UIInterface.set_display_preference(opts))

#endregion


#region Private methods

func _check_platform(operation: String) -> bool:
	if HPlatform.is_ready():
		return _report(operation, EOS.Result.Success)
	return _report(operation, EOS.Result.NotConfigured)


func _report(operation: String, result_code: EOS.Result) -> bool:
	if result_code != EOS.Result.Success:
		_log.error("%s failed: result_code=%s" % [operation, EOS.result_str(result_code)])
	return HUtil._report_result(self, operation, result_code)


func _on_ui_interface_display_settings_updated(data: Dictionary) -> void:
	_overlay_visible = data.get("is_visible", false)
	_exclusive_input = data.get("is_exclusive_input", false)
	overlay_visibility_changed.emit(_overlay_visible, _exclusive_input)

#endregion
