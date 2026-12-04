## Autoload that queries the achievement definitions and the local user's achievements, and unlocks achievements.
extends Node

#region Signals

## Emitted when the local player unlocks the achievement [param achievement_id], also when a stat unlocked it. [param unlock_time] is a Unix timestamp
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

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.achievements_interface_achievements_unlocked_v2.connect(_on_achievements_interface_achievements_unlocked_v2)
	HAuth.logged_out.connect(_on_auth_logged_out)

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
		_log.error("Failed to query player achievements: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, "HAchievements.get_player_achievements_async", ret.result_code)
		return []
	
	var get_count_opts := EOS.Achievements.GetPlayerAchievementCountOptions.new()
	get_count_opts.user_id = HAuth.product_user_id
	var achievements_count: int = EOS.Achievements.AchievementsInterface.get_player_achievement_count(get_count_opts)
	_log.debug("Got player achievements: count=%s" % achievements_count)

	var achievements: Array[HAchievementData] = []
	for i: int in achievements_count:
		var copy_opts := EOS.Achievements.CopyPlayerAchievementByIndexOptions.new()
		copy_opts.achievement_index = i
		copy_opts.target_user_id = HAuth.product_user_id

		var copy_ret: Dictionary = EOS.Achievements.AchievementsInterface.copy_player_achievement_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy player achievement: result_code=%s" % EOS.result_str(copy_ret))
			continue
		
		var achievement_data: Dictionary = copy_ret.achievement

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
	return HUtil._report_result(self, "HAchievements.unlock_achievement_async", await _unlock_achievements_async([achievement_id]))


## Unlock several achievements for the logged in user. Returns true if it worked
func unlock_achievements_async(achievement_ids: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, "HAchievements.unlock_achievements_async"):
		return false
	return HUtil._report_result(self, "HAchievements.unlock_achievements_async", await _unlock_achievements_async(Array(achievement_ids)))

#endregion


#region Private methods

func _query_definitions_async() -> EOS.Result:
	var opts := EOS.Achievements.QueryDefinitionsOptions.new()
	var ret: Dictionary = await EOS.Achievements.AchievementsInterface.query_definitions(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query achievements: result_code=%s" % EOS.result_str(ret))
		return ret.result_code

	var get_count_opts := EOS.Achievements.GetAchievementDefinitionCountOptions.new()
	var achievement_count: int = EOS.Achievements.AchievementsInterface.get_achievement_definition_count(get_count_opts)
	_log.debug("Got all achievements: count=%s" % achievement_count)
	
	var achievements: Array[HAchievementData] = []
	for i: int in achievement_count:
		var copy_opts := EOS.Achievements.CopyAchievementDefinitionV2ByIndexOptions.new()
		copy_opts.achievement_index = i

		var copy_ret: Dictionary = EOS.Achievements.AchievementsInterface.copy_achievement_definition_v2_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy achievement: result_code=%s" % EOS.result_str(copy_ret))
			continue
		var definition: Dictionary = copy_ret.definition
		var data := HAchievementData.new()
		var stat_thresholds: Array = definition.stat_thresholds
		definition.erase("stat_thresholds")
		data.from_dict(definition)
		for threshold_data: Dictionary in stat_thresholds:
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


func _unlock_achievements_async(achievement_ids: Array) -> EOS.Result:
	_log.debug("Unlocking multiple achievement(s): achievement_ids=%s" % str(achievement_ids))
	
	var opts := EOS.Achievements.UnlockAchievementsOptions.new()
	opts.user_id = HAuth.product_user_id
	opts.achievement_ids = achievement_ids

	var res: Dictionary = await EOS.Achievements.AchievementsInterface.unlock_achievements(opts).completed

	if not EOS.is_success(res):
		_log.error("Failed to unlock achievement(s): result_code=%s" % EOS.result_str(res))
		return res.result_code

	_log.debug("Unlocked %s achievement(s)" % res.achievements_count)

	return EOS.Result.Success


func _on_auth_logged_out() -> void:
	_achievements = []


func _on_achievements_interface_achievements_unlocked_v2(data: Dictionary) -> void:
	_log.verbose("Got Achievement unlocked v2 callback")
	achievement_unlocked.emit(data)
	unlocked.emit(str(data.get("achievement_id", "")), int(data.get("unlock_time", EOS.Achievements.UNLOCK_TIME_UNDEFINED)))

#endregion
