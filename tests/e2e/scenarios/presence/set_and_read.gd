extends "../../scenario.gd"

const TITLE := "A player with an Epic account sets its presence text and data and reads them back"
const PLAYERS := {"player": "epic"}
const COVERS := ["HPresence.get_presence_async", "HPresence.set_rich_text_async", "HPresence.set_data_async", "HPresence.remove_data_async"]
const DATA_KEY := "e2e_run"


func player() -> void:
	given("the player can read its own presence")
	var before: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
	if not done(before != null, HPresence):
		return
	var old_text: String = before.rich_text
	var state := {"has_record": false}
	var restore := func() -> bool:
		var text_ok: bool = await HPresence.set_rich_text_async(old_text)
		return text_ok and (not state.has_record or await HPresence.remove_data_async(PackedStringArray([DATA_KEY])))
	cleanup("the player restores its presence text and removes the data record", restore)

	when("the player sets its presence text")
	var text: String = "Testing " + tag
	then_done("set_rich_text_async returns true", await HPresence.set_rich_text_async(text), HPresence)
	var text_is_set := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
		return info != null and info.rich_text == text
	await then_eventually("its presence shows the text", text_is_set, 30.0)

	when("the player adds a data record")
	state.has_record = true
	then_done("set_data_async returns true", await HPresence.set_data_async({DATA_KEY: tag}), HPresence)
	var data_is_set := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
		return info != null and info.data.get(DATA_KEY, "") == tag and info.rich_text == text
	await then_eventually("its presence shows the record and still the text", data_is_set, 30.0)

	when("the player removes the data record")
	state.has_record = not await HPresence.remove_data_async(PackedStringArray([DATA_KEY]))
	then("remove_data_async returns true", not state.has_record, result_of(HPresence))
	var data_is_gone := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
		return info != null and not info.data.has(DATA_KEY)
	await then_eventually("its presence no longer has the record", data_is_gone, 30.0)
