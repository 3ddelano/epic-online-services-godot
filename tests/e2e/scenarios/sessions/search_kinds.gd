extends "../../scenario.gd"

const TITLE := "A player finds its session by id, by registered player, by attribute filters and with an advanced search, and a bad search fails cleanly"
const PLAYERS := {"player": "device"}
const COVERS := ["HSessions.create_session_async", "HSessions.search_by_session_id_async", "HSessions.search_by_attribute_async", "HSessions.search_by_product_user_id_async", "HSessions.search_by_bucket_id_async", "HSessions.create_search", "HSessions.search_async", "HSessions.get_session", "HSession.register_players_async", "HSession.is_active", "HSession.get_attribute_value", "HSession.set_attribute"]
const SESSION_NAME := "E2ESearch"
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _session_id: String = ""


func player() -> void:
	when("the player asks for a session it is not in")
	then_quiet("get_session returns null with NotFound, which is not a failure", HSessions.get_session(SESSION_NAME) == null, HSessions, EOS.Result.NotFound)

	given("the player has a session with a mode and a level attribute in a bucket of this run")
	var session: HSession = await HSessions.create_session_async(SESSION_NAME, {max_players = 2, bucket_id = tag, attributes = {e2e_mode = tag, e2e_level = 10}})
	if not done(session != null, HSessions):
		return
	cleanup("the player destroys the session", func() -> bool: return not session.is_active() or await session.destroy_async())
	_session_id = session.session_id
	then_quiet("get_session returns the same session now", HSessions.get_session(SESSION_NAME) == session, HSessions, EOS.Result.Success)

	when("the player searches by the session id")
	var by_id := {"found": null}
	var id_search := func() -> bool:
		var results: Array[HSession] = await HSessions.search_by_session_id_async(_session_id)
		if results.size() == 1 and results[0].session_id == _session_id:
			by_id.found = results[0]
		return by_id.found != null
	if not await then_eventually("the search returns exactly that session", id_search, 40.0, "search indexes lag a few seconds"):
		return
	var result: HSession = by_id.found
	then("the result is a search result without a local name, not a session the player is in", not result.is_active() and result.session_name == "" and result.state == EOS.Sessions.OnlineSessionState.NoSession)
	then_equal("the result has the level attribute", result.get_attribute_value("e2e_level"), 10)
	then_failed("the search result cannot be changed: set_attribute fails with InvalidState", not result.set_attribute("e2e_level", 11), result, "HSession.set_attribute", EOS.Result.InvalidState)
	then("the result has the bucket, the size and the owner", result.bucket_id == tag and result.max_players == 2 and result.is_owner())

	when("the player searches by the mode attribute")
	await then_eventually("the search finds the session", func() -> bool: return _has_session(await HSessions.search_by_attribute_async({e2e_mode = tag})), 40.0)

	when("the player searches for the mode and a level of at most 10")
	var at_most := [{e2e_mode = tag}, {key = "e2e_level", value = 10, comparison = EOS.ComparisonOp.LessThanOrEqual}]
	await then_eventually("the search finds the session", func() -> bool: return _has_session(await HSessions.search_by_attribute_async(at_most)), 40.0)

	when("the player searches for the mode and a level other than 10")
	var other_level := [{e2e_mode = tag}, {key = "e2e_level", value = 10, comparison = EOS.ComparisonOp.NotEqual}]
	var none: Array[HSession] = await HSessions.search_by_attribute_async(other_level)
	then_quiet("the search finds nothing and that is not a failure", none.is_empty(), HSessions, EOS.Result.Success)

	when("the player runs an advanced search for the bucket with one result at most")
	var opts := EOS.Sessions.CreateSessionSearchOptions.new()
	opts.max_search_results = 1
	var advanced := func() -> bool:
		var search: EOSGSessionSearch = HSessions.create_search(opts)
		if search == null:
			return false
		var parameter := EOS.Sessions.SessionSearchSetParameterOptions.new()
		parameter.key = EOS.Sessions.SEARCH_BUCKET_ID
		parameter.value = tag
		parameter.value_type = EOS.AttributeType.String
		parameter.comparison_op = EOS.ComparisonOp.Equal
		search.set_parameter(parameter)
		return _has_session(await HSessions.search_async(search))
	await then_eventually("search_async returns the session", advanced, 40.0)

	when("the player searches for the sessions it is registered in, before it is registered")
	var unregistered: Array[HSession] = await HSessions.search_by_product_user_id_async(HAuth.product_user_id)
	then_quiet("the search does not find the session, since creating it registers nobody", not _has_session(unregistered), HSessions, EOS.Result.Success)

	when("the player registers itself and searches again")
	then_done("register_players_async returns true", await session.register_players_async(PackedStringArray([HAuth.product_user_id])), session)
	await then_eventually("the search finds the session", func() -> bool: return _has_session(await HSessions.search_by_product_user_id_async(HAuth.product_user_id)), 40.0)

	when("the player searches for a session id that does not exist")
	var missing: Array[HSession] = await HSessions.search_by_session_id_async(UNKNOWN_ID)
	then_quiet("the search is empty with Success, since no match is not a failure", missing.is_empty(), HSessions, EOS.Result.Success)

	when("the player searches an empty bucket id")
	var empty_bucket: Array[HSession] = await HSessions.search_by_bucket_id_async("")
	then_failed("it fails with InvalidParameters", empty_bucket.is_empty(), HSessions, "HSessions.search_by_bucket_id_async", EOS.Result.InvalidParameters)

	when("the player searches by a player id that is not a product user id")
	var bad_player: Array[HSession] = await HSessions.search_by_product_user_id_async("not-an-id")
	then_failed("it fails with InvalidParameters", bad_player.is_empty(), HSessions, "HSessions.search_by_product_user_id_async", EOS.Result.InvalidParameters)

	when("the player searches with an empty attribute filter")
	var no_filter: Array[HSession] = await HSessions.search_by_attribute_async({})
	then_failed("it fails with InvalidParameters", no_filter.is_empty(), HSessions, "HSessions.search_by_attribute_async", EOS.Result.InvalidParameters)

	when("the player runs search_async without a search")
	var no_search: Array[HSession] = await HSessions.search_async(null)
	then_failed("it fails with InvalidParameters", no_search.is_empty(), HSessions, "HSessions.search_async", EOS.Result.InvalidParameters)


func _has_session(results: Array[HSession]) -> bool:
	for candidate: HSession in results:
		if candidate.session_id == _session_id:
			return true
	return false
