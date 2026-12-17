extends "../../walk.gd"

const TITLE: String = "Matchmake a session: Player 1 creates and starts a session, Player 2 finds and joins it, Player 1 registers Player 2 and closes it"
const MISSION: String = "sessions"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.Sessions.SessionsInterface.update_session", "EOS.Sessions.SessionsInterface.start_session", "EOS.Sessions.SessionsInterface.register_players", "EOS.Sessions.SessionsInterface.join_session", "EOS.Sessions.SessionsInterface.destroy_session", "EOS.Sessions.SessionsInterface.create_session_search"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	when("Player 1 opens Matchmake a session and presses Create session")
	if not await open_mission(MISSION):
		return
	then("the status line says Player 1 is not in a session", "Not in a session." in extra_text(), extra_text())
	if not await press("create", "Create session"):
		return
	if not await then_step_done("the step says the session Match was created", "create"):
		return
	then("the status line says Match is pending with four of four slots open", "Match is Pending, 4 of 4 slots open" in extra_text(), extra_text())

	when("Player 1 presses Start session")
	if not await press("start", "Start session"):
		return
	await then_step_done("the step says the session is in progress and still shows in searches", "start")
	then("the status line says Match is in progress", "Match is InProgress" in extra_text(), extra_text())
	publish("session started")
	await receive("guest joined", 150.0)

	when("Player 1 presses Register player")
	if not await press("register", "Register player"):
		return
	await then_step_done("the step says Player 2 is registered", "register")
	then_step_says("it names Player 2", "register", "Registered: Player 2.")
	then("the status line lists Player 2 as a registered player", "Registered players: Player 2." in extra_text(), extra_text())

	when("Player 1 presses End and destroy")
	if not await press("finish", "End and destroy"):
		return
	await then_step_done("the step says the session ended and was destroyed", "finish")
	then_step_says("the end succeeded", "finish", "Ended (Success) and destroyed")
	then("the status line says Player 1 is not in a session", "Not in a session." in extra_text(), extra_text())
	await then_complete()
	publish("session closed")
	await receive("guest left", 90.0)


func guest() -> void:
	if not await then_follows(MISSION):
		return
	await receive("session started", 120.0)
	when("Player 2 searches until Player 1's session shows up")
	var found: bool = false
	for attempt: int in 10:
		if not await press("search", "Search"):
			return
		if await settled("search") < 0:
			return
		if row_button("search", "Player 1", "Join") != null:
			found = true
			break
		await sleep(2.0)
	_begin("then", "the search lists a session hosted by Player 1 on the map Margao, with a Join button")
	if not arrived(found, "no session of Player 1 after 10 searches: %s" % step_summary("search")):
		return
	check("Margao" in table_text("search"), table_text("search"))

	when("Player 2 presses Join in that row")
	if not await press_in_row("search", "Player 1", "Join"):
		return
	await then_step_done("the step says Player 2 joined as Match", "join")
	then("the status line says Player 2 is in Match", "Match is " in extra_text() or "In Match." in extra_text(), extra_text())
	publish("guest joined")
	await receive("session closed", 120.0)

	when("Player 2 presses Leave")
	if not await press("leave", "Leave"):
		return
	await then_step_done("the step says Player 2 left the session", "leave")
	then("the status line says Player 2 is not in a session", "Not in a session." in extra_text(), extra_text())
	await then_complete()
	publish("guest left")
