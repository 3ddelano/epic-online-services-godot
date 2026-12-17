extends "../../scenario.gd"

const TITLE := "A session emits left once with the reason when it is left, destroyed or the player logs out, and is unusable afterwards"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HSession.leave_async", "HSession.destroy_async", "HSession.is_active", "HSession.is_owner", "HSession.update_async", "HSession.start_async", "HSession.end_async", "HSession.set_attribute", "HSession.refresh_async", "HSessions.get_session", "HSessions.join_async", "HSessions.search_by_session_id_async", "HAuth.logout_async"]
const NAMES: Array[String] = ["E2ELeaveA", "E2ELeaveB", "E2ELeaveC"]

var _reasons: Dictionary = {}


func host() -> void:
	given("the host has three sessions")
	var sessions: Array[HSession] = []
	for index: int in 3:
		var session: HSession = await HSessions.create_session_async(NAMES[index], {max_players = 2, bucket_id = tag})
		if not done(session != null, HSessions):
			return
		cleanup("the host destroys a session", func() -> bool: return not session.is_active() or await session.destroy_async())
		_watch(session, index)
		sessions.append(session)
	then_failed("a second session under a name in use fails with SessionsSessionAlreadyExists", await HSessions.create_session_async(NAMES[0], {bucket_id = tag}) == null, HSessions, "HSessions.create_session_async", EOS.Result.SessionsSessionAlreadyExists)
	publish("session_ids", sessions.map(func(session: HSession) -> String: return session.session_id))
	if await receive("guest_joined") == null:
		return

	when("the host leaves the first session, which it owns")
	then_done("leave_async returns true", await sessions[0].leave_async(), sessions[0])
	then_equal("it emitted left once with DESTROYED, since leaving destroys the owner's session", _reasons.get(0), [HSession.LeaveReason.DESTROYED])
	then_quiet("HSessions no longer has it", not sessions[0].is_active() and HSessions.get_session(NAMES[0]) == null, HSessions, EOS.Result.NotFound)

	when("the host goes on using the session it left")
	then_failed("leave_async fails with InvalidState", not await sessions[0].leave_async(), sessions[0], "HSession.leave_async", EOS.Result.InvalidState)
	then_failed("destroy_async fails with InvalidState", not await sessions[0].destroy_async(), sessions[0], "HSession.destroy_async", EOS.Result.InvalidState)
	then_failed("update_async fails with InvalidState", not await sessions[0].update_async(), sessions[0], "HSession.update_async", EOS.Result.InvalidState)
	then_failed("start_async fails with InvalidState", not await sessions[0].start_async(), sessions[0], "HSession.start_async", EOS.Result.InvalidState)
	then_failed("end_async fails with InvalidState", not await sessions[0].end_async(), sessions[0], "HSession.end_async", EOS.Result.InvalidState)
	then_failed("set_attribute fails with InvalidState", not sessions[0].set_attribute("e2e_map", "city"), sessions[0], "HSession.set_attribute", EOS.Result.InvalidState)

	when("the host destroys the second session")
	then_done("destroy_async returns true", await sessions[1].destroy_async(), sessions[1])
	then_equal("it emitted left once with DESTROYED", _reasons.get(1), [HSession.LeaveReason.DESTROYED])
	publish("two_destroyed")
	if await receive("guest_checked") == null:
		return

	when("the host logs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("the third session emitted left once", (_reasons.get(2, []) as Array).size(), 1)
	then("it is no longer active", not sessions[2].is_active())
	publish("host_done")


func guest() -> void:
	var ids: Variant = await receive("session_ids")
	if not ids is Array:
		return
	given("the guest joined the host's first two sessions")
	var sessions: Array[HSession] = []
	for index: int in 2:
		var search := {"found": null}
		var session_id: String = ids[index]
		var id_search := func() -> bool:
			var results: Array[HSession] = await HSessions.search_by_session_id_async(session_id)
			search.found = null if results.is_empty() else results[0]
			return search.found != null
		if not await then_eventually("the guest finds session %d by its id" % (index + 1), id_search, 40.0, "search indexes lag a few seconds"):
			return
		var found: HSession = search.found
		if index == 0:
			then_failed("leaving the search result fails with InvalidState", not await found.leave_async(), found, "HSession.leave_async", EOS.Result.InvalidState)
		var session: HSession = await HSessions.join_async(found, NAMES[index])
		if not done(session != null, HSessions):
			return
		cleanup("the guest leaves a session", func() -> bool: return not session.is_active() or await session.leave_async())
		_watch(session, index)
		sessions.append(session)
	publish("guest_joined")

	given("the host destroyed both sessions")
	if await receive("two_destroyed") == null:
		return
	var gone := func() -> bool:
		return (await HSessions.search_by_session_id_async(ids[0])).is_empty() and (await HSessions.search_by_session_id_async(ids[1])).is_empty()
	await then_eventually("a search by id no longer finds them", gone, 30.0)
	then_failed("refresh_async fails with NotFound for the first", not await sessions[0].refresh_async(), sessions[0], "HSession.refresh_async", EOS.Result.NotFound)
	then_failed("and for the second", not await sessions[1].refresh_async(), sessions[1], "HSession.refresh_async", EOS.Result.NotFound)
	then("neither emitted left for the guest, since EOS does not tell other players", _reasons.is_empty() and sessions[0].is_active(), str(_reasons))

	when("the guest leaves the first session")
	then_done("leave_async returns true", await sessions[0].leave_async(), sessions[0])
	then_equal("it emitted left once with LEFT", _reasons.get(0), [HSession.LeaveReason.LEFT])
	then_quiet("HSessions no longer has it", HSessions.get_session(NAMES[0]) == null, HSessions, EOS.Result.NotFound)

	when("the guest logs out while in the second session")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("the second session emitted left once with LEFT", _reasons.get(1), [HSession.LeaveReason.LEFT])
	publish("guest_checked")
	await receive("host_done")


func _watch(session: HSession, index: int) -> void:
	session.left.connect(func(reason: HSession.LeaveReason) -> void: _reasons[index] = _reasons.get(index, []) + [reason])
