extends "../../walk.gd"

const TITLE: String = "Send a custom invite: Player 1 sets a payload and sends it, Player 2 accepts it and asks to join, and Player 1 accepts the request"
const MISSION: String = "custom_invites"
const PLAYERS: Dictionary = {"host": "device", "guest": "device"}
const COVERS: Array = ["EOS.CustomInvites.CustomInvitesInterface.set_custom_invite", "EOS.CustomInvites.CustomInvitesInterface.send_custom_invite", "EOS.CustomInvites.CustomInvitesInterface.finalize_invite", "EOS.CustomInvites.CustomInvitesInterface.send_request_to_join", "EOS.CustomInvites.CustomInvitesInterface.accept_request_to_join"]
const TIMEOUT: int = 300


func host() -> void:
	if not await given_partner_signed_in():
		return
	var payload: String = "join:%s" % tag
	when("Player 1 opens Send a custom invite, types a payload of 501 bytes and presses Set payload")
	if not await open_mission(MISSION) or not await fill("payload", "Payload", "x".repeat(501)) or not await press("payload", "Set payload"):
		return
	await then_step_failed("the step says the payload is 501 bytes and EOS takes at most 500", "payload", "The payload is 501 bytes and EOS takes at most 500", 5.0)

	when("Player 1 types a short payload and presses Set payload")
	if not await fill("payload", "Payload", payload) or not await press("payload", "Set payload"):
		return
	await then_step_done("the step shows the payload", "payload", 5.0)
	then_step_says("it is the one typed", "payload", "Payload set: \"%s\"" % payload)
	await receive("guest is waiting", 90.0)

	when("Player 1 presses Send invite")
	if not await press("send", "Send invite"):
		return
	await then_step_done("the step says the invite was sent to Player 2", "send")
	await then_step_done("the next step completes when Player 2 asks to join", "request", 120.0)
	then_step_says("it says Player 2 asked", "request", "Player 2 asked to join you")

	when("Player 1 presses Accept")
	if not await press("respond", "Accept"):
		return
	await then_step_done("the step says the request was accepted", "respond")
	then_step_says("it says Player 2 hears back", "respond", "Accepted the request. Player 2 hears back")
	await then_complete()
	await receive("guest heard back", 150.0)


func guest() -> void:
	if not await then_follows(MISSION):
		return
	await then_step_waiting("Player 2's first step waits for an invite from Player 1", "receive", 10.0)
	publish("guest is waiting")
	await then_step_done("it completes when the invite arrives", "receive", 120.0)
	then_step_says("it shows who sent it and the payload", "receive", "Invite from Player 1 with payload \"join:%s\"" % tag)

	when("Player 2 presses Accept")
	if not await press("handle", "Accept"):
		return
	await then_step_done("the step says the invite was accepted and finalized", "handle", 5.0)

	when("Player 2 presses Send request")
	if not await press("ask", "Send request"):
		return
	await then_step_done("the step says the request went to Player 1", "ask")
	await then_step_done("the last step completes when Player 1 answers", "answer", 120.0)
	then_step_says("it says Player 1 accepted", "answer", "Player 1 accepted your request")
	await then_complete()
	publish("guest heard back")
