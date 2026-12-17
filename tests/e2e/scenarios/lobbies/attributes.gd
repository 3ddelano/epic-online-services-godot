extends "../../scenario.gd"

const TITLE := "The owner changes lobby attributes and a member changes its own, and each sees the other's changes"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_async", "HLobbies.search_by_lobby_id_async", "HLobby.set_attribute", "HLobby.remove_attribute", "HLobby.get_attribute", "HLobby.get_attribute_value", "HLobby.update_async", "HLobby.set_current_member_attribute", "HLobby.remove_current_member_attribute", "HLobby.get_current_member", "HLobby.get_current_member_attribute", "HLobby.get_current_member_attribute_value", "HLobby.get_owner", "HLobby.make_attribute", "HLobbyMember.get_attribute", "HLobbyMember.get_attribute_value", "HLobbyMember.is_self", "HLobbyMember.is_owner", "HLobbyMember.get_lobby"]
const LONG_KEY := "e2e_a_key_that_is_longer_than_the_sixty_four_characters_eos_allows_x"


func owner() -> void:
	given("the owner has a lobby with a map attribute and a team attribute of its own")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, attributes = {e2e_map = "desert"}, member_attributes = {e2e_team = "red"}})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	then_equal("the new lobby already has the map", lobby.get_attribute_value("e2e_map"), "desert")
	then_equal("the owner's member already has the team", lobby.get_current_member_attribute_value("e2e_team"), "red")
	var me: HLobbyMember = lobby.get_current_member()
	then("the current member is the local player and the owner", me != null and me.is_self() and me.is_owner() and lobby.get_owner() == me)
	then("the member knows its lobby", me != null and me.get_lobby() == lobby)
	then("the local member has the name the player signed in with", me != null and me.display_name != "" and me.display_name == HAuth.display_name)
	publish("lobby_id", lobby.lobby_id)

	given("the member joined the lobby")
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var other: HLobbyMember = lobby.get_member_by_product_user_id(member_id)
	if not check(other != null, "the owner has no member with the id the member published"):
		return
	then("the other member is neither the local player nor the owner", not other.is_self() and not other.is_owner())
	then_equal("EOS has no display name for another Device ID player", other.display_name, "")

	when("the owner changes the map, adds a round number and sends the update")
	then("set_attribute takes the map", lobby.set_attribute("e2e_map", "forest"), result_of(lobby))
	then("set_attribute takes the round", lobby.set_attribute("e2e_round", 3), result_of(lobby))
	then_equal("the lobby still has the old map before update_async", lobby.get_attribute_value("e2e_map"), "desert")
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then_equal("the owner's lobby has the new map", lobby.get_attribute_value("e2e_map"), "forest")
	then_equal("and the round as an int", lobby.get_attribute_value("e2e_round"), 3)
	publish("attributes_sent")

	given("the member set its ready attribute")
	if await receive("member_attribute_sent") == null:
		return
	await then_eventually("the owner sees the member as ready", func() -> bool: return other.get_attribute_value("e2e_ready", false) == true, 20.0)
	var ready: Dictionary = other.get_attribute("E2E_READY")
	then("the attribute is found whatever the case of the key, as a public one", ready.get("visibility", -1) == EOS.Lobby.LobbyAttributeVisibility.Public)
	then_equal("a missing member attribute returns the default", other.get_attribute_value("e2e_missing", "none"), "none")

	when("the owner removes the round and sends the update")
	then("remove_attribute takes the key", lobby.remove_attribute("e2e_round"), result_of(lobby))
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then("the lobby no longer has the round", lobby.get_attribute("e2e_round").is_empty())
	publish("round_removed")

	when("the owner sets an attribute with an empty key")
	then_failed("set_attribute fails with InvalidParameters", not lobby.set_attribute("", 1), lobby, "HLobby.set_attribute", EOS.Result.InvalidParameters)

	when("the owner sets an attribute to a value that is not a bool, int, float or String")
	then_failed("set_attribute fails with InvalidParameters", not lobby.set_attribute("e2e_list", [1, 2]), lobby, "HLobby.set_attribute", EOS.Result.InvalidParameters)

	when("the owner sends an attribute whose key is longer than 64 characters")
	then("set_attribute queues it", lobby.set_attribute(LONG_KEY, 1), result_of(lobby))
	then_failed("update_async fails with LimitExceeded", not await lobby.update_async(), lobby, "HLobby.update_async", EOS.Result.LimitExceeded)
	then("the lobby is unchanged", lobby.get_attribute(LONG_KEY).is_empty() and lobby.get_attribute_value("e2e_map") == "forest")
	then("the owner drops the bad attribute", lobby.remove_attribute(LONG_KEY), result_of(lobby))
	then_done("the next update_async works again", await lobby.update_async(), lobby)
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return

	when("the member finds the lobby by its id and joins the search result")
	var search := {"found": null}
	var id_search := func() -> bool:
		var results: Array[HLobby] = await HLobbies.search_by_lobby_id_async(lobby_id)
		search.found = null if results.is_empty() else results[0]
		return search.found != null
	if not await then_eventually("the search finds the lobby", id_search, 40.0, "search indexes lag a few seconds"):
		return
	var found: HLobby = search.found
	then_equal("the search result has the owner's map", found.get_attribute_value("e2e_map"), "desert")
	var lobby: HLobby = await HLobbies.join_async(found)
	if not then_done("join_async returns the joined lobby", lobby != null, HLobbies):
		return
	cleanup("the member leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	then("the joined lobby is active and the search result is not", lobby.is_active() and not found.is_active())
	var lobby_owner: HLobbyMember = lobby.get_owner()
	then("the member sees the owner, who is not the local player", lobby_owner != null and lobby_owner.is_owner() and not lobby_owner.is_self())
	then_equal("the member sees the owner's team", lobby_owner.get_attribute_value("e2e_team") if lobby_owner else null, "red")
	var updates := {"count": 0}
	lobby.lobby_updated.connect(func() -> void: updates.count += 1)
	publish("member_joined", HAuth.product_user_id)

	given("the owner changed the map and added a round")
	if await receive("attributes_sent") == null:
		return
	await then_eventually("the member sees the new map", func() -> bool: return lobby.get_attribute_value("e2e_map") == "forest", 20.0)
	then_equal("and the round", lobby.get_attribute_value("e2e_round"), 3)
	then("lobby_updated was emitted", updates.count > 0)
	then_equal("the key reaches other players in upper case", str(lobby.get_attribute("e2e_round").get("key", "")), "E2E_ROUND")

	when("the member sets its ready attribute and sends the update")
	then("set_current_member_attribute takes it", lobby.set_current_member_attribute("e2e_ready", true), result_of(lobby))
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then_equal("the member reads its own attribute", lobby.get_current_member_attribute_value("e2e_ready"), true)
	then("as a Dictionary with key, value and visibility", lobby.get_current_member_attribute("e2e_ready").has_all(["key", "value", "visibility"]))
	var made: Dictionary = HLobby.make_attribute("e2e_ready", true)
	then("make_attribute builds the same form", made.has_all(["key", "value", "visibility"]) and made.value == true)
	publish("member_attribute_sent")

	given("the owner removed the round")
	if await receive("round_removed") == null:
		return
	await then_eventually("the member no longer sees the round", func() -> bool: return lobby.get_attribute("e2e_round").is_empty(), 20.0)

	when("the member, who is not the owner, sets a lobby attribute")
	then_failed("set_attribute fails with LobbyNotOwner", not lobby.set_attribute("e2e_map", "city"), lobby, "HLobby.set_attribute", EOS.Result.LobbyNotOwner)
	then_failed("remove_attribute fails with LobbyNotOwner", not lobby.remove_attribute("e2e_map"), lobby, "HLobby.remove_attribute", EOS.Result.LobbyNotOwner)

	when("the member changes the lobby size and sends the update")
	lobby.max_members = 4
	then_failed("update_async fails with LobbyNotOwner", not await lobby.update_async(), lobby, "HLobby.update_async", EOS.Result.LobbyNotOwner)
	then_equal("the size goes back to the lobby's value", lobby.max_members, 2)

	when("the member removes its ready attribute and sends the update")
	then("remove_current_member_attribute takes it", lobby.remove_current_member_attribute("e2e_ready"), result_of(lobby))
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then("the member no longer has the attribute", lobby.get_current_member_attribute("e2e_ready").is_empty())
	then_failed("removing an empty key fails with InvalidParameters", not lobby.remove_current_member_attribute(""), lobby, "HLobby.remove_current_member_attribute", EOS.Result.InvalidParameters)
	publish("member_done")
