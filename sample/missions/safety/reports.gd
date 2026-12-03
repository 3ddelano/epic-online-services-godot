extends Mission

var _category: OptionButton
var _message: LineEdit
var _context: LineEdit
var _categories: Array[int] = []


func lead() -> String:
	return "Let players report each other for cheating or abuse. Reports land in the Developer Portal, where your moderators review them and can place sanctions."


func how_it_works() -> String:
	return "[b]send_player_behavior_report[/b] files a report from the signed-in player about another product user. You pick a category, add a short message from the player and, if you want, a context string your game fills in (a match id, a chat log reference). The player never sees the result; it shows up for your team under Game Services > Player Moderation in the Developer Portal.\n\nPlayers can only report someone else, so this mission reports the second player."


func docs() -> Array:
	return [
		["Reports interface", "https://dev.epicgames.com/docs/game-services/reports-interface"],
		["EOS_Reports_SendPlayerBehaviorReport", "https://dev.epicgames.com/docs/api-ref/functions/eos-reports-send-player-behavior-report"],
	]


func banners() -> Array:
	if not PlayerLink.is_partner_online():
		return [["BannerInfo", "You need someone to report. Open Player 2 from the top bar; the report is filed against that player."]]
	return []


func build() -> void:
	var write := add_step("write", "Write the report", "Choose why you are reporting %s." % partner_name())
	_category = OptionButton.new()
	_category.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for category_name in EOS.Reports.PlayerReportsCategory:
		var value: int = EOS.Reports.PlayerReportsCategory[category_name]
		if value != EOS.Reports.PlayerReportsCategory.Invalid:
			_category.add_item(category_name.capitalize())
			_categories.append(value)
	write.add_body(field("Category", _category))
	_message = text_input("What happened, in the player's words", "Kept shooting through walls")
	write.add_body(field("Message", _message))
	_context = text_input("Optional data from your game", "{\"match\": \"playground\"}")
	write.add_body(field("Context", _context))
	write.add_action("Looks good", func(): done("write", "%s report ready." % _category.get_item_text(_category.selected)), true)
	write.repeatable = true
	var send := add_step("send", "Send it", "File the report against the second player.")
	send.add_action("Send report", _send, true)
	send.repeatable = true


func _send() -> void:
	var target := partner_user_id()
	if target == "":
		failed("send", "Open Player 2 and let it sign in first. A player cannot report themselves.")
		return
	waiting("send", "Sending the report…")
	#region send
	var opts := EOS.Reports.SendPlayerBehaviorReportOptions.new()
	opts.reported_user_id = target
	opts.category = _categories[_category.selected]
	opts.message = _message.text.strip_edges()
	opts.context = _context.text.strip_edges()
	var ret: Dictionary = await track(EOS.Reports.ReportsInterface.send_player_behavior_report(opts), "send_player_behavior_report").completed
	#endregion
	if ok(ret):
		done("send", "Report about %s sent. Find it in the Developer Portal under Player Moderation." % who(target))
	else:
		failed("send", ret)
