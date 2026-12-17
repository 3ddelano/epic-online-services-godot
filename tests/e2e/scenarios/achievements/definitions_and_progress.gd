extends "../../scenario.gd"

const TITLE := "A player reads the achievement definitions and its own locked achievements with their texts and stat progress"
const PLAYERS := {"player": "device"}
const COVERS := ["HAchievements.get_achievement_definitions_async", "HAchievements.get_all_achievements_async", "HAchievements.get_player_achievements_async", "HAchievements.unlock_achievement_async", "HAchievements.unlock_achievements_async", "HAchievementData.is_unlocked", "HAchievementData.get_display_name", "HAchievementData.get_description", "HAchievementData.get_icon_url", "HAchievementData.update_stat"]


func player() -> void:
	when("the player reads the achievement definitions")
	var definitions: Array[HAchievementData] = await HAchievements.get_achievement_definitions_async()
	if not done(HAchievements.last_result == EOS.Result.Success, HAchievements):
		return
	if definitions.is_empty():
		skip(NEEDS_PORTAL_SETUP, "the product has no achievements; add some under Achievements in the Developer Portal")
		return
	var ids: Array[String] = []
	var incomplete := PackedStringArray()
	for definition: HAchievementData in definitions:
		ids.append(definition.achievement_id)
		if definition.achievement_id == "" or definition.unlocked_display_name == "":
			incomplete.append("one lacks an id or its unlocked name")
		if definition.is_unlocked() or definition.progress != 0.0 or definition.unlock_time != EOS.Achievements.UNLOCK_TIME_UNDEFINED:
			incomplete.append("%s has progress" % definition.achievement_id)
	then("each has an id and an unlocked name, and no progress", incomplete.is_empty(), ", ".join(incomplete))
	then("the ones that are not hidden have a locked name too", definitions.all(func(definition: HAchievementData) -> bool: return definition.is_hidden or definition.locked_display_name != ""))
	var again: Array[HAchievementData] = await HAchievements.get_achievement_definitions_async()
	then("a second call returns new objects for the same achievements", again.size() == definitions.size() and again[0] != definitions[0] and again[0].achievement_id == definitions[0].achievement_id)

	when("the player reads its own achievements")
	var mine: Array[HAchievementData] = await HAchievements.get_player_achievements_async()
	then_equal("get_player_achievements_async returns one per definition", mine.size(), definitions.size())
	var unlocked_before: int = mine.filter(func(data: HAchievementData) -> bool: return data.is_unlocked()).size()
	var wrong := PackedStringArray()
	var stat_backed := 0
	for data: HAchievementData in mine:
		if not ids.has(data.achievement_id):
			wrong.append("an achievement without a definition")
		elif data.is_unlocked():
			if data.get_display_name() != data.unlocked_display_name or data.get_description() != data.unlocked_description or data.get_icon_url() != data.unlocked_icon_url or data.progress < 1.0:
				wrong.append("%s is unlocked without its unlocked texts or full progress" % data.achievement_id)
		else:
			if data.get_display_name() != data.locked_display_name or data.get_description() != data.locked_description or data.get_icon_url() != data.locked_icon_url:
				wrong.append("%s is locked without its locked texts" % data.achievement_id)
			if data.progress < 0.0 or data.progress > 1.0 or data.unlock_time != EOS.Achievements.UNLOCK_TIME_UNDEFINED:
				wrong.append("%s is locked with progress outside 0 to 1 or an unlock time" % data.achievement_id)
		for stat: Dictionary in data.stats:
			stat_backed += 1
			if str(stat.name) == "" or int(stat.threshold_value) <= 0 or int(stat.current_value) < 0:
				wrong.append("%s has a wrong stat threshold" % data.achievement_id)
	then("a locked achievement shows its locked name, description and icon and no unlock time, an unlocked one its unlocked texts", wrong.is_empty(), ", ".join(wrong))
	then("stat thresholds come with the player's current value", stat_backed > 0 or definitions.all(func(definition: HAchievementData) -> bool: return definition.stats.is_empty()))

	when("the game uses the deprecated get_all_achievements_async")
	var all: Array[HAchievementData] = await HAchievements.get_all_achievements_async()
	then("it returns the same achievements", all.size() == definitions.size(), result_of(HAchievements))

	when("the game updates a stat threshold on an achievement object")
	var sample: HAchievementData = HAchievementData.new()
	sample.update_stat({"name": "kills", "current_value": 1, "threshold_value": 10})
	sample.update_stat({"name": "wins", "current_value": 0, "threshold_value": 3})
	sample.update_stat({"name": "kills", "current_value": 4, "threshold_value": 10})
	then("update_stat replaces the entry with the same name and adds a new one", sample.stats.size() == 2 and sample.stats[0].current_value == 4 and sample.stats[1].name == "wins")

	when("the game unlocks an achievement that does not exist")
	forget_failures()
	var wrong_one: bool = await HAchievements.unlock_achievement_async("e2e_no_such_achievement")
	var code: EOS.Result = HAchievements.last_result
	then("the result is not Success", code != EOS.Result.Success)
	then_failed("unlock_achievement_async fails", not wrong_one, HAchievements, "HAchievements.unlock_achievement_async", code)
	then_failed("unlock_achievements_async with no ids fails", not await HAchievements.unlock_achievements_async(PackedStringArray()), HAchievements, "HAchievements.unlock_achievements_async", EOS.Result.InvalidParameters)
	var still_locked: Array[HAchievementData] = (await HAchievements.get_player_achievements_async()).filter(func(data: HAchievementData) -> bool: return data.is_unlocked())
	then_equal("nothing was unlocked", still_locked.size(), unlocked_before)
