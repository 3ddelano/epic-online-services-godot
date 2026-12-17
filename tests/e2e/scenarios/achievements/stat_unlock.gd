extends "../../scenario.gd"

const TITLE := "A new player unlocks an achievement by reaching its stat threshold, then two more in one call"
const PLAYERS := {"player": "fresh"}
const TIMEOUT := 240
const COVERS := ["HAchievements.get_player_achievements_async", "HAchievements.unlock_achievements_async", "HAchievements.get_achievement_definitions_async", "HStats.ingest_stat_async", "HAchievementData.is_unlocked", "HAchievementData.get_display_name", "HAchievementData.get_description", "HAchievementData.get_icon_url"]
const LEAVES := ["three unlocked achievements and a stat value on a throwaway player"]


func player() -> void:
	var stat_name: String = setting("unlock_stat_name", "stat_max")
	var unlocked := {}
	var deprecated := {"count": 0}
	HAchievements.unlocked.connect(func(achievement_id: String, unlock_time: int) -> void: unlocked[achievement_id] = unlocked.get(achievement_id, []) + [unlock_time])
	HAchievements.achievement_unlocked.connect(func(_data: Dictionary) -> void: deprecated.count += 1)

	given("the product has an achievement that unlocks at a threshold of the stat %s" % stat_name)
	var definitions: Array[HAchievementData] = await HAchievements.get_achievement_definitions_async()
	if not done(HAchievements.last_result == EOS.Result.Success, HAchievements):
		return
	var target: HAchievementData = null
	var others := PackedStringArray()
	for definition: HAchievementData in definitions:
		if target == null and definition.stats.size() == 1 and str(definition.stats[0].name).to_lower() == stat_name.to_lower():
			target = definition
		elif others.size() < 2:
			others.append(definition.achievement_id)
	if target == null or others.size() < 2:
		skip(NEEDS_PORTAL_SETUP, "the product needs three achievements, one unlocked by a threshold of a MAX or SUM stat named %s; add them in the Developer Portal, or pass --set unlock_stat_name=<stat>" % stat_name)
		return
	var threshold: int = target.stats[0].threshold_value
	var target_id: String = target.achievement_id

	given("EOS had a moment to open its notification connection after the login")
	await sleep(3.0)

	when("the player ingests half the threshold")
	then_done("ingest_stat_async returns true", await HStats.ingest_stat_async(stat_name, threshold / 2), HStats)
	var half_way := func() -> bool:
		var data: HAchievementData = _find(await HAchievements.get_player_achievements_async(), target_id)
		return data != null and not data.is_unlocked() and is_equal_approx(data.progress, 0.5) and data.stats[0].current_value == threshold / 2
	await then_eventually("the achievement is locked at half progress with the stat's current value", half_way, 40.0)
	then("no unlock was signalled", unlocked.is_empty())

	when("the player ingests the threshold")
	then_done("ingest_stat_async returns true", await HStats.ingest_stat_async(stat_name, threshold), HStats)
	await then_eventually("the unlocked signal arrives for the achievement", func() -> bool: return unlocked.has(target_id), 60.0)
	var is_unlocked := func() -> bool:
		var data: HAchievementData = _find(await HAchievements.get_player_achievements_async(), target_id)
		return data != null and data.is_unlocked() and data.progress >= 1.0
	if await then_eventually("the player's achievements list it as unlocked with full progress", is_unlocked, 40.0):
		var data: HAchievementData = _find(await HAchievements.get_player_achievements_async(), target_id)
		then("it shows its unlocked name, description and icon", data.get_display_name() == data.unlocked_display_name and data.get_description() == data.unlocked_description and data.get_icon_url() == data.unlocked_icon_url)
		then("it has an unlock time", data.unlock_time > 0)

	when("the player unlocks two more achievements in one call")
	then_done("unlock_achievements_async returns true", await HAchievements.unlock_achievements_async(others), HAchievements)
	await then_eventually("the unlocked signal arrives for both", func() -> bool: return unlocked.has(others[0]) and unlocked.has(others[1]), 40.0)
	var all_three := func() -> bool:
		var count := 0
		for data: HAchievementData in await HAchievements.get_player_achievements_async():
			if data.is_unlocked() and (data.achievement_id == target_id or others.has(data.achievement_id)):
				count += 1
		return count == 3
	await then_eventually("the player's achievements list all three as unlocked", all_three, 40.0)
	await sleep(1.5)
	var once := true
	for achievement_id: String in unlocked:
		var times: Array = unlocked[achievement_id]
		once = once and times.size() == 1 and int(times[0]) > 0
	then("each unlock was signalled once, with an unlock time", once and unlocked.size() == 3, str(unlocked.keys().size()))
	then_equal("the deprecated achievement_unlocked signal was emitted for each too", deprecated.count, 3)

	when("the player unlocks one of them again")
	var again: bool = await HAchievements.unlock_achievements_async(PackedStringArray([others[0]]))
	then("the call does not unlock it a second time", (again or HAchievements.last_result != EOS.Result.Success) and unlocked[others[0]].size() == 1, result_of(HAchievements))


func _find(achievements: Array[HAchievementData], achievement_id: String) -> HAchievementData:
	for data: HAchievementData in achievements:
		if data.achievement_id == achievement_id:
			return data
	return null
