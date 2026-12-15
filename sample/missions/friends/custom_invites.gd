extends Mission

const MAX_PAYLOAD_BYTES := 500

var _payload: LineEdit
var _request_from := ""
var _invite := {}


func lead() -> String:
	return "Custom invites carry your own payload (a lobby ID, a party code, a map) from one player to another, with no lobby or session needed. Player 2 can also ask to join you, and you answer."


func guest_lead() -> String:
	return "You are Player 2. Player 1 sends you an invite with a payload; you handle it, then ask to join Player 1 and wait for their answer."


func how_it_works() -> String:
	return "The sender sets one payload string with [b]set_custom_invite[/b], then sends it to one or more product users with [b]send_custom_invite[/b]. The receiver gets [code]custom_invite_received[/code] with the payload and an invite ID. When the game has acted on it, it calls [b]finalize_invite[/b] so the SDK can clean it up.\n\nRequest to join goes the other way: a player calls [b]send_request_to_join[/b], the target gets [code]request_to_join_received[/code] and answers with [b]accept_request_to_join[/b] or [b]reject_request_to_join[/b], and the asker gets [code]request_to_join_response_received[/code].\n\nThe payload is yours to define. Keep it short and treat what you receive as untrusted input."


func docs() -> Array:
	return [
		["Custom Invites interface", "https://dev.epicgames.com/docs/game-services/custom-invites"],
	]


func build() -> void:
	var payload := add_step("payload", "Set the invite payload", "This string travels with every invite you send until you change it.")
	_payload = text_input("Payload", "join:playground-lobby")
	payload.add_body(field("Payload", _payload))
	payload.add_action("Set payload", _set_payload, true)
	payload.repeatable = true

	var send := add_step("send", "Send it to Player 2", "Send the invite to the player in the other window.")
	send.add_action("Send invite", _send_invite, true)
	send.repeatable = true

	add_step("request", "Get a request to join", "In Player 2's window, finish their steps. Their request to join you arrives here.")

	var respond := add_step("respond", "Answer the request", "Accept or reject Player 2's request.")
	respond.add_action("Accept", _respond.bind(true), true)
	respond.add_action("Reject", _respond.bind(false))


func build_guest() -> void:
	add_step("receive", "Receive the invite", "Player 1 sends you an invite from their window.")

	var handle := add_step("handle", "Handle the invite", "Act on the payload, then finalize the invite so the SDK can clean it up.")
	handle.add_action("Accept", _finalize.bind(true), true)
	handle.add_action("Decline", _finalize.bind(false))

	var ask := add_step("ask", "Ask to join Player 1", "Send Player 1 a request to join their game.")
	ask.add_action("Send request", _send_request, true)

	add_step("answer", "Hear back", "Player 1 accepts or rejects your request in their window.")


func on_start() -> void:
	#region request
	IEOS.custom_invites_interface_request_to_join_received.connect(_on_request_received)
	#endregion
	#region receive
	IEOS.custom_invites_interface_custom_invite_received.connect(_on_invite_received)
	#endregion
	#region answer
	IEOS.custom_invites_interface_request_to_join_response_received.connect(_on_response_received)
	#endregion
	if guest:
		waiting("receive", "Waiting for an invite from Player 1…")


func cleanup() -> void:
	for pair in [
		[IEOS.custom_invites_interface_request_to_join_received, _on_request_received],
		[IEOS.custom_invites_interface_custom_invite_received, _on_invite_received],
		[IEOS.custom_invites_interface_request_to_join_response_received, _on_response_received],
	]:
		if pair[0].is_connected(pair[1]):
			pair[0].disconnect(pair[1])


func _set_payload() -> void:
	#region payload
	var opts := EOS.CustomInvites.SetCustomInviteOptions.new()
	opts.payload = _payload.text
	var result := EOS.CustomInvites.CustomInvitesInterface.set_custom_invite(opts)
	#endregion
	record("set_custom_invite", result)
	if ok(result):
		done("payload", "Payload set: \"%s\"" % _payload.text)
	elif result == EOS.Result.InvalidParameters and opts.payload.to_utf8_buffer().size() > MAX_PAYLOAD_BYTES:
		failed("payload", "Failed: InvalidParameters. The payload is %d bytes and EOS takes at most %d. Shorten it and set it again." % [opts.payload.to_utf8_buffer().size(), MAX_PAYLOAD_BYTES])
	else:
		failed("payload", result)


func _send_invite() -> void:
	var target := partner_user_id()
	if target == "":
		failed("send", "Add Player 2 from the top bar and wait for them to sign in, then send again.")
		return
	waiting("send", "Sending…")
	#region send
	var opts := EOS.CustomInvites.SendCustomInviteOptions.new()
	opts.target_user_ids = [target]
	var ret: Dictionary = await track(EOS.CustomInvites.CustomInvitesInterface.send_custom_invite(opts), "send_custom_invite").completed
	#endregion
	if ok(ret):
		done("send", "Sent to %s. It shows up in their window." % partner_name())
		if not is_step_done("request"):
			waiting("request", "Waiting for %s to ask to join…" % partner_name())
	else:
		failed("send", ret)


func _on_request_received(data: Dictionary) -> void:
	if guest:
		return
	_request_from = data.get("from_user_id", "")
	done("request", "%s asked to join you." % who(_request_from))
	toast("%s asked to join you." % who(_request_from))


func _respond(accept: bool) -> void:
	if _request_from == "":
		failed("respond", "No request yet. Wait for Player 2 to ask to join.")
		return
	waiting("respond", "Answering…")
	var ret: Dictionary
	#region respond
	if accept:
		var opts := EOS.CustomInvites.AcceptRequestToJoinOptions.new()
		opts.target_user_id = _request_from
		ret = await track(EOS.CustomInvites.CustomInvitesInterface.accept_request_to_join(opts), "accept_request_to_join").completed
	else:
		var opts := EOS.CustomInvites.RejectRequestToJoinOptions.new()
		opts.target_user_id = _request_from
		ret = await track(EOS.CustomInvites.CustomInvitesInterface.reject_request_to_join(opts), "reject_request_to_join").completed
	#endregion
	if ok(ret):
		done("respond", "%s the request. %s hears back in their window." % ["Accepted" if accept else "Rejected", who(_request_from)])
	else:
		failed("respond", ret)


func _on_invite_received(data: Dictionary) -> void:
	if not guest:
		return
	_invite = data
	step("handle").set_state(StepRow.State.TODO)
	done("receive", "Invite from %s with payload \"%s\"." % [who(data.get("target_user_id", "")), data.get("payload", "")])
	toast("Custom invite from %s" % who(data.get("target_user_id", "")))


func _finalize(accept: bool) -> void:
	if _invite.is_empty():
		failed("handle", "No invite yet. Send one from Player 1's window first.")
		return
	#region handle
	var opts := EOS.CustomInvites.FinalizeInviteOptions.new()
	opts.target_user_id = _invite.target_user_id
	opts.custom_invite_id = _invite.custom_invite_id
	opts.processing_result = EOS.Result.Success if accept else EOS.Result.Canceled
	var result := EOS.CustomInvites.CustomInvitesInterface.finalize_invite(opts)
	#endregion
	record("finalize_invite", result)
	if ok(result):
		_invite = {}
		done("handle", "%s and finalized the invite." % ["Accepted" if accept else "Declined"])
	else:
		failed("handle", result)


func _send_request() -> void:
	var target := partner_user_id()
	if target == "":
		failed("ask", "Player 1 is not signed in. Check their window.")
		return
	waiting("ask", "Sending request…")
	#region ask
	var opts := EOS.CustomInvites.SendRequestToJoinOptions.new()
	opts.target_user_id = target
	var ret: Dictionary = await track(EOS.CustomInvites.CustomInvitesInterface.send_request_to_join(opts), "send_request_to_join").completed
	#endregion
	if ok(ret):
		done("ask", "Request sent to %s." % partner_name())
		if not is_step_done("answer"):
			waiting("answer", "Waiting for %s to answer…" % partner_name())
	else:
		failed("ask", ret)


func _on_response_received(data: Dictionary) -> void:
	if not guest:
		return
	var accepted: bool = int(data.get("response", 1)) == EOS.CustomInvites.RequestToJoinResponse.Accepted
	done("answer", "%s %s your request." % [who(data.get("from_user_id", "")), "accepted" if accepted else "rejected"])
	toast("Request to join %s" % ("accepted" if accepted else "rejected"))
