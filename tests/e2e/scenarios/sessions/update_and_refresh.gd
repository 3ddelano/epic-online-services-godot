extends "../../scenario.gd"

const TITLE := "The host changes a session's attributes and settings, and a guest sees them after a refresh"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HSession.set_attribute", "HSession.remove_attribute", "HSession.get_attribute", "HSession.get_attribute_value", "HSession.update_async", "HSession.refresh_async", "HSessions.search_by_session_id_async", "HSessions.join_async", "HSession.destroy_async"]
const SESSION_NAME := "E2EUpdate"


func host() -> void:
	given("the host has a session for two players with a map attribute")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 2, bucket_id = tag, attributes = {e2e_map = "desert"}})
	if not done(session != null, HSessions):
		return
	cleanup("the host destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	var updates := {"count": 0}
	session.updated.connect(func() -> void: updates.count += 1)
	publish("session_id", session.session_id)
	if await receive("guest_joined") == null:
		return

	when("the host changes the map, adds a round number, raises the size to three and sends the update")
	then("set_attribute takes the map", session.set_attribute("e2e_map", "forest"), result_of(session))
	then("set_attribute takes the round", session.set_attribute("e2e_round", 3), result_of(session))
	then_equal("the session still has the old map before update_async", session.get_attribute_value("e2e_map"), "desert")
	session.max_players = 3
	session.allow_invites = false
	then_done("update_async returns true", await session.update_async(), session)
	then("the host's session has the new map, the round as an int and three slots", session.get_attribute_value("e2e_map") == "forest" and session.get_attribute_value("e2e_round") == 3 and session.max_players == 3 and not session.allow_invites)
	then("updated was emitted", updates.count > 0)
	var round_attribute: Dictionary = session.get_attribute("E2E_ROUND")
	then("get_attribute finds it whatever the case of the key, as an advertised attribute", round_attribute.get("advertisement_type", -1) == EOS.Sessions.SessionAttributeAdvertisementType.Advertise)
	publish("first_update")
	if await receive("guest_saw_first") == null:
		return

	when("the host removes the round and sends the update")
	then("remove_attribute takes the key", session.remove_attribute("e2e_round"), result_of(session))
	then_done("update_async returns true", await session.update_async(), session)
	then("the session no longer has the round", session.get_attribute("e2e_round").is_empty())
	publish("second_update")
	if await receive("guest_saw_second") == null:
		return

	when("the host sets an attribute with an empty key")
	then_failed("set_attribute fails with InvalidParameters", not session.set_attribute("", 1), session, "HSession.set_attribute", EOS.Result.InvalidParameters)
	then_failed("remove_attribute fails with InvalidParameters", not session.remove_attribute(""), session, "HSession.remove_attribute", EOS.Result.InvalidParameters)

	when("the host destroys the session")
	then_done("destroy_async returns true", await session.destroy_async(), session)
	publish("destroyed")
	await receive("guest_done")


func guest() -> void:
	var session_id: String = await receive_text("session_id")
	if session_id == "":
		return
	given("the guest found the session by its id and joined it")
	var search := {"found": null}
	var id_search := func() -> bool:
		var results: Array[HSession] = await HSessions.search_by_session_id_async(session_id)
		search.found = null if results.is_empty() else results[0]
		return search.found != null
	if not await then_eventually("the search finds the session", id_search, 40.0, "search indexes lag a few seconds"):
		return
	var session: HSession = await HSessions.join_async(search.found, SESSION_NAME)
	if not done(session != null, HSessions):
		return
	cleanup("the guest leaves the session", func() -> bool: return not session.is_active() or await session.leave_async())
	then_equal("the guest sees the first map", session.get_attribute_value("e2e_map"), "desert")
	var updates := {"count": 0}
	session.updated.connect(func() -> void: updates.count += 1)
	publish("guest_joined")

	given("the host sent its first update")
	if await receive("first_update") == null:
		return
	then_equal("the guest still sees the old map, since EOS does not push session changes", session.get_attribute_value("e2e_map"), "desert")
	var first_arrived := func() -> bool:
		return await session.refresh_async() and session.get_attribute_value("e2e_map") == "forest"
	await then_eventually("after refresh_async the guest sees the new map", first_arrived, 30.0)
	then("and the round and the three slots", session.get_attribute_value("e2e_round") == 3 and session.max_players == 3 and not session.allow_invites)
	then("updated was emitted for the guest", updates.count > 0)
	publish("guest_saw_first")

	given("the host removed the round")
	if await receive("second_update") == null:
		return
	var second_arrived := func() -> bool:
		return await session.refresh_async() and session.get_attribute("e2e_round").is_empty()
	await then_eventually("after refresh_async the guest no longer sees the round", second_arrived, 30.0)

	when("the guest, who is not the owner, changes the session")
	then_failed("set_attribute fails with SessionsNoPermission", not session.set_attribute("e2e_map", "city"), session, "HSession.set_attribute", EOS.Result.SessionsNoPermission)
	then_failed("remove_attribute fails with SessionsNoPermission", not session.remove_attribute("e2e_map"), session, "HSession.remove_attribute", EOS.Result.SessionsNoPermission)
	session.max_players = 8
	then_failed("update_async fails with SessionsNoPermission", not await session.update_async(), session, "HSession.update_async", EOS.Result.SessionsNoPermission)
	then_equal("the size goes back to the session's value", session.max_players, 3)
	then_failed("destroy_async fails with SessionsNoPermission", not await session.destroy_async(), session, "HSession.destroy_async", EOS.Result.SessionsNoPermission)
	publish("guest_saw_second")

	given("the host destroyed the session")
	if await receive("destroyed") == null:
		return
	await then_eventually("a search by id no longer finds it", func() -> bool: return (await HSessions.search_by_session_id_async(session_id)).is_empty(), 30.0)
	then_failed("refresh_async fails with NotFound for the guest", not await session.refresh_async(), session, "HSession.refresh_async", EOS.Result.NotFound)
	then("the guest's session still counts as active, since EOS does not tell other players", session.is_active())
	then_done("the guest leaves it", await session.leave_async(), session)
	publish("guest_done")
