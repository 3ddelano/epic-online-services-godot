## Autoload that sets the local user's presence (status, rich text and custom data) and reads the presence of their friends. Needs an Epic account login.
extends Node

#region Signals

## Emitted when the presence of the local user or one of their friends changes. Call [method get_presence_async] to read it.[br]
## It is emitted only while a user with an Epic account is logged in, so a change EOS reports during or after a logout, when the presence can no longer be read, is dropped
signal presence_changed(epic_account_id: String)

## Emitted when the local player clicks Join on a friend in the Epic social overlay, for a friend whose presence has join info set with [method set_join_info_async].[br]
## [param join_info] is the friend's join info, which the game uses to join them. [param epic_account_id] is the friend's Epic account id.[br]
## Joining a friend's lobby or session from the overlay emits [signal HLobbies.join_requested] or [signal HSessions.join_requested] instead.
signal join_game_requested(join_info: String, epic_account_id: String)

#endregion


#region Public vars

## Read-only. Result of the last call on HPresence that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars

var _log := HLog.logger("HPresence")

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.presence_interface_on_presence_changed.connect(_on_presence_interface_on_presence_changed)
	IEOS.presence_interface_join_game_accepted.connect(_on_presence_interface_join_game_accepted)

#endregion


#region Public methods

## Sets the local user's online [param status] and [param rich_text] in one request, and adds or replaces the custom [param data] like [method set_data_async]. Returns [code]true[/code] when it worked.[br]
## An empty [param rich_text] clears the rich text. Data keys not in [param data] keep their values.[br]
## Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func set_presence_async(status: EOS.Presence.Status, rich_text: String, data: Dictionary = {}) -> bool:
	if not HUtil._check_ready(self, "HPresence.set_presence_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var records := _records(data)
	var change := func(modification: EOSGPresenceModification) -> int:
		var status_opts := EOS.Presence.PresenceModificationSetStatusOptions.new()
		status_opts.status = status
		var result: int = modification.set_status(status_opts)
		if result != EOS.Result.Success:
			return result
		var text_opts := EOS.Presence.PresenceModificationSetRawRichTextOptions.new()
		text_opts.rich_text = rich_text
		result = modification.set_raw_rich_text(text_opts)
		if result != EOS.Result.Success or records.is_empty():
			return result
		var data_opts := EOS.Presence.PresenceModificationSetDataOptions.new()
		data_opts.records = records
		return modification.set_data(data_opts)
	return HUtil._report_result(self, "HPresence.set_presence_async", await _modify_async(change))


## Sets the local user's online status, which their friends see. Returns [code]true[/code] when it worked.[br]
## Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func set_status_async(status: EOS.Presence.Status) -> bool:
	if not HUtil._check_ready(self, "HPresence.set_status_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var change := func(modification: EOSGPresenceModification) -> int:
		var opts := EOS.Presence.PresenceModificationSetStatusOptions.new()
		opts.status = status
		return modification.set_status(opts)
	return HUtil._report_result(self, "HPresence.set_status_async", await _modify_async(change))


## Sets the local user's rich text, a short line like [code]"Racing in Margao"[/code] that their friends see. Returns [code]true[/code] when it worked.[br]
## Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func set_rich_text_async(text: String) -> bool:
	if not HUtil._check_ready(self, "HPresence.set_rich_text_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var change := func(modification: EOSGPresenceModification) -> int:
		var opts := EOS.Presence.PresenceModificationSetRawRichTextOptions.new()
		opts.rich_text = text
		return modification.set_raw_rich_text(opts)
	return HUtil._report_result(self, "HPresence.set_rich_text_async", await _modify_async(change))


## Adds or replaces custom key-value data in the local user's presence. Keys and values are stored as [String]s, other values are converted with [method @GlobalScope.str]. Keys not in [param data] keep their values. An empty [param data] changes nothing and returns [code]true[/code]. Returns [code]true[/code] when it worked.[br]
## Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func set_data_async(data: Dictionary) -> bool:
	if not HUtil._check_ready(self, "HPresence.set_data_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	if data.is_empty():
		return HUtil._report_result(self, "HPresence.set_data_async", EOS.Result.Success)
	var records := _records(data)
	var change := func(modification: EOSGPresenceModification) -> int:
		var opts := EOS.Presence.PresenceModificationSetDataOptions.new()
		opts.records = records
		return modification.set_data(opts)
	return HUtil._report_result(self, "HPresence.set_data_async", await _modify_async(change))


## Removes the custom data [param keys] from the local user's presence. An empty [param keys] changes nothing and returns [code]true[/code]. Returns [code]true[/code] when it worked.[br]
## Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func remove_data_async(keys: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, "HPresence.remove_data_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	if keys.is_empty():
		return HUtil._report_result(self, "HPresence.remove_data_async", EOS.Result.Success)
	var change := func(modification: EOSGPresenceModification) -> int:
		var opts := EOS.Presence.PresenceModificationDeleteDataOptions.new()
		opts.records = keys
		return modification.delete_data(opts)
	return HUtil._report_result(self, "HPresence.remove_data_async", await _modify_async(change))


## Sets the join info in the local user's presence: a string the game defines and uses to join them, like a server address or a lobby id. Friends then get a Join button in the Epic social overlay, and clicking it emits [signal join_game_requested] in their game. An empty [param join_info] removes the join info, and with it the Join button. Returns [code]true[/code] when it worked.[br]
## The overlay shows a Join button for only one of: a lobby with presence ([member HLobbies.presence_enabled]), a session with presence, or join info. Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func set_join_info_async(join_info: String) -> bool:
	if not HUtil._check_ready(self, "HPresence.set_join_info_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var change := func(modification: EOSGPresenceModification) -> int:
		if join_info.is_empty():
			var delete_opts := EOS.Presence.PresenceModificationDeleteDataOptions.new()
			delete_opts.records = [HPresenceInfo.JOIN_INFO_KEY]
			return modification.delete_data(delete_opts)
		var opts := EOS.Presence.PresenceModificationSetJoinInfoOptions.new()
		opts.join_info = join_info
		return modification.set_join_info(opts)
	return HUtil._report_result(self, "HPresence.set_join_info_async", await _modify_async(change))


## Returns the presence of the user with [param epic_account_id], or [code]null[/code] on failure. Pass [member HAuth.epic_account_id] for the local user.[br]
## Presence is shared between friends only, so reading a user who is not a friend fails. Presence needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]. An id that isn't an Epic account id fails with [code]EOS.Result.InvalidParameters[/code]. A product user id has the same form, so EOS gets it and fails with [code]EOS.Result.NotFound[/code]
func get_presence_async(epic_account_id: String) -> HPresenceInfo:
	var operation := "HPresence.get_presence_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT) or not HUtil._check_epic_account_ids(self, operation, PackedStringArray([epic_account_id])):
		return null
	var query_opts := EOS.Presence.QueryPresenceOptions.new()
	query_opts.target_user_id = epic_account_id
	var ret: Dictionary = await EOS.Presence.PresenceInterface.query_presence(query_opts).completed
	if not HUtil._report_result(self, operation, ret.result_code):
		return null
	var copy_opts := EOS.Presence.CopyPresenceOptions.new()
	copy_opts.target_user_id = epic_account_id
	var copy_ret: Dictionary = EOS.Presence.PresenceInterface.copy_presence(copy_opts)
	if not HUtil._report_result(self, operation, copy_ret.result_code):
		return null
	return HPresenceInfo.from_presence(copy_ret.presence)

#endregion


#region Private methods

func _modify_async(change: Callable) -> EOS.Result:
	var create_ret: Dictionary = EOS.Presence.PresenceInterface.create_presence_modification(EOS.Presence.CreatePresenceModificationOptions.new())
	if not EOS.is_success(create_ret):
		return create_ret.result_code
	var modification: EOSGPresenceModification = create_ret.presence_modification
	var change_result: int = change.call(modification)
	if change_result != EOS.Result.Success:
		return change_result as EOS.Result
	var opts := EOS.Presence.SetPresenceOptions.new()
	opts.presence_modification = modification
	var ret: Dictionary = await EOS.Presence.PresenceInterface.set_presence(opts).completed
	return ret.result_code


func _records(data: Dictionary) -> Dictionary:
	var records := {}
	for key: Variant in data:
		records[str(key)] = str(data[key])
	return records


func _on_presence_interface_join_game_accepted(data: Dictionary) -> void:
	_log.debug("Join game accepted from the overlay")
	join_game_requested.emit(data.get("join_info", ""), data.get("target_user_id", ""))
	HUtil._acknowledge_ui_event(data.get("ui_event_id", 0), EOS.Result.Success)


func _on_presence_interface_on_presence_changed(data: Dictionary) -> void:
	if not HUtil._has_epic_account():
		_log.debug("Presence changed while no Epic account is logged in, not emitting presence_changed")
		return
	presence_changed.emit(data.get("presence_user_id", ""))

#endregion
