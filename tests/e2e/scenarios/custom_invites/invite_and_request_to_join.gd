extends "../../scenario.gd"

const TITLE := "A player sends another a custom invite with a payload, and the other asks to join and is accepted, then rejected"
const PLAYERS := {"sender": "device", "receiver": "device"}
const COVERS := ["EOS.CustomInvites.CustomInvitesInterface.set_custom_invite", "EOS.CustomInvites.CustomInvitesInterface.send_custom_invite", "EOS.CustomInvites.CustomInvitesInterface.finalize_invite", "EOS.CustomInvites.CustomInvitesInterface.send_request_to_join", "EOS.CustomInvites.CustomInvitesInterface.accept_request_to_join", "EOS.CustomInvites.CustomInvitesInterface.reject_request_to_join"]

var _invites: Array[Dictionary] = []
var _requests: Array[Dictionary] = []
var _responses: Array[Dictionary] = []


func sender() -> void:
	IEOS.custom_invites_interface_request_to_join_received.connect(func(data: Dictionary) -> void: _requests.append(data))
	await sleep(2.0)
	publish("sender_id", HAuth.product_user_id)
	var receiver_id: String = await receive_text("receiver_id")
	if receiver_id == "":
		return

	when("the sender sets a payload of this run and sends a custom invite to the receiver")
	var set_opts := EOS.CustomInvites.SetCustomInviteOptions.new()
	set_opts.payload = "party:" + tag
	then_equal("set_custom_invite returns Success", EOS.CustomInvites.CustomInvitesInterface.set_custom_invite(set_opts), EOS.Result.Success)
	var send_opts := EOS.CustomInvites.SendCustomInviteOptions.new()
	send_opts.target_user_ids = PackedStringArray([receiver_id])
	var sent: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.send_custom_invite(send_opts).completed
	then("send_custom_invite completes with Success", EOS.is_success(sent), EOS.result_str(sent.result_code))
	publish("invite_sent")

	when("the sender sends a custom invite to nobody")
	var empty: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.send_custom_invite(EOS.CustomInvites.SendCustomInviteOptions.new()).completed
	then("send_custom_invite completes with a failure and only a result_code", not EOS.is_success(empty), EOS.result_str(empty.result_code))

	given("the receiver asked to join, twice")
	for index: int in 2:
		if await receive("request_sent_%d" % index) == null:
			return
		await then_eventually("the sender gets request_to_join_received from the receiver", func() -> bool: return _requests.size() == index + 1 and _requests[index].from_user_id == receiver_id, 40.0)
		if index == 0:
			when("the sender accepts the first request")
			var accept_opts := EOS.CustomInvites.AcceptRequestToJoinOptions.new()
			accept_opts.target_user_id = receiver_id
			var accepted: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.accept_request_to_join(accept_opts).completed
			then("accept_request_to_join completes with Success", EOS.is_success(accepted), EOS.result_str(accepted.result_code))
		else:
			when("the sender rejects the second request")
			var reject_opts := EOS.CustomInvites.RejectRequestToJoinOptions.new()
			reject_opts.target_user_id = receiver_id
			var rejected: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.reject_request_to_join(reject_opts).completed
			then("reject_request_to_join completes with Success", EOS.is_success(rejected), EOS.result_str(rejected.result_code))
		publish("answered_%d" % index)
	await receive("receiver_done")


func receiver() -> void:
	IEOS.custom_invites_interface_custom_invite_received.connect(func(data: Dictionary) -> void: _invites.append(data))
	IEOS.custom_invites_interface_request_to_join_response_received.connect(func(data: Dictionary) -> void: _responses.append(data))
	await sleep(2.0)
	publish("receiver_id", HAuth.product_user_id)
	var sender_id: String = await receive_text("sender_id")
	if sender_id == "":
		return

	given("the sender sent a custom invite")
	if await receive("invite_sent") == null:
		return
	if not await then_eventually("the receiver gets custom_invite_received", func() -> bool: return not _invites.is_empty(), 40.0):
		return
	var invite: Dictionary = _invites[0]
	then("it carries the sender's payload, the sender's id as target_user_id and an invite id", invite.get("payload") == "party:" + tag and invite.get("target_user_id") == sender_id and str(invite.get("custom_invite_id", "")) != "")
	await sleep(1.0)
	then_equal("the signal was emitted once", _invites.size(), 1)

	when("the receiver finalizes the invite")
	var finalize_opts := EOS.CustomInvites.FinalizeInviteOptions.new()
	finalize_opts.target_user_id = sender_id
	finalize_opts.custom_invite_id = invite.custom_invite_id
	finalize_opts.processing_result = EOS.Result.Success
	then_equal("finalize_invite returns Success", EOS.CustomInvites.CustomInvitesInterface.finalize_invite(finalize_opts), EOS.Result.Success)

	for index: int in 2:
		when("the receiver asks the sender to join, %s" % ("a first time" if index == 0 else "a second time"))
		var request_opts := EOS.CustomInvites.SendRequestToJoinOptions.new()
		request_opts.target_user_id = sender_id
		var requested: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.send_request_to_join(request_opts).completed
		then("send_request_to_join completes with Success", EOS.is_success(requested), EOS.result_str(requested.result_code))
		publish("request_sent_%d" % index)
		if await receive("answered_%d" % index) == null:
			return
		await then_eventually("the receiver gets request_to_join_response_received", func() -> bool: return _responses.size() == index + 1, 40.0)
		if _responses.size() <= index:
			return
		var expected: EOS.CustomInvites.RequestToJoinResponse = EOS.CustomInvites.RequestToJoinResponse.Accepted if index == 0 else EOS.CustomInvites.RequestToJoinResponse.Rejected
		then_equal("the response is %s" % EOS.CustomInvites.RequestToJoinResponse.find_key(expected), _responses[index].get("response"), expected)
		then("it names the sender as from_user_id", _responses[index].get("from_user_id") == sender_id)
	publish("receiver_done")
