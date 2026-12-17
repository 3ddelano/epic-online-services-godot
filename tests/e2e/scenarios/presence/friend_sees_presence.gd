extends "../../scenario.gd"

const TITLE := "A player with an Epic account changes its status, text, data and join info, and a friend sees each change"
const PLAYERS := {"player": "epic", "friend": "epic"}
const COVERS := ["HPresence.set_presence_async", "HPresence.set_status_async", "HPresence.set_join_info_async", "HPresence.set_rich_text_async", "HPresence.remove_data_async", "HPresence.get_presence_async", "HPresenceInfo.from_presence"]
const DATA_KEY := "e2e_mode"

var _changed: Dictionary = {}


func player() -> void:
	publish("player_id", HAuth.epic_account_id)
	var friend_id: String = await receive_text("friend_id")
	if friend_id == "":
		return
	if not await given_friends_with(friend_id):
		return
	given("the player can read its own presence")
	var before: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
	if not done(before != null, HPresence):
		return
	then("it names the player's account and the product the game runs as", before.epic_account_id == HAuth.epic_account_id and before.product_id != "")
	cleanup("the player restores its status and text and removes the record and the join info", _restore.bind(before))

	when("the player sets status, text and a data record in one call")
	var text: String = "Racing " + tag
	then_done("set_presence_async returns true", await HPresence.set_presence_async(EOS.Presence.Status.DoNotDisturb, text, {DATA_KEY: tag}), HPresence)
	publish("presence_set", text)
	if await receive("friend_saw_presence") == null:
		return

	when("the player changes only its status to Away")
	then_done("set_status_async returns true", await HPresence.set_status_async(EOS.Presence.Status.Away), HPresence)
	var own: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
	then("its own presence has the new status and still the text and the record", own != null and own.status == EOS.Presence.Status.Away and own.rich_text == text and own.data.get(DATA_KEY, "") == tag)
	publish("status_set")
	if await receive("friend_saw_status") == null:
		return

	when("the player sets join info")
	then_done("set_join_info_async returns true", await HPresence.set_join_info_async("join:" + tag), HPresence)
	own = await HPresence.get_presence_async(HAuth.epic_account_id)
	then("its own presence has it as join_info, not as a data record", own != null and own.join_info == "join:" + tag and not own.data.has(HPresenceInfo.JOIN_INFO_KEY) and own.data.get(DATA_KEY, "") == tag)
	publish("join_info_set")
	if await receive("friend_saw_join_info") == null:
		return

	when("the player clears the join info and the text")
	then_done("set_join_info_async with an empty string returns true", await HPresence.set_join_info_async(""), HPresence)
	then_done("set_presence_async with an empty text returns true", await HPresence.set_presence_async(EOS.Presence.Status.Online, ""), HPresence)
	own = await HPresence.get_presence_async(HAuth.epic_account_id)
	then("its own presence has neither, and keeps the record it did not name", own != null and own.join_info == "" and own.rich_text == "" and own.status == EOS.Presence.Status.Online and own.data.get(DATA_KEY, "") == tag)
	publish("cleared")
	if await receive("friend_saw_cleared") == null:
		return

	when("the player reads the presence of ids that are not a friend's Epic account id")
	then_failed("an id of another form fails with InvalidParameters", await HPresence.get_presence_async("not-an-id") == null, HPresence, "HPresence.get_presence_async", EOS.Result.InvalidParameters)
	then_failed("its own product user id fails with NotFound", await HPresence.get_presence_async(HAuth.product_user_id) == null, HPresence, "HPresence.get_presence_async", EOS.Result.NotFound)

	when("the player sets and removes nothing")
	then_quiet("set_data_async with an empty Dictionary returns true", await HPresence.set_data_async({}), HPresence, EOS.Result.Success)
	then_quiet("remove_data_async with no keys returns true", await HPresence.remove_data_async(PackedStringArray()), HPresence, EOS.Result.Success)

	when("a game builds an HPresenceInfo from a low-level Dictionary")
	var built: HPresenceInfo = HPresenceInfo.from_presence({"user_id": friend_id, "status": EOS.Presence.Status.Away, "rich_text": "Hi", "records": [{"key": DATA_KEY, "value": "1"}, {"key": HPresenceInfo.JOIN_INFO_KEY, "value": "here"}]})
	then("from_presence splits the join info from the data records", built.epic_account_id == friend_id and built.status == EOS.Presence.Status.Away and built.rich_text == "Hi" and built.data == {DATA_KEY: "1"} and built.join_info == "here")
	publish("player_done")


func friend() -> void:
	HPresence.presence_changed.connect(func(epic_account_id: String) -> void: _changed[epic_account_id] = _changed.get(epic_account_id, 0) + 1)
	publish("friend_id", HAuth.epic_account_id)
	var player_id: String = await receive_text("player_id")
	if player_id == "":
		return
	if not await given_friends_with(player_id):
		return

	given("the player set its status, text and a data record")
	var text: String = await receive_text("presence_set")
	if text == "":
		return
	var presence_arrived := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(player_id)
		return info != null and info.status == EOS.Presence.Status.DoNotDisturb and info.rich_text == text and info.data.get(DATA_KEY, "") == tag
	await then_eventually("the friend reads all three in the player's presence", presence_arrived, 60.0)
	await then_eventually("presence_changed was emitted for the player", func() -> bool: return _changed.get(player_id, 0) > 0, 30.0)
	publish("friend_saw_presence")

	given("the player changed its status to Away")
	if await receive("status_set") == null:
		return
	var status_arrived := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(player_id)
		return info != null and info.status == EOS.Presence.Status.Away and info.rich_text == text
	await then_eventually("the friend reads the new status and still the text", status_arrived, 60.0)
	publish("friend_saw_status")

	given("the player set join info")
	if await receive("join_info_set") == null:
		return
	var join_info_arrived := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(player_id)
		return info != null and info.join_info == "join:" + tag and not info.data.has(HPresenceInfo.JOIN_INFO_KEY)
	await then_eventually("the friend reads it as the player's join_info", join_info_arrived, 60.0)
	publish("friend_saw_join_info")

	given("the player cleared the join info and the text")
	if await receive("cleared") == null:
		return
	var cleared := func() -> bool:
		var info: HPresenceInfo = await HPresence.get_presence_async(player_id)
		return info != null and info.join_info == "" and info.rich_text == "" and info.status == EOS.Presence.Status.Online
	await then_eventually("the friend reads neither", cleared, 60.0)
	publish("friend_saw_cleared")
	await receive("player_done")


func _restore(before: HPresenceInfo) -> bool:
	var join_ok: bool = await HPresence.set_join_info_async(before.join_info)
	var removed: bool = await HPresence.remove_data_async(PackedStringArray([DATA_KEY]))
	var presence_ok: bool = await HPresence.set_presence_async(before.status, before.rich_text)
	return join_ok and removed and presence_ok
