extends "../../scenario.gd"

const TITLE := "A new player unlocks an achievement"
const PLAYERS := {"player": "fresh"}
const TIMEOUT := 240
const COVERS := ["HAchievements.get_achievement_definitions_async", "HAchievements.get_player_achievements_async", "HAchievements.unlock_achievement_async", "HAchievementData.is_unlocked"]
const LEAVES := ["an unlocked achievement on a throwaway player"]


func player() -> void:
	given("the product has achievements")
	var definitions: Array[HAchievementData] = await HAchievements.get_achievement_definitions_async()
	if not done(HAchievements.last_result == EOS.Result.Success, HAchievements):
		return
	if definitions.is_empty():
		skip(NEEDS_PORTAL_SETUP, "the product has no achievements; add one under Achievements in the Developer Portal")
		return
	var achievement_id: String = definitions[0].achievement_id

	given("the new player has not unlocked the first one")
	var mine: HAchievementData = _find(await HAchievements.get_player_achievements_async(), achievement_id)
	then("the player's achievements list it as locked", mine != null and not mine.is_unlocked(), result_of(HAchievements))

	when("the player unlocks it")
	var events := {"unlocked": 0, "time": 0}
	var on_unlocked := func(unlocked_id: String, unlock_time: int) -> void:
		if unlocked_id == achievement_id:
			events.unlocked += 1
			events.time = unlock_time
	HAchievements.unlocked.connect(on_unlocked)
	then_done("unlock_achievement_async returns true", await HAchievements.unlock_achievement_async(achievement_id), HAchievements)
	await then_eventually("the unlocked signal arrives for it", func() -> bool: return events.unlocked > 0, 40.0)
	then("the signal carries an unlock time", events.time > 0)
	var is_unlocked := func() -> bool:
		var data: HAchievementData = _find(await HAchievements.get_player_achievements_async(), achievement_id)
		return data != null and data.is_unlocked() and data.progress >= 1.0
	await then_eventually("the player's achievements list it as unlocked", is_unlocked, 40.0)
	await sleep(1.0)
	then_equal("the unlocked signal arrived once", events.unlocked, 1)


func _find(achievements: Array[HAchievementData], achievement_id: String) -> HAchievementData:
	for data: HAchievementData in achievements:
		if data.achievement_id == achievement_id:
			return data
	return null
