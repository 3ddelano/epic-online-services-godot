extends "../../walk.gd"

const TITLE: String = "Invite and join: Player 1 creates a lobby and invites Player 2, who joins, sees the map change, becomes the owner and leaves"
const MISSION: String = "invite_join"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.Lobby.LobbyInterface.send_invite", "EOS.Lobby.LobbyInterface.join_lobby", "EOS.Lobby.LobbyInterface.promote_member", "EOS.Lobby.LobbyInterface.leave_lobby", "EOS.Lobby.LobbyInterface.query_invites"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	when("Player 1 opens Invite and join and presses Create lobby")
	if not await open_mission(MISSION) or not await press("create", "Create lobby"):
		return
	if not await then_step_done("the step says the lobby was created", "create"):
		return
	then("the members table shows Player 1 as the owner", "Player 1 (you) | Owner" in extra_text(), extra_text())

	when("Player 1 presses Send invite")
	if not await press("invite", "Send invite"):
		return
	await then_step_done("the step says the invite was sent to Player 2", "invite")
	await then_step_done("the next step completes when Player 2 joins", "joined", 90.0)
	then_step_says("it names the notification and Player 2", "joined", "lobby_member_status_received: Player 2 joined")
	await then_eventually("the members table shows both players", func() -> bool: return "Player 2 | Member" in extra_text(), 15.0, extra_text())

	when("Player 1 picks the map NewYork and presses Update lobby")
	if not await choose("map", "Map", "NewYork") or not await press("map", "Update lobby"):
		return
	await then_step_done("the step says the map changed and Player 2 is told", "map")
	then_step_says("it names the map", "map", "Map is now NewYork")
	await receive("guest saw the map", 90.0)

	when("Player 1 presses Promote")
	if not await press("promote", "Promote"):
		return
	await then_step_done("the step says Player 2 is the owner now", "promote")
	then_step_says("it names Player 2", "promote", "Player 2 is the owner now")
	await then_eventually("the members table shows Player 2 as the owner", func() -> bool: return "Player 2 | Owner" in extra_text(), 15.0, extra_text())
	await then_complete()
	publish("host done")
	await receive("guest left", 90.0)


func guest() -> void:
	if not await then_follows(MISSION):
		return
	await then_step_done("Player 2's first step completes when the invite arrives", "receive", 120.0)
	then_step_says("it says the invite is from Player 1", "receive", "Invite from Player 1 to lobby")

	when("Player 2 presses Join")
	if not await press("join", "Join"):
		return
	await then_step_done("the step says Player 2 is in the lobby", "join")
	await then_step_done("the next step completes when Player 1 changes the map", "see_map", 90.0)
	then_step_says("it names the notification and the new map", "see_map", "lobby_update_received: map is now NewYork")
	publish("guest saw the map")
	await then_step_done("the next step completes when Player 1 promotes Player 2", "owner", 90.0)
	then_step_says("it says Player 2 was promoted", "owner", "you were promoted")
	then("the members table shows Player 2 as the owner", "Player 2 (you) | Owner" in extra_text(), extra_text())
	await receive("host done", 60.0)

	when("Player 2 presses Leave")
	if not await press("leave", "Leave"):
		return
	await then_step_done("the step says Player 2 left", "leave")
	await then_complete()
	publish("guest left")
