extends "../../scenario.gd"

const TITLE := "A host creates a session, a guest finds and joins it and the host registers the guest"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HSessions.create_session_async", "HSessions.get_session", "HSessions.search_by_bucket_id_async", "HSessions.join_async", "HSession.is_owner", "HSession.is_active", "HSession.get_attribute_value", "HSession.register_players_async", "HSession.unregister_players_async", "HSession.leave_async", "HSession.destroy_async"]
const SESSION_NAME := "E2EMatch"


func host() -> void:
	when("the host creates a session for two players in a bucket of this run")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 2, bucket_id = tag, attributes = {e2e_map = "desert"}})
	if not done(session != null, HSessions):
		return
	cleanup("the host destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	then("the session is active and the host owns it", session.is_active() and session.is_owner())
	then_equal("it has two slots", session.max_players, 2)
	then("HSessions returns it by its local name", HSessions.get_session(SESSION_NAME) == session)
	publish("session_id", session.session_id)

	given("the guest joined the session")
	var guest_id: String = await receive_text("guest_joined")
	if guest_id == "":
		return

	when("the host registers the guest")
	var ids := PackedStringArray([guest_id])
	then_done("register_players_async returns true", await session.register_players_async(ids), session)
	then("the guest is a registered player", guest_id in session.registered_players)
	then_equal("one slot is left", session.open_slots, 1)

	when("the host unregisters the guest")
	then_done("unregister_players_async returns true", await session.unregister_players_async(ids), session)
	then("the guest is no longer registered", not guest_id in session.registered_players)
	then_equal("both slots are open again", session.open_slots, 2)
	publish("host_done")
	await receive("guest_done")

	when("the host destroys the session")
	then_done("destroy_async returns true", await session.destroy_async(), session)
	then("the session is no longer active", not session.is_active())


func guest() -> void:
	var session_id: String = await receive_text("session_id")
	if session_id == "":
		return

	when("the guest searches the bucket")
	var search := {"found": null}
	var bucket_search := func() -> bool:
		for candidate: HSession in await HSessions.search_by_bucket_id_async(tag):
			if candidate.session_id == session_id:
				search.found = candidate
		return search.found != null
	await then_eventually("the search finds the session", bucket_search, 40.0, "search indexes lag a few seconds")
	if search.found == null:
		return
	var found: HSession = search.found
	then_equal("the result has the host's attribute", found.get_attribute_value("e2e_map"), "desert")

	when("the guest joins the session")
	var session: HSession = await HSessions.join_async(found, SESSION_NAME)
	if not done(session != null, HSessions):
		return
	cleanup("the guest leaves the session", func() -> bool: return not session.is_active() or await session.leave_async())
	then("the session is active for the guest", session.is_active())
	then("the guest does not own it", not session.is_owner())
	publish("guest_joined", HAuth.product_user_id)
	if await receive("host_done") == null:
		return

	when("the guest leaves the session")
	then_done("leave_async returns true", await session.leave_async(), session)
	then("the session is no longer active for the guest", not session.is_active())
	publish("guest_done")
