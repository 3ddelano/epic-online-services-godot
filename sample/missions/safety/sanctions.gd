extends Mission

var _sanctions: Array[Dictionary] = []
var _table: DataTable
var _reason: OptionButton
var _reference: LineEdit
var _reasons: Array[int] = []


func lead() -> String:
	return "Sanctions are the bans and restrictions your moderators place on a player. Your game reads them at sign-in and decides what the player may do."


func how_it_works() -> String:
	return "Moderators place sanctions in the Developer Portal (Game Services > Player Moderation > Sanctions) or from your backend. Each one has an [b]action[/b], a string you define such as [code]BAN_MATCHMAKING[/code], plus when it was placed and when it expires.\n\n[b]query_active_player_sanctions[/b] downloads the active ones for a player; [b]copy_player_sanction_by_index[/b] reads them from the cache. A sanctioned player can appeal with [b]create_player_sanction_appeal[/b], quoting the sanction's reference id.\n\nTo see a row in the table, add a sanction for this player in the portal and query again."


func docs() -> Array:
	return [
		["Sanctions interface", "https://dev.epicgames.com/docs/game-services/sanctions-interface"],
		["EOS_Sanctions_QueryActivePlayerSanctions", "https://dev.epicgames.com/docs/api-ref/functions/eos-sanctions-query-active-player-sanctions"],
	]


func build() -> void:
	var query := add_step("query", "Look up your sanctions", "Ask EOS which sanctions are active for you.")
	_table = table(["Action", "Placed", "Expires"], "No active sanctions.")
	query.add_body(_table)
	query.add_action("Query sanctions", _query, true)
	query.repeatable = true
	var appeal := add_step("appeal", "Appeal one", "Players appeal with the reference id of a sanction.")
	_reference = text_input("Reference id of the sanction")
	appeal.add_body(field("Reference id", _reference))
	_reason = OptionButton.new()
	_reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for reason_name in EOS.Sanctions.SanctionAppealReason:
		var value: int = EOS.Sanctions.SanctionAppealReason[reason_name]
		if value != EOS.Sanctions.SanctionAppealReason.Invalid:
			_reason.add_item(reason_name.capitalize())
			_reasons.append(value)
	appeal.add_body(field("Reason", _reason))
	appeal.add_action("Send appeal", _appeal, true)


func _query() -> void:
	waiting("query", "Querying sanctions…")
	#region query
	var opts := EOS.Sanctions.QueryActivePlayerSanctionsOptions.new()
	var ret: Dictionary = await track(EOS.Sanctions.SanctionsInterface.query_active_player_sanctions(opts), "query_active_player_sanctions").completed
	var sanctions: Array[Dictionary] = []
	if EOS.is_success(ret):
		var count := EOS.Sanctions.SanctionsInterface.get_player_sanction_count(EOS.Sanctions.GetPlayerSanctionCountOptions.new())
		for i in count:
			var copy_opts := EOS.Sanctions.CopyPlayerSanctionByIndexOptions.new()
			copy_opts.sanction_index = i
			var copy_ret := EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index(copy_opts)
			if EOS.is_success(copy_ret):
				sanctions.append(copy_ret.sanction)
	#endregion
	if not ok(ret):
		failed("query", ret)
		return
	_sanctions = sanctions
	_table.clear()
	for s in _sanctions:
		var expires := "Never" if s.time_expires == 0 else Time.get_datetime_string_from_unix_time(s.time_expires, true)
		_table.add_row([s.action, Time.get_datetime_string_from_unix_time(s.time_placed, true), expires])
	if _sanctions.is_empty():
		done("query", "No active sanctions. Add one for this player in the Developer Portal to see it here.")
		skip("appeal", "Nothing to appeal: you have no active sanctions.")
	else:
		done("query", "%d active sanction%s." % [_sanctions.size(), "" if _sanctions.size() == 1 else "s"])
		_reference.text = _sanctions[0].reference_id


func _appeal() -> void:
	var reference := _reference.text.strip_edges()
	if reference == "":
		failed("appeal", "Enter the reference id of a sanction.")
		return
	waiting("appeal", "Sending the appeal…")
	#region appeal
	var opts := EOS.Sanctions.CreatePlayerSanctionAppealOptions.new()
	opts.reference_id = reference
	opts.reason = _reasons[_reason.selected]
	var ret: Dictionary = await track(EOS.Sanctions.SanctionsInterface.create_player_sanction_appeal(opts), "create_player_sanction_appeal").completed
	#endregion
	if ok(ret):
		done("appeal", "Appeal sent. Your moderators see it next to the sanction in the portal.")
	else:
		failed("appeal", ret)
