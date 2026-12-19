extends "../../scenario.gd"

const TITLE := "A started session without join in progress is hidden and closed to new players until it ends"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HSessions.create_session_async", "HSession.start_async", "HSession.end_async", "HSession.register_players_async", "HSession.unregister_players_async", "HSession.refresh_async", "HSessions.search_by_bucket_id_async", "HSessions.search_by_session_id_async", "HSessions.join_async", "HSession.leave_async"]
const SESSION_NAME := "E2EProgress"
const STRANGER := "0123456789abcdef0123456789abcdef"


func host() -> void:
	given("the host has a session for two players that does not allow joins in progress")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 2, bucket_id = tag, allow_join_in_progress = false})
	if not done(session != null, HSessions):
		return
	cleanup("the host destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	then("the session reports the setting and is pending", not session.allow_join_in_progress and session.state == EOS.Sessions.OnlineSessionState.Pending, str(session.state))
	publish("session_id", session.session_id)
	if await receive("guest_found_it") == null:
		return

	when("the host registers itself and starts the session")
	var me := PackedStringArray([HAuth.product_user_id])
	then_done("register_players_async returns true", await session.register_players_async(me), session)
	then_done("registering the same player again returns true", await session.register_players_async(me), session)
	then_done("start_async returns true", await session.start_async(), session)
	then_equal("the session is in progress", session.state, EOS.Sessions.OnlineSessionState.InProgress)
	then_failed("starting it again fails", not await session.start_async(), session, "HSession.start_async", session.last_result)

	when("the host registers another player after the start")
	then_failed("register_players_async fails with SessionsSessionInProgress", not await session.register_players_async(PackedStringArray([STRANGER])), session, "HSession.register_players_async", EOS.Result.SessionsSessionInProgress)
	then_equal("the rejected call registered nobody", session.registered_players.size(), 1)
	then_done("the host refreshes the session", await session.refresh_async(), session)
	then_equal("the rejected registration took no slot", session.open_slots, 1)
	then_failed("an empty list fails with InvalidParameters", not await session.register_players_async(PackedStringArray()), session, "HSession.register_players_async", EOS.Result.InvalidParameters)
	then_failed("an id that is not a product user id fails with InvalidParameters", not await session.register_players_async(PackedStringArray(["guest"])), session, "HSession.register_players_async", EOS.Result.InvalidParameters)
	publish("started")
	if await receive("guest_turned_away") == null:
		return

	when("the host ends the session")
	then_done("end_async returns true", await session.end_async(), session)
	then_equal("the session has ended", session.state, EOS.Sessions.OnlineSessionState.Ended)
	publish("ended")
	if await receive("guest_joined") == null:
		return

	when("the host fills the session")
	var guest_id: String = await receive_text("guest_id")
	then_done("registering the guest returns true", await session.register_players_async(PackedStringArray([guest_id])), session)
	then_equal("both players are registered", session.registered_players.size(), 2)
	then_equal("no slot is open", session.open_slots, 0)
	then_failed("registering a third player fails with SessionsTooManyPlayers", not await session.register_players_async(PackedStringArray([STRANGER])), session, "HSession.register_players_async", EOS.Result.SessionsTooManyPlayers)
	then_done("unregistering a player who was not registered returns true", await session.unregister_players_async(PackedStringArray([STRANGER])), session)
	then_done("unregistering both players returns true", await session.unregister_players_async(PackedStringArray([guest_id, HAuth.product_user_id])), session)
	then("nobody is registered", session.registered_players.is_empty())
	then_equal("both slots are open", session.open_slots, 2)
	publish("host_done")


func guest() -> void:
	var session_id: String = await receive_text("session_id")
	if session_id == "":
		return
	given("the session is not started yet")
	await then_eventually("the guest finds it in the bucket", func() -> bool: return _find(await HSessions.search_by_bucket_id_async(tag), session_id) != null, 40.0, "search indexes lag a few seconds")
	publish("guest_found_it")

	given("the host started the session")
	if await receive("started") == null:
		return
	await then_eventually("the bucket search no longer finds it", func() -> bool: return _find(await HSessions.search_by_bucket_id_async(tag), session_id) == null and HSessions.last_result == EOS.Result.Success, 40.0)
	var by_id := {"found": null}
	var id_search := func() -> bool:
		by_id.found = _find(await HSessions.search_by_session_id_async(session_id), session_id)
		return by_id.found != null
	if not await then_eventually("a search by its id still does", id_search, 40.0):
		return
	then_equal("the search result shows one slot open", by_id.found.open_slots, 1)

	when("the guest, who was not registered before the start, joins it")
	var refused: HSession = await HSessions.join_async(by_id.found, SESSION_NAME)
	then_failed("join_async fails with SessionsSessionInProgress", refused == null, HSessions, "HSessions.join_async", EOS.Result.SessionsSessionInProgress)
	then_quiet("the guest is in no session", HSessions.get_session(SESSION_NAME) == null, HSessions, EOS.Result.NotFound)
	publish("guest_turned_away")

	given("the host ended the session")
	if await receive("ended") == null:
		return
	var back := {"found": null}
	var bucket_search := func() -> bool:
		back.found = _find(await HSessions.search_by_bucket_id_async(tag), session_id)
		return back.found != null
	if not await then_eventually("the bucket search finds it again", bucket_search, 60.0, "search indexes lag a few seconds"):
		return

	when("the guest joins it")
	var session: HSession = await HSessions.join_async(back.found, SESSION_NAME)
	if not then_done("join_async returns the session", session != null, HSessions):
		return
	cleanup("the guest leaves the session", func() -> bool: return not session.is_active() or await session.leave_async())
	publish("guest_id", HAuth.product_user_id)
	publish("guest_joined")

	when("the guest joins the same session again under another name")
	then_failed("join_async fails with SessionsSessionAlreadyExists", await HSessions.join_async(back.found, SESSION_NAME + "Again") == null, HSessions, "HSessions.join_async", EOS.Result.SessionsSessionAlreadyExists)
	await receive("host_done")


func _find(results: Array[HSession], session_id: String) -> HSession:
	for candidate: HSession in results:
		if candidate.session_id == session_id:
			return candidate
	return null
