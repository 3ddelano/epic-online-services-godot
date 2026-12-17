extends "../../scenario.gd"

const TITLE := "An invite-only lobby is hidden from searches and closed to joins by id until its owner allows them or makes it public"
const PLAYERS := {"owner": "device", "guest": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async", "HLobbies.search_by_bucket_id_async", "HLobbies.join_async", "HLobby.update_async", "HLobby.leave_async"]


func owner() -> void:
	given("the owner has a public lobby, an invite-only lobby, and an invite-only lobby that allows joins by id")
	var lobbies: Array[HLobby] = []
	for settings: Dictionary in [{}, {permission_level = EOS.Lobby.LobbyPermissionLevel.InviteOnly}, {permission_level = EOS.Lobby.LobbyPermissionLevel.InviteOnly, allow_join_by_id = true}]:
		settings.merge({max_players = 2, bucket_id = tag})
		var lobby: HLobby = await HLobbies.create_lobby_async(settings)
		if not done(lobby != null, HLobbies):
			return
		cleanup("the owner destroys a lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
		lobbies.append(lobby)
	var open: HLobby = lobbies[0]
	var locked: HLobby = lobbies[1]
	var by_id: HLobby = lobbies[2]
	then_equal("the first lobby is PublicAdvertised", open.permission_level, EOS.Lobby.LobbyPermissionLevel.PublicAdvertised)
	then_equal("the others are InviteOnly", [locked.permission_level, by_id.permission_level], [EOS.Lobby.LobbyPermissionLevel.InviteOnly, EOS.Lobby.LobbyPermissionLevel.InviteOnly])
	then("only the last invite-only lobby allows joins by id", by_id.allow_join_by_id and not locked.allow_join_by_id)
	publish("lobby_ids", [open.lobby_id, locked.lobby_id, by_id.lobby_id])
	if await receive("guest_tried") == null:
		return

	when("the owner makes the invite-only lobby public and sends the update")
	locked.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised
	then_done("update_async returns true", await locked.update_async(), locked)
	then_equal("the lobby is PublicAdvertised", locked.permission_level, EOS.Lobby.LobbyPermissionLevel.PublicAdvertised)
	publish("made_public")
	await receive("guest_done")


func guest() -> void:
	var ids: Variant = await receive("lobby_ids")
	if not ids is Array:
		return
	var open_id: String = ids[0]
	var locked_id: String = ids[1]
	var by_id_id: String = ids[2]

	when("the guest searches the bucket")
	var search := {"ids": []}
	var bucket_search := func() -> bool:
		search.ids = (await HLobbies.search_by_bucket_id_async(tag)).map(func(lobby: HLobby) -> String: return lobby.lobby_id)
		return open_id in search.ids
	if not await then_eventually("the search finds the public lobby", bucket_search, 40.0, "search indexes lag a few seconds"):
		return
	then("and neither invite-only lobby", not locked_id in search.ids and not by_id_id in search.ids, "%d results" % search.ids.size())

	when("the guest joins the invite-only lobby by its id")
	then_failed("join_by_id_async fails with LobbyNoPermission", await HLobbies.join_by_id_async(locked_id) == null, HLobbies, "HLobbies.join_by_id_async", EOS.Result.LobbyNoPermission)
	then("the guest is in no lobby", HLobbies.get_joined_lobbies().is_empty())

	when("the guest joins the invite-only lobby that allows joins by id")
	var joined: HLobby = await HLobbies.join_by_id_async(by_id_id)
	if not then_done("join_by_id_async returns the lobby", joined != null, HLobbies):
		return
	cleanup("the guest leaves the lobby it joined by id", func() -> bool: return not joined.is_active() or await joined.leave_async())
	then_equal("the guest sees it is InviteOnly", joined.permission_level, EOS.Lobby.LobbyPermissionLevel.InviteOnly)
	then_done("the guest leaves it again", await joined.leave_async(), joined)
	publish("guest_tried")

	given("the owner made the other invite-only lobby public")
	if await receive("made_public") == null:
		return
	var found := {"lobby": null}
	var search_again := func() -> bool:
		for lobby: HLobby in await HLobbies.search_by_bucket_id_async(tag):
			if lobby.lobby_id == locked_id:
				found.lobby = lobby
		return found.lobby != null
	if not await then_eventually("the bucket search finds it now", search_again, 60.0, "search indexes lag a few seconds"):
		return

	when("the guest joins the search result")
	var now_open: HLobby = await HLobbies.join_async(found.lobby)
	if not then_done("join_async returns the lobby", now_open != null, HLobbies):
		return
	cleanup("the guest leaves the lobby that became public", func() -> bool: return not now_open.is_active() or await now_open.leave_async())
	then_equal("the guest sees two members", now_open.members.size(), 2)
	publish("guest_done")
