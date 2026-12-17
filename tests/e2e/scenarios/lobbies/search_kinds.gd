extends "../../scenario.gd"

const TITLE := "A player finds its lobby by id, by member, by attribute filters and with an advanced search, and a bad search fails cleanly"
const PLAYERS := {"player": "device"}
const COVERS := ["HLobbies.search_by_lobby_id_async", "HLobbies.search_by_product_user_id_async", "HLobbies.search_by_attribute_async", "HLobbies.search_by_bucket_id_async", "HLobbies.create_search", "HLobbies.search_async", "HLobby.is_active", "HLobby.is_valid", "HLobby.get_attribute_value", "HLobby.leave_async"]
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _lobby_id: String = ""


func player() -> void:
	given("the player has a lobby with a mode and a level attribute in a bucket of this run")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, attributes = {e2e_mode = tag, e2e_level = 10}})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the player destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	_lobby_id = lobby.lobby_id

	when("the player searches by the lobby id")
	var by_id := {"found": null}
	var id_search := func() -> bool:
		var results: Array[HLobby] = await HLobbies.search_by_lobby_id_async(_lobby_id)
		if results.size() == 1 and results[0].lobby_id == _lobby_id:
			by_id.found = results[0]
		return by_id.found != null
	if not await then_eventually("the search returns exactly that lobby", id_search, 40.0, "search indexes lag a few seconds"):
		return
	var result: HLobby = by_id.found
	then("the result is a search result, not a lobby the player is in", not result.is_active() and result.is_valid())
	then_equal("the result has the level attribute", result.get_attribute_value("e2e_level"), 10)
	then_equal("the result has the bucket", result.bucket_id, tag)
	then_failed("the search result cannot be left: leave_async fails with InvalidState", not await result.leave_async(), result, "HLobby.leave_async", EOS.Result.InvalidState)

	when("the player searches for the lobbies it is a member of")
	await then_eventually("the search finds the lobby", func() -> bool: return _has_lobby(await HLobbies.search_by_product_user_id_async(HAuth.product_user_id)), 40.0)

	when("the player searches by the mode attribute")
	await then_eventually("the search finds the lobby", func() -> bool: return _has_lobby(await HLobbies.search_by_attribute_async({e2e_mode = tag})), 40.0)

	when("the player searches for the mode and a level of at least 5")
	var at_least := [{e2e_mode = tag}, {key = "e2e_level", value = 5, comparison = EOS.ComparisonOp.GreaterThanOrEqual}]
	await then_eventually("the search finds the lobby", func() -> bool: return _has_lobby(await HLobbies.search_by_attribute_async(at_least)), 40.0)

	when("the player searches for the mode and a level above 10")
	var above := [{e2e_mode = tag}, {key = "e2e_level", value = 10, comparison = EOS.ComparisonOp.GreaterThan}]
	var none: Array[HLobby] = await HLobbies.search_by_attribute_async(above)
	then_quiet("the search finds nothing and that is not a failure", none.is_empty(), HLobbies, EOS.Result.Success)

	when("the player runs an advanced search for the bucket with one result at most")
	var opts := EOS.Lobby.CreateLobbySearchOptions.new()
	opts.max_results = 1
	var advanced := func() -> bool:
		var search: EOSGLobbySearch = HLobbies.create_search(opts)
		if search == null:
			return false
		var parameter := EOS.Lobby.LobbySearchSetParameterOptions.new()
		parameter.key = EOS.Lobby.SEARCH_BUCKET_ID
		parameter.value = tag
		parameter.value_type = EOS.AttributeType.String
		parameter.comparison_op = EOS.ComparisonOp.Equal
		search.set_parameter(parameter)
		return _has_lobby(await HLobbies.search_async(search))
	await then_eventually("search_async returns the lobby", advanced, 40.0)

	when("the player searches for a lobby id that does not exist")
	var missing: Array[HLobby] = await HLobbies.search_by_lobby_id_async(UNKNOWN_ID)
	then_quiet("the search is empty with Success, since no match is not a failure", missing.is_empty(), HLobbies, EOS.Result.Success)

	when("the player searches an empty bucket id")
	var empty_bucket: Array[HLobby] = await HLobbies.search_by_bucket_id_async("")
	then_failed("it fails with InvalidParameters", empty_bucket.is_empty(), HLobbies, "HLobbies.search_by_bucket_id_async", EOS.Result.InvalidParameters)

	when("the player searches by a member id that is not a product user id")
	var bad_member: Array[HLobby] = await HLobbies.search_by_product_user_id_async("not-an-id")
	then_failed("it fails with InvalidParameters", bad_member.is_empty(), HLobbies, "HLobbies.search_by_product_user_id_async", EOS.Result.InvalidParameters)

	when("the player searches with an empty attribute filter")
	var no_filter: Array[HLobby] = await HLobbies.search_by_attribute_async({})
	then_failed("it fails with InvalidParameters", no_filter.is_empty(), HLobbies, "HLobbies.search_by_attribute_async", EOS.Result.InvalidParameters)

	when("the player runs search_async without a search")
	var no_search: Array[HLobby] = await HLobbies.search_async(null)
	then_failed("it fails with InvalidParameters", no_search.is_empty(), HLobbies, "HLobbies.search_async", EOS.Result.InvalidParameters)


func _has_lobby(results: Array[HLobby]) -> bool:
	for candidate: HLobby in results:
		if candidate.lobby_id == _lobby_id:
			return true
	return false
