## Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements.
extends Node

#region Signals

## Emitted once when the local player unlocks the achievement [param achievement_id], also when a stat unlocked it. [param unlock_time] is a Unix timestamp.[br]
## EOS sends the unlock over a connection it opens about a second after login, and sends nothing for an unlock in that time. An unlock by [method unlock_achievement_async] or [method unlock_achievements_async] still emits it, when the call succeeds; an unlock by a stat in that time is seen with [method get_player_achievements_async]
signal unlocked(achievement_id: String, unlock_time: int)

## Deprecated: use [signal unlocked] instead.
signal achievement_unlocked(data: Dictionary)

#endregion


#region Public vars

## Read-only. Result of the last call on HAchievements that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars 

var _log := HLog.logger("HAchievements")
var _achievements: Array[HAchievementData]= [] 
var _emitted_unlocks: Dictionary = {}

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.achievements_interface_achievements_unlocked_v2.connect(_on_achievements_interface_achievements_unlocked_v2)
	HUtil._autoload(^"/root/HAuth").logged_out.connect(_on_auth_logged_out)

#endregion


#region Public methods

## Returns the definitions of all the achievements in the game as an [Array] of [HAchievementData], or an empty [Array] on failure. Each call returns new objects, without the player's progress
func get_achievement_definitions_async() -> Array[HAchievementData]:
	if not HUtil._check_ready(self, "HAchievements.get_achievement_definitions_async", HUtil._NEEDS_PLATFORM):
		return []
	_log.debug("Getting all achievements...")

	var res: EOS.Result = await _query_definitions_async()
	if not EOS.is_success(res):
		HUtil._report_result(self, "HAchievements.get_achievement_definitions_async", res)
		return []

	HUtil._report_result(self, "HAchievements.get_achievement_definitions_async", EOS.Result.Success)
	var definitions: Array[HAchievementData] = []
	for achievement: HAchievementData in _achievements:
		definitions.append(_copy_achievement(achievement))
	return definitions


## Deprecated: use [method get_achievement_definitions_async] instead.
func get_all_achievements_async() -> Array[HAchievementData]:
	return await get_achievement_definitions_async()


## Returns an [Array] of [HAchievementData] representing all the player's achievements. Each call returns new objects.
## Queries the achievement definitions first when [method get_achievement_definitions_async] wasn't called yet, so each result has its locked and unlocked texts, [member HAchievementData.is_hidden] and the stat thresholds
func get_player_achievements_async() -> Array[HAchievementData]:
	if not HUtil._check_ready(self, "HAchievements.get_player_achievements_async"):
		return []
	_log.debug("Getting player achievements...")
	if _achievements.is_empty():
		var defs_res: EOS.Result = await _query_definitions_async()
		if not EOS.is_success(defs_res):
			HUtil._report_result(self, "HAchievements.get_player_achievements_async", defs_res)
			return []

	var opts := EOS.Achievements.QueryPlayerAchievementsOptions.new()

	var ret: Dictionary = await EOS.Achievements.AchievementsInterface.query_player_achievements(opts).completed

	if not EOS.is_success(ret):
		HUtil._report_result(self, "HAchievements.get_player_achievements_async", ret.result_code)
		return []
	
	var copy_opts := EOS.Achievements.CopyAllPlayerAchievementsOptions.new()
	copy_opts.target_user_id = HUtil._local_user_id()
	var copied: Array[Dictionary] = EOS.Achievements.AchievementsInterface.copy_all_player_achievements(copy_opts)
	_log.debug("Got player achievements: count=%s" % copied.size())

	var achievements: Array[HAchievementData] = []
	for achievement_data: Dictionary in copied:
		var cached_achievement: HAchievementData = null
		for achievement: HAchievementData in _achievements:
			if achievement.achievement_id == achievement_data.achievement_id:
				cached_achievement = achievement
				break
		var data: HAchievementData = HAchievementData.new() if cached_achievement == null else _copy_achievement(cached_achievement)
		
		data.progress = achievement_data.progress
		data.unlock_time = achievement_data.unlock_time
		for stat: Dictionary in achievement_data.stat_infos:
			data.update_stat(stat)
		
		if cached_achievement == null:
			data.achievement_id = achievement_data.achievement_id
			data.flavor_text = achievement_data.flavor_text
			if data.is_unlocked():
				data.unlocked_display_name = achievement_data.display_name
				data.unlocked_description = achievement_data.description
				data.unlocked_icon_url = achievement_data.icon_url
			else:
				data.locked_display_name = achievement_data.display_name
				data.locked_description = achievement_data.description
				data.locked_icon_url = achievement_data.icon_url
			
		achievements.append(data)

	HUtil._report_result(self, "HAchievements.get_player_achievements_async", EOS.Result.Success)
	return achievements
	

## Unlock one achievement for the logged in user. Returns true if it worked
func unlock_achievement_async(achievement_id: String) -> bool:
	if not HUtil._check_ready(self, "HAchievements.unlock_achievement_async"):
		return false
	_log.debug("Unlocking single achievement: achievement_id=%s" % achievement_id)
	return await _unlock_achievements_async(PackedStringArray([achievement_id]), "HAchievements.unlock_achievement_async")


## Unlock several achievements for the logged in user. Returns true if it worked
func unlock_achievements_async(achievement_ids: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, "HAchievements.unlock_achievements_async"):
		return false
	return await _unlock_achievements_async(achievement_ids, "HAchievements.unlock_achievements_async")

#endregion


#region Private methods

func _query_definitions_async() -> EOS.Result:
	var opts := EOS.Achievements.QueryDefinitionsOptions.new()
	var ret: Dictionary = await EOS.Achievements.AchievementsInterface.query_definitions(opts).completed
	if not EOS.is_success(ret):
		return ret.result_code

	var definitions: Array[Dictionary] = EOS.Achievements.AchievementsInterface.copy_all_achievement_definitions_v2()
	_log.debug("Got all achievements: count=%s" % definitions.size())
	
	var achievements: Array[HAchievementData] = []
	for definition: Dictionary in definitions:
		var data := HAchievementData.new()
		data.achievement_id = definition.achievement_id
		data.unlocked_display_name = definition.unlocked_display_name
		data.unlocked_description = definition.unlocked_description
		data.unlocked_icon_url = definition.unlocked_icon_url
		data.locked_display_name = definition.locked_display_name
		data.locked_description = definition.locked_description
		data.locked_icon_url = definition.locked_icon_url
		data.flavor_text = definition.flavor_text
		data.is_hidden = definition.is_hidden
		for threshold_data: Dictionary in definition.stat_thresholds:
			var stat: Dictionary = {name = threshold_data.name, current_value = 0, threshold_value = threshold_data.threshold}
			data.update_stat(stat)

		achievements.append(data)

	_achievements = achievements
	return EOS.Result.Success


func _copy_achievement(achievement: HAchievementData) -> HAchievementData:
	var copy := HAchievementData.new()
	for prop: Dictionary in achievement.get_script().get_script_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var value: Variant = achievement.get(prop.name)
			if value is Array or value is Dictionary:
				value = value.duplicate(true)
			copy.set(prop.name, value)
	return copy


func _unlock_achievements_async(achievement_ids: PackedStringArray, operation: String) -> bool:
	_log.debug("Unlocking multiple achievement(s): achievement_ids=%s" % str(achievement_ids))
	var unknown_ids: Array[String] = []
	var locked_ids: Array[String] = await _locked_achievement_ids_async(achievement_ids, unknown_ids)
	
	var opts := EOS.Achievements.UnlockAchievementsOptions.new()
	opts.user_id = HUtil._local_user_id()
	opts.achievement_ids = achievement_ids

	var res: Dictionary = await EOS.Achievements.AchievementsInterface.unlock_achievements(opts).completed

	if not EOS.is_success(res):
		if unknown_ids.is_empty():
			return HUtil._report_result(self, operation, res.result_code)
		_log.error("%s failed: result_code=%s. This product has no achievement with the id %s; the ids are the ones under Achievements in the Developer Portal" % [operation, EOS.result_str(res), ", ".join(unknown_ids)])
		return HUtil._report_result(self, operation, res.result_code, false)

	_log.debug("Unlocked %s achievement(s)" % res.achievements_count)
	for achievement_id: String in locked_ids:
		_emit_unlocked(HUtil._local_user_id(), achievement_id, _cached_unlock_time(achievement_id))

	return HUtil._report_result(self, operation, EOS.Result.Success)


func _locked_achievement_ids_async(achievement_ids: PackedStringArray, unknown_ids: Array[String]) -> Array[String]:
	var locked_ids: Array[String] = []
	var ret: Dictionary = await EOS.Achievements.AchievementsInterface.query_player_achievements(EOS.Achievements.QueryPlayerAchievementsOptions.new()).completed
	if not EOS.is_success(ret):
		_log.debug("Could not check which achievements are locked before unlocking: result_code=%s" % EOS.result_str(ret))
		return locked_ids
	for achievement_id: String in achievement_ids:
		var opts := EOS.Achievements.CopyPlayerAchievementByAchievementIdOptions.new()
		opts.achievement_id = achievement_id
		var copy_ret: Dictionary = EOS.Achievements.AchievementsInterface.copy_player_achievement_by_achievement_id(opts)
		if copy_ret.result_code == EOS.Result.NotFound:
			unknown_ids.append(achievement_id)
		elif EOS.is_success(copy_ret) and int(copy_ret.achievement.unlock_time) == EOS.Achievements.UNLOCK_TIME_UNDEFINED:
			locked_ids.append(achievement_id)
	return locked_ids


func _cached_unlock_time(achievement_id: String) -> int:
	var opts := EOS.Achievements.CopyPlayerAchievementByAchievementIdOptions.new()
	opts.achievement_id = achievement_id
	var ret: Dictionary = EOS.Achievements.AchievementsInterface.copy_player_achievement_by_achievement_id(opts)
	if EOS.is_success(ret) and int(ret.achievement.unlock_time) != EOS.Achievements.UNLOCK_TIME_UNDEFINED:
		return int(ret.achievement.unlock_time)
	return int(Time.get_unix_time_from_system())


func _emit_unlocked(user_id: String, achievement_id: String, unlock_time: int) -> void:
	var key := "%s/%s" % [user_id, achievement_id]
	if _emitted_unlocks.has(key):
		return
	_emitted_unlocks[key] = true
	achievement_unlocked.emit({user_id = user_id, achievement_id = achievement_id, unlock_time = unlock_time})
	unlocked.emit(achievement_id, unlock_time)


func _on_auth_logged_out() -> void:
	_achievements = []
	_emitted_unlocks.clear()


func _on_achievements_interface_achievements_unlocked_v2(data: Dictionary) -> void:
	_log.verbose("Got Achievement unlocked v2 callback")
	_emit_unlocked(str(data.get("user_id", "")), str(data.get("achievement_id", "")), int(data.get("unlock_time", EOS.Achievements.UNLOCK_TIME_UNDEFINED)))

#endregion
