extends "../../walk.gd"

const TITLE: String = "Talk over voice: Player 1 opens a voice lobby, Player 2 joins its room, each sees the other's voice state and Player 1 mutes Player 2 for everyone"
const MISSION: String = "voice"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.RTCAudio.RTCAudioInterface.query_input_devices_information", "EOS.RTCAudio.RTCAudioInterface.add_notify_participant_updated", "EOS.RTCAudio.RTCAudioInterface.update_receiving", "EOS.Lobby.LobbyInterface.hard_mute_member"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	when("Player 1 opens Talk over voice and presses Create lobby")
	if not await open_mission(MISSION) or not await press("create", "Create lobby"):
		return
	if not await then_step_done("the step says the lobby has a voice room", "create"):
		return

	when("Player 1 presses List devices")
	if not await press("mic", "List devices"):
		return
	await then_step_done("the step counts the microphones, or says none was found and that listening still works", "mic")
	then("it says one or the other", " input device" in step_detail("mic") or "No microphones found. Voice still works for listening" in step_detail("mic"), step_detail("mic"))

	when("Player 1 presses Send invite")
	if not await press("invite", "Send invite"):
		return
	await then_step_done("the step completes when Player 2 joins the lobby and its voice room", "invite", 150.0)
	await then_step_done("the next step completes when Player 2's voice state arrives", "hear", 90.0)
	then("it says Player 2 is in the room or speaking", step_detail("hear").begins_with("Player 2 is "), step_detail("hear"))
	then("the voices table lists Player 2", "Player 2 | " in extra_text(), extra_text())

	when("Player 1 presses Mute for me")
	if not await press("mute", "Mute for me"):
		return
	await sleep(2.0)
	then("the step stays open, since Player 2 is only muted for Player 1", step_state("mute") in [STEP_ACTIVE, STEP_DONE], step_summary("mute"))

	when("Player 1 presses Mute for everyone")
	if step_state("mute") != STEP_DONE and not await press("mute", "Mute for everyone"):
		return
	await then_step_done("the step says Player 2 is muted for everyone", "mute")
	then_step_says("it names Player 2", "mute", "Player 2 is muted for everyone")
	await then_complete()
	await receive("guest muted", 90.0)


func guest() -> void:
	if not await then_follows(MISSION):
		return
	_begin("then", "Player 2's Join step opens when the invite arrives")
	var invited: bool = await wait_until(func() -> bool: return step_state("join") == STEP_ACTIVE, 200.0)
	if not arrived(invited, step_summary("join")):
		return

	when("Player 2 presses Join")
	if not await press("join", "Join"):
		return
	await then_step_done("the step says Player 2 is in the lobby and its voice room", "join")

	when("Player 2 presses List devices")
	if not await press("mic", "List devices"):
		return
	await then_step_done("the step counts the microphones, or says none was found", "mic")
	await then_step_done("the next step completes when Player 1's voice state arrives", "hear", 90.0)
	then("it says Player 1 is in the room or speaking", step_detail("hear").begins_with("Player 1 is "), step_detail("hear"))
	await then_step_done("the last step completes when Player 1 mutes Player 2 for everyone", "muted", 120.0)
	then_step_says("it names the notification and the audio status", "muted", "rtc_audio_interface_participant_updated: your audio is AdminDisabled")
	await then_complete()
	publish("guest muted")
