extends "../../walk.gd"

const TITLE: String = "Invite and join: when Player 2 walks away after joining, Player 1 is told, invites again and Player 2 joins again"
const MISSION: String = "invite_join"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.Lobby.LobbyInterface.send_invite", "EOS.Lobby.LobbyInterface.join_lobby", "EOS.Lobby.LobbyInterface.leave_lobby"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	when("Player 1 opens Invite and join, creates a lobby and sends the invite")
	if not await open_mission(MISSION) or not await press("create", "Create lobby"):
		return
	if not await then_step_done("the lobby is created", "create") or not await press("invite", "Send invite"):
		return
	await then_step_done("Player 2 joins", "joined", 120.0)
	publish("joined once")

	when("Player 2 opens another mission, which leaves the lobby")
	await then_step_failed("Player 1's step says Player 2 left and to send the invite again", "joined", "Player 2 left the lobby. Send the invite again to bring them back", 90.0)
	then_equal("the invite step is open again", step_state("invite"), STEP_ACTIVE)
	then("the members table shows only Player 1", not "Player 2" in extra_text(), extra_text())

	when("Player 1 presses Send invite again")
	if not await press("invite", "Send invite"):
		return
	await then_step_done("the invite is sent", "invite")
	publish("invited again")
	await then_step_done("Player 2 joins again", "joined", 120.0)
	publish("joined twice")


func guest() -> void:
	if not await then_follows(MISSION):
		return
	await then_step_done("the invite arrives at Player 2", "receive", 120.0)
	when("Player 2 presses Join")
	if not await press("join", "Join"):
		return
	await then_step_done("Player 2 is in the lobby", "join")
	await receive("joined once", 90.0)

	when("Player 2 opens Host a lobby instead")
	if not await open_mission("host_lobby"):
		return
	await receive("invited again", 150.0)

	when("Player 2 comes back to Invite and join")
	if not await open_mission(MISSION):
		return
	await then_step_done("the new invite is found when the page opens, without waiting for another one", "receive", 60.0)
	when("Player 2 presses Join")
	if not await press("join", "Join"):
		return
	await then_step_done("Player 2 is in the lobby again", "join")
	await receive("joined twice", 90.0)
