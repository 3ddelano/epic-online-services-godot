extends "../../scenario.gd"

const TITLE := "A host invites a player to its session, who rejects the first invite and joins with the second"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HSession.invite_async", "HSessions.query_invites_async", "HSessions.get_session_by_invite_id", "HSessions.reject_invite_async", "HSessions.join_by_invite_async", "HSession.register_players_async", "HSession.leave_async"]
const SESSION_NAME := "E2EInvite"
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _invites: Array[Dictionary] = []


func host() -> void:
	given("the host has an invite-only session")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 2, bucket_id = tag, permission_level = EOS.Sessions.OnlineSessionPermissionLevel.InviteOnly, attributes = {e2e_map = "desert"}})
	if not done(session != null, HSessions):
		return
	cleanup("the host destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	var guest_id: String = await receive_text("guest_id")
	if guest_id == "":
		return
	publish("host_id", HAuth.product_user_id)

	when("the host invites the guest")
	await sleep(2.0)
	then_done("invite_async returns true", await session.invite_async(guest_id), session)
	publish("first_invite_sent")
	if await receive("first_invite_rejected") == null:
		return

	when("the host invites the guest again")
	then_done("invite_async returns true", await session.invite_async(guest_id), session)
	publish("second_invite_sent")
	if await receive("guest_joined") == null:
		return

	when("the host registers the guest and invites it once more")
	then_done("register_players_async returns true", await session.register_players_async(PackedStringArray([guest_id])), session)
	then_failed("invite_async fails with SessionsInviteFailed for a registered player", not await session.invite_async(guest_id), session, "HSession.invite_async", EOS.Result.SessionsInviteFailed)

	when("the host invites an id that is not a product user id")
	then_failed("invite_async fails with InvalidParameters", not await session.invite_async("guest"), session, "HSession.invite_async", EOS.Result.InvalidParameters)
	publish("host_done")
	await receive("guest_done")


func guest() -> void:
	HSessions.session_invite_received.connect(func(invite_id: String, sender: String) -> void: _invites.append({"id": invite_id, "sender": sender}))
	await sleep(2.0)
	publish("guest_id", HAuth.product_user_id)
	var host_id: String = await receive_text("host_id")
	if host_id == "":
		return

	given("the host invited the guest")
	if await receive("first_invite_sent") == null:
		return
	await then_eventually("the guest gets session_invite_received from the host", func() -> bool: return _invite_from(host_id) != "", 40.0)
	var first: String = _invite_from(host_id)
	if first == "":
		return
	await then_eventually("query_invites_async returns the invite", func() -> bool: return first in await HSessions.query_invites_async(), 30.0)
	var invited_to: HSession = HSessions.get_session_by_invite_id(first)
	then("get_session_by_invite_id returns the host's session without joining it", invited_to != null and invited_to.is_owner(host_id) and not invited_to.is_active() and invited_to.get_attribute_value("e2e_map") == "desert", result_of(HSessions))

	when("the guest rejects the invite")
	then_done("reject_invite_async returns true", await HSessions.reject_invite_async(first), HSessions)
	await then_eventually("query_invites_async no longer returns it", func() -> bool: return not first in await HSessions.query_invites_async(), 20.0)
	_invites.clear()
	publish("first_invite_rejected")

	given("the host invited the guest again")
	if await receive("second_invite_sent") == null:
		return
	await then_eventually("the guest gets a second invite", func() -> bool: return _invite_from(host_id) != "", 40.0)
	var second: String = _invite_from(host_id)
	if second == "":
		return

	when("the guest joins with the invite")
	var session: HSession = await HSessions.join_by_invite_async(second, SESSION_NAME)
	if not then_done("join_by_invite_async returns the invite-only session", session != null, HSessions):
		return
	cleanup("the guest leaves the session", func() -> bool: return not session.is_active() or await session.leave_async())
	then("the session is active under the local name and the host owns it", session.is_active() and session.session_name == SESSION_NAME and session.is_owner(host_id) and HSessions.get_session(SESSION_NAME) == session)
	await then_eventually("joining deleted the invite", func() -> bool: return not second in await HSessions.query_invites_async(), 20.0)
	publish("guest_joined")

	when("the guest rejects an empty invite id")
	then_failed("reject_invite_async fails with InvalidParameters", not await HSessions.reject_invite_async(""), HSessions, "HSessions.reject_invite_async", EOS.Result.InvalidParameters)

	when("the guest rejects an invite id EOS does not know")
	then_failed("reject_invite_async fails with NotFound", not await HSessions.reject_invite_async(UNKNOWN_ID), HSessions, "HSessions.reject_invite_async", EOS.Result.NotFound)

	when("the guest reads the session of an invite id EOS does not know")
	then("get_session_by_invite_id returns null and reports the failure", HSessions.get_session_by_invite_id(UNKNOWN_ID) == null and HSessions.last_result != EOS.Result.Success, result_of(HSessions))
	if await receive("host_done") == null:
		return

	when("the guest leaves the session")
	then_done("leave_async returns true", await session.leave_async(), session)
	publish("guest_done")


func _invite_from(sender: String) -> String:
	for invite: Dictionary in _invites:
		if invite.sender == sender:
			return invite.id
	return ""
