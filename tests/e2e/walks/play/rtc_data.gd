extends "../../walk.gd"

const TITLE: String = "Send data over the room: Player 1 opens a lobby with a data channel, Player 2 joins, and a message and its reply cross the room"
const MISSION: String = "rtc_data"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.RTCData.RTCDataInterface.add_notify_data_received", "EOS.RTCData.RTCDataInterface.send_data", "EOS.Lobby.LobbyInterface.get_rtc_room_name"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	var message: String = "Hello %s" % tag
	when("Player 1 opens Send data over the room and presses Create lobby")
	if not await open_mission(MISSION) or not await press("create", "Create lobby"):
		return
	if not await then_step_done("the step says the lobby has a data channel", "create"):
		return

	when("Player 1 presses Send invite")
	if not await press("invite", "Send invite"):
		return
	await then_step_done("the step completes when Player 2 joins the lobby and its room", "invite", 120.0)
	then_step_says("it names Player 2", "invite", "Player 2 joined the lobby and its room")

	when("Player 1 presses Listen until the room is connected")
	if not await _listen():
		return
	await receive("guest listens", 90.0)

	when("Player 1 types a message and presses Send")
	if not await fill("send", "Message", message) or not await press("send", "Send"):
		return
	await then_step_done("the step says how many bytes were sent", "send", 10.0)
	then_step_says("it counts the bytes of the message", "send", "Sent %d bytes." % message.to_utf8_buffer().size())
	await then_step_done("the last step completes when Player 2's reply arrives", "reply", 90.0)
	then_step_says("it shows the notification and the reply", "reply", "rtc_data_interface_data_received: \"Hi back %s\"" % tag)
	then("the log lists both packets", "You | %s" % message in extra_text() and "Player 2 | Hi back %s" % tag in extra_text(), extra_text())
	await then_complete()
	publish("host done")


func guest() -> void:
	if not await then_follows(MISSION):
		return
	_begin("then", "Player 2's Join step opens when the invite arrives")
	var invited: bool = await wait_until(func() -> bool: return step_state("join") == STEP_ACTIVE, 150.0)
	if not arrived(invited, step_summary("join")):
		return

	when("Player 2 presses Join")
	if not await press("join", "Join"):
		return
	await then_step_done("the step says Player 2 is in the lobby", "join")

	when("Player 2 presses Listen until the room is connected")
	if not await _listen():
		return
	publish("guest listens")
	await then_step_done("the next step completes when Player 1's message arrives", "receive", 90.0)
	then_step_says("it shows the notification and the message", "receive", "rtc_data_interface_data_received: \"Hello %s\"" % tag)

	when("Player 2 types a reply and presses Send")
	if not await fill("send", "Message", "Hi back %s" % tag) or not await press("send", "Send"):
		return
	await then_step_done("the step says how many bytes were sent", "send", 10.0)
	await then_complete()
	await receive("host done", 60.0)


func _listen() -> bool:
	for attempt: int in 15:
		if not await press("listen", "Listen"):
			return false
		await sleep(0.3)
		if step_state("listen") == STEP_DONE:
			break
		await sleep(2.0)
	_begin("then", "the step says the player listens to the room")
	return arrived(step_state("listen") == STEP_DONE, step_summary("listen"))
