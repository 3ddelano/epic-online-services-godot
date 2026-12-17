extends "../../scenario.gd"

const TITLE := "A player creates a lobby, updates it and finds it by search"
const PLAYERS := {"owner": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.get_joined_lobbies", "HLobbies.get_lobby", "HLobbies.search_by_bucket_id_async", "HLobbies.search_by_attribute_async", "HLobbies.search_by_lobby_id_async", "HLobby.set_attribute", "HLobby.get_attribute_value", "HLobby.update_async", "HLobby.is_owner", "HLobby.is_active", "HLobby.destroy_async"]


func owner() -> void:
	when("the owner creates a public lobby for four players in a bucket of this run")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 4, bucket_id = tag, attributes = {e2e_run = tag}})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	then("the lobby is active and the player owns it", lobby.is_active() and lobby.is_owner())
	then_equal("it has room for four", lobby.max_members, 4)
	then_equal("it is in the bucket", lobby.bucket_id, tag)
	then_equal("the player is its only member", lobby.members.size(), 1)
	then("HLobbies tracks it", HLobbies.get_lobby(lobby.lobby_id) == lobby and HLobbies.get_joined_lobbies().size() == 1)

	when("the owner sets the attribute mode and updates the lobby")
	lobby.set_attribute("e2e_mode", "ranked")
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then_equal("the lobby has the new attribute", lobby.get_attribute_value("e2e_mode"), "ranked")

	when("the owner searches the bucket")
	var by_bucket := {"found": null}
	var bucket_search := func() -> bool:
		by_bucket.found = _find(await HLobbies.search_by_bucket_id_async(tag), lobby.lobby_id)
		return by_bucket.found != null
	await then_eventually("the search finds the lobby", bucket_search, 40.0, "search indexes lag a few seconds")
	if by_bucket.found != null:
		var found: HLobby = by_bucket.found
		then_equal("the result shows the updated attribute", found.get_attribute_value("e2e_mode"), "ranked")

	when("the owner searches by the attribute set at creation")
	var attribute_search := func() -> bool:
		return _find(await HLobbies.search_by_attribute_async({e2e_run = tag}), lobby.lobby_id) != null
	await then_eventually("the search finds the lobby", attribute_search, 40.0)

	when("the owner searches by the lobby id")
	var lobby_id: String = lobby.lobby_id
	var id_search := func() -> bool:
		return _find(await HLobbies.search_by_lobby_id_async(lobby_id), lobby_id) != null
	await then_eventually("the search finds the lobby", id_search, 40.0)

	when("the owner destroys the lobby")
	then_done("destroy_async returns true", await lobby.destroy_async(), lobby)
	then("the lobby is no longer active or tracked", not lobby.is_active() and HLobbies.get_joined_lobbies().is_empty())
	var gone := func() -> bool:
		return (await HLobbies.search_by_lobby_id_async(lobby_id)).is_empty()
	await then_eventually("a search by its id finds nothing", gone, 40.0)


func _find(lobbies: Array[HLobby], lobby_id: String) -> HLobby:
	for lobby: HLobby in lobbies:
		if lobby.lobby_id == lobby_id:
			return lobby
	return null
