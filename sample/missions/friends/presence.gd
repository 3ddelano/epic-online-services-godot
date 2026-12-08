extends Mission

const STATUSES := ["Online", "Away", "ExtendedAway", "DoNotDisturb", "Offline"]
const MAX_TEXT_LENGTH := 255
const _NO_EPIC_ACCOUNT := "Signed in without an Epic account. Presence needs an Epic account (Dev Auth Tool or Account Portal)."

var _status: OptionButton
var _rich_text: LineEdit
var _join_info: LineEdit


func lead() -> String:
	return "Presence is what your friends see next to your name: online or away, a line like \"Racing in Margao\", and optional join info that lets them jump into your game."


func how_it_works() -> String:
	return "You never write presence directly. You create a [b]presence modification[/b], set the parts you want to change on it (status, rich text, join info, custom key/value data), then hand it to [b]set_presence[/b]. Anything you did not set stays as it was.\n\nReading works like the rest of the SDK: [b]query_presence[/b] fetches a user's presence, [b]copy_presence[/b] reads it from the cache. Presence is shared with friends only, so querying someone who is not your friend fails.\n\nEvery change to a presence you can see raises [code]presence_changed[/code].\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HPresence[/b] autoload does each step in one call: [b]HPresence.set_status_async[/b], [b]set_rich_text_async[/b] and [b]set_data_async[/b] publish a change, [b]get_presence_async[/b] reads a friend's presence, and its [b]presence_changed[/b] signal reports changes."


func docs() -> Array:
	return [
		["Presence interface", "https://dev.epicgames.com/docs/epic-account-services/eos-presence-interface"],
	]


func build() -> void:
	var set_step := add_step("set", "Set your presence", "Choose a status and a line of rich text, then publish them.")
	_status = option_input(STATUSES, 0)
	set_step.add_body(field("Status", _status))
	_rich_text = text_input("What are you doing?", "Exploring the EOS Playground")
	set_step.add_body(field("Rich text", _rich_text))
	_join_info = text_input("Optional", "lobby=playground")
	set_step.add_body(field("Join info", _join_info))
	set_step.add_action("Publish", _set_presence, true)
	set_step.repeatable = true

	var read := add_step("read", "Read it back", "Query your own presence and copy it from the cache.")
	read.add_action("Read presence", _read_own, true)
	read.repeatable = true

	var partner := add_step("partner", "Read Player 2's presence", "Presence is shared between friends. Try reading the player in the other window.", "read")
	partner.add_action("Read Player 2", _read_partner, true)
	partner.repeatable = true

	IEOS.presence_interface_on_presence_changed.connect(_on_presence_changed)


func on_start() -> void:
	if not HAuth.has_epic_account():
		for id in ["set", "read", "partner"]:
			skip(id, _NO_EPIC_ACCOUNT)


func _set_presence() -> void:
	waiting("set", "Publishing…")
	#region set
	var create := EOS.Presence.CreatePresenceModificationOptions.new()
	var modification: EOSGPresenceModification = EOS.Presence.PresenceInterface.create_presence_modification(create).presence_modification
	var status_opts := EOS.Presence.PresenceModificationSetStatusOptions.new()
	status_opts.status = EOS.Presence.Status[STATUSES[_status.selected]]
	modification.set_status(status_opts)
	var text_opts := EOS.Presence.PresenceModificationSetRawRichTextOptions.new()
	text_opts.rich_text = _rich_text.text
	var text_result := modification.set_raw_rich_text(text_opts)
	var join_result := EOS.Result.Success
	if _join_info.text != "":
		var join_opts := EOS.Presence.PresenceModificationSetJoinInfoOptions.new()
		join_opts.join_info = _join_info.text
		join_result = modification.set_join_info(join_opts)
	#endregion
	if not ok(text_result):
		_reject("set_raw_rich_text", text_result, "Rich text", _rich_text.text)
		return
	if not ok(join_result):
		_reject("set_join_info", join_result, "Join info", _join_info.text)
		return
	#region set
	var opts := EOS.Presence.SetPresenceOptions.new()
	opts.presence_modification = modification
	var ret: Dictionary = await track(EOS.Presence.PresenceInterface.set_presence(opts), "set_presence").completed
	#endregion
	if ok(ret):
		done("set", "Published: %s" % _describe(STATUSES[_status.selected], _rich_text.text))
	else:
		failed("set", ret)


func _reject(call_name: String, result: int, what: String, text: String) -> void:
	record(call_name, result, "%d characters" % text.length())
	var hint := "%s can be at most %d characters and this is %d. Shorten it and publish again." % [what, MAX_TEXT_LENGTH, text.length()] if text.length() > MAX_TEXT_LENGTH else "Nothing was published."
	failed("set", "Failed: %s. %s" % [result_text(result), hint])


func _describe(status: String, rich_text: String) -> String:
	return "%s · \"%s\"" % [status, rich_text] if rich_text != "" else "%s · no rich text" % status


func _read_own() -> void:
	if not HAuth.has_epic_account():
		skip("read", _NO_EPIC_ACCOUNT)
		return
	waiting("read", "Querying presence…")
	var info := await _read(HAuth.epic_account_id)
	if info.has("error"):
		failed("read", info.error)
		return
	done("read", "%s%s" % [_describe(info.status, info.rich_text), " · join info set" if info.join_info != "" else ""])


func _read_partner() -> void:
	if not HAuth.has_epic_account():
		skip("partner", _NO_EPIC_ACCOUNT)
		return
	var partner_epic := PlayerLink.partner_epic_account_id()
	if partner_epic == "":
		failed("partner", "Add Player 2 with an Epic account (Dev Auth credential) first, then try again.")
		return
	waiting("partner", "Querying %s's presence…" % partner_name())
	var info := await _read(partner_epic)
	if info.has("error"):
		skip("partner", "Could not read %s's presence (%s). Presence is only visible between friends: add each other in the Epic Games Launcher and try again." % [partner_name(), info.error])
		return
	done("partner", "%s is %s" % [partner_name(), _describe(info.status, info.rich_text)])


func _read(target: String) -> Dictionary:
	#region read
	var query := EOS.Presence.QueryPresenceOptions.new()
	query.target_user_id = target
	var ret: Dictionary = await track(EOS.Presence.PresenceInterface.query_presence(query), "query_presence").completed
	var copy := EOS.Presence.CopyPresenceOptions.new()
	copy.target_user_id = target
	var presence = EOS.Presence.PresenceInterface.copy_presence(copy).get("presence")
	#endregion
	if not ok(ret):
		return {error = result_text(ret)}
	if not presence is Dictionary or presence.is_empty():
		return {error = "no presence cached"}
	#region read
	var join_opts := EOS.Presence.GetJoinInfoOptions.new()
	join_opts.target_user_id = target
	var join_info: String = EOS.Presence.PresenceInterface.get_join_info(join_opts).get("join_info", "")
	#endregion
	return {
		status = str(EOS.Presence.Status.find_key(int(presence.get("status", 0)))),
		rich_text = presence.get("rich_text", ""),
		join_info = join_info,
	}


func _on_presence_changed(data: Dictionary) -> void:
	if data.get("presence_user_id", "") == PlayerLink.partner_epic_account_id() and PlayerLink.partner_epic_account_id() != "":
		toast("%s changed their presence." % partner_name())
