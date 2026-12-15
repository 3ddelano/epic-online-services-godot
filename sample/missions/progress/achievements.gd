extends Mission

const FALLBACK_SECONDS := 10.0

var _definitions := {}
var _progress := {}
var _table: DataTable
var _pick: OptionButton
var _pending_id := ""


func lead() -> String:
	return "Achievements are set up in the Developer Portal. Some unlock on their own when a stat crosses a threshold, others your game unlocks directly. Here you load them, check your progress and unlock one."


func how_it_works() -> String:
	return "There are two lists: the [b]definitions[/b] (every achievement the product has, with names, icons and stat thresholds) and the [b]player achievements[/b] (this player's progress and unlock times). Both are queried into the SDK cache, then copied out one by one.\n\nA stat threshold is met when the stat reaches it: at or above it for SUM, MAX and LATEST stats, at or below it for MIN stats. The definitions don't say how a stat aggregates, so the table only lists each stat and its threshold.\n\nWhen an achievement unlocks, either from [b]unlock_achievements[/b] or because an ingested stat crossed its threshold, EOS sends [b]achievements_unlocked[/b] to every client signed in as that player. Show your unlock popup from that event, not from the call result, so stat-driven unlocks get one too."


func docs() -> Array:
	return [
		["Achievements interface", "https://dev.epicgames.com/docs/game-services/achievements"],
		["Set up achievements in the Developer Portal", "https://dev.epicgames.com/docs/dev-portal/game-services/achievements"],
	]


func build() -> void:
	var defs := add_step("definitions", "Load the definitions", "Fetch every achievement this product has.")
	_table = table(["Achievement", "Unlocks from", "You"], "Load the definitions to see the list.")
	defs.add_body(_table)
	defs.add_action("Load", _load_definitions, true)
	defs.repeatable = true

	var player := add_step("player", "Load your progress", "Fetch which ones this player has unlocked and how far along the rest are.")
	player.add_action("Load progress", _load_progress, true)
	player.repeatable = true

	var unlock := add_step("unlock", "Unlock one", "Pick a locked achievement and unlock it. The step finishes when the unlock event arrives.")
	_pick = option_input([])
	unlock.add_body(field("Achievement", _pick))
	unlock.add_action("Unlock", _unlock, true)
	unlock.repeatable = true

	IEOS.achievements_interface_achievements_unlocked_v2.connect(_on_unlocked)


func cleanup() -> void:
	if IEOS.achievements_interface_achievements_unlocked_v2.is_connected(_on_unlocked):
		IEOS.achievements_interface_achievements_unlocked_v2.disconnect(_on_unlocked)


func _load_definitions() -> void:
	#region definitions
	var ret: Dictionary = await track(EOS.Achievements.AchievementsInterface.query_definitions(EOS.Achievements.QueryDefinitionsOptions.new()), "query_definitions").completed
	var count := EOS.Achievements.AchievementsInterface.get_achievement_definition_count()
	var definitions := []
	for i in count:
		var copy_opts := EOS.Achievements.CopyAchievementDefinitionV2ByIndexOptions.new()
		copy_opts.achievement_index = i
		var copy_ret := EOS.Achievements.AchievementsInterface.copy_achievement_definition_v2_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			definitions.append(copy_ret.definition)
	#endregion
	if not ok(ret):
		failed("definitions", ret)
		return
	_definitions.clear()
	for d in definitions:
		_definitions[d.achievement_id] = d
	_refresh()
	if _definitions.is_empty():
		failed("definitions", "This product has no achievements yet. Add some in the Developer Portal.")
	else:
		done("definitions", "%d achievement%s defined." % [_definitions.size(), "" if _definitions.size() == 1 else "s"])


func _load_progress() -> void:
	#region player
	var ret: Dictionary = await track(EOS.Achievements.AchievementsInterface.query_player_achievements(EOS.Achievements.QueryPlayerAchievementsOptions.new()), "query_player_achievements").completed
	var count_opts := EOS.Achievements.GetPlayerAchievementCountOptions.new()
	count_opts.user_id = HAuth.product_user_id
	var count := EOS.Achievements.AchievementsInterface.get_player_achievement_count(count_opts)
	var progress := []
	for i in count:
		var copy_opts := EOS.Achievements.CopyPlayerAchievementByIndexOptions.new()
		copy_opts.target_user_id = HAuth.product_user_id
		copy_opts.achievement_index = i
		var copy_ret := EOS.Achievements.AchievementsInterface.copy_player_achievement_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			progress.append(copy_ret.achievement)
	#endregion
	if not ok(ret):
		failed("player", ret)
		return
	_progress.clear()
	for p in progress:
		_progress[p.achievement_id] = p
	_refresh()
	done("player", _progress_text())


func _unlock() -> void:
	if _pick.item_count == 0 or _pick.selected < 0:
		failed("unlock", "Nothing left to unlock. Every achievement is already unlocked for this player.")
		return
	var achievement_id: String = _pick.get_item_metadata(_pick.selected)
	_pending_id = achievement_id
	#region unlock
	var opts := EOS.Achievements.UnlockAchievementsOptions.new()
	opts.user_id = HAuth.product_user_id
	opts.achievement_ids = [achievement_id]
	var ret: Dictionary = await track(EOS.Achievements.AchievementsInterface.unlock_achievements(opts), "unlock_achievements").completed
	#endregion
	if not ok(ret):
		_pending_id = ""
		failed("unlock", "Failed: %s. Achievements linked to a stat unlock from the stat instead; try Track a stat." % result_text(ret))
		return
	if _pending_id == "":
		return
	waiting("unlock", "Unlock sent. Waiting for the achievements_unlocked event…")
	await get_tree().create_timer(FALLBACK_SECONDS).timeout
	if _pending_id == achievement_id and is_inside_tree():
		_pending_id = ""
		done("unlock", "Unlocked %s. No event arrived: it may already have been unlocked." % _title(achievement_id))


func _on_unlocked(data: Dictionary) -> void:
	#region unlock
	var achievement_id: String = data.achievement_id
	toast("Achievement unlocked: %s" % _title(achievement_id))
	#endregion
	if _progress.has(achievement_id):
		_progress[achievement_id].unlock_time = data.unlock_time
	else:
		_progress[achievement_id] = {achievement_id = achievement_id, unlock_time = data.unlock_time, progress = 1.0}
	_refresh()
	_pending_id = ""
	if is_step_done("player"):
		done("player", _progress_text())
	done("unlock", "Unlocked %s." % _title(achievement_id))


func _progress_text() -> String:
	return "%d of %d unlocked." % [_unlocked_ids().size(), maxi(_definitions.size(), _progress.size())]


func _title(achievement_id: String) -> String:
	var d: Dictionary = _definitions.get(achievement_id, {})
	var name: String = d.get("unlocked_display_name", "")
	return name if name != "" else achievement_id


func _shown_title(achievement_id: String, unlocked: Array) -> String:
	var d: Dictionary = _definitions.get(achievement_id, {})
	if not d.get("is_hidden", false) or achievement_id in unlocked:
		return _title(achievement_id)
	var name: String = d.get("locked_display_name", "")
	return name if name != "" else "Hidden achievement"


func _unlocked_ids() -> Array:
	var ids := []
	for id in _progress:
		if int(_progress[id].get("unlock_time", EOS.Achievements.UNLOCK_TIME_UNDEFINED)) != EOS.Achievements.UNLOCK_TIME_UNDEFINED:
			ids.append(id)
	return ids


func _refresh() -> void:
	_table.clear()
	var unlocked := _unlocked_ids()
	for id in _definitions:
		var d: Dictionary = _definitions[id]
		var sources := []
		for t in d.get("stat_thresholds", []):
			sources.append("%s: %d" % [t.name, t.threshold])
		var you := "Unlocked" if id in unlocked else "Locked"
		if not id in unlocked and _progress.has(id):
			you = "%d%%" % int(float(_progress[id].get("progress", 0.0)) * 100.0)
		_table.add_row([_shown_title(id, unlocked), ", ".join(sources) if sources.size() > 0 else "Unlocked by the game", you])
	_pick.clear()
	for id in _definitions:
		if not id in unlocked:
			_pick.add_item(_shown_title(id, unlocked))
			_pick.set_item_metadata(_pick.item_count - 1, id)
	if _pick.item_count > 0:
		_pick.select(0)
