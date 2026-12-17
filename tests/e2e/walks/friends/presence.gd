extends "../../walk.gd"

const TITLE: String = "Set your status: an Epic account is told when its text is too long, publishes a status and text, reads them back and reads Player 2's presence"
const MISSION: String = "presence"
const PLAYERS: Dictionary = {"player": "epic", "other": "epic"}
const COVERS: Array = ["EOS.Presence.PresenceInterface.set_presence", "EOS.Presence.PresenceInterface.query_presence", "EOS.Presence.PresenceInterface.copy_presence", "HPresence.get_presence_async", "HPresence.set_presence_async", "HPresence.set_join_info_async"]
const TIMEOUT: int = 240


func player() -> void:
	given("the player's presence before the walk is kept, to put it back afterwards")
	var before: HPresenceInfo = await HPresence.get_presence_async(HAuth.epic_account_id)
	if not done(before != null, HPresence):
		return
	cleanup("the player restores its status, text and join info", func() -> bool: return await HPresence.set_join_info_async(before.join_info) and await HPresence.set_presence_async(before.status, before.rich_text))
	var text: String = "Walking %s" % tag

	when("the player opens Set your status, types a text of 256 characters and presses Publish")
	if not await open_mission(MISSION) or not await fill("set", "Rich text", "x".repeat(256)) or not await press("set", "Publish"):
		return
	await then_step_failed("the step says the text can be at most 255 characters and that this one has 256", "set", "Rich text can be at most 255 characters and this is 256", 10.0)

	when("the player picks Away, types a short text and presses Publish")
	if not await choose("set", "Status", "Away") or not await fill("set", "Rich text", text) or not await press("set", "Publish"):
		return
	await then_step_done("the step says what was published", "set")
	then_step_says("it shows the status and the text", "set", "Published: Away · \"%s\"" % text)

	when("the player presses Read presence")
	if not await press("read", "Read presence"):
		return
	await then_step_done("the step shows the presence that was read back", "read")
	then_step_says("it is the status and text just published, with the join info", "read", "Away · \"%s\" · join info set" % text)

	if not await given_partner_signed_in():
		return
	when("the player presses Read Player 2")
	if not await press("partner", "Read Player 2"):
		return
	var read: int = await settled("partner")
	if read == STEP_DONE:
		then_step_says("the step shows Player 2's presence", "partner", "Player 2 is ")
	elif read == STEP_SKIPPED:
		then_step_says("the step says presence is only visible between friends", "partner", "Presence is only visible between friends")
	else:
		check(false, step_summary("partner"))
	await then_complete()
	publish("checked")


func other() -> void:
	given("Player 2 stays signed in while Player 1 reads its presence")
	await receive("checked", 180.0)
