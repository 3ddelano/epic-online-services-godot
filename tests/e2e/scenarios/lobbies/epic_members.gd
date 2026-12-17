extends "../../scenario.gd"

const TITLE := "Two Epic accounts in a lobby see each other's display name and Epic account id, and the lobby shows in their presence"
const PLAYERS := {"owner": "epic", "member": "epic"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async", "HLobby.get_member_by_product_user_id", "HLobby.get_current_member", "HLobby.get_owner"]


func owner() -> void:
	given("the owner, an Epic account, creates a lobby with the default settings")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	then("the lobby shows in the owner's presence, as HLobbies.presence_enabled asks", HLobbies.presence_enabled and lobby.presence_enabled)
	var me: HLobbyMember = lobby.get_current_member()
	then("the owner's own member has its display name at once", me != null and me.display_name == HAuth.display_name and me.display_name != "")
	await then_eventually("and its Epic account id", func() -> bool: return me.epic_account_id == HAuth.epic_account_id, 20.0)

	when("the owner creates a second lobby with presence")
	then_failed("create_lobby_async fails with LobbyPresenceLobbyExists, since a player has one presence lobby", await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag}) == null, HLobbies, "HLobbies.create_lobby_async", EOS.Result.LobbyPresenceLobbyExists)
	var second: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, presence_enabled = false})
	if then_done("without presence a second lobby is created", second != null, HLobbies):
		then("and it reports no presence", not second.presence_enabled)
		then_done("the owner destroys it again", await second.destroy_async(), second)
	publish("lobby_id", lobby.lobby_id)
	var joined: Variant = await receive("member_joined")
	if not joined is Dictionary:
		return
	await _sees_other(lobby, joined)
	publish("owner_done")
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	when("the member, an Epic account, joins the lobby by its id")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	publish("member_joined", _identity())
	var lobby_owner: HLobbyMember = lobby.get_owner()
	if not check(lobby_owner != null, "the lobby has no owner member"):
		return
	await then_eventually("the owner's display name and Epic account id arrive for the member", func() -> bool: return lobby_owner.display_name != "" and lobby_owner.epic_account_id != "", 30.0)
	then("they are not the member's own", lobby_owner.display_name != HAuth.display_name and lobby_owner.epic_account_id != HAuth.epic_account_id)
	await receive("owner_done")
	publish("member_done")


func _sees_other(lobby: HLobby, identity: Dictionary) -> void:
	leaves_private(str(identity.name))
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var other: HLobbyMember = lobby.get_member_by_product_user_id(identity.product_user_id)
	if not check(other != null, "the owner has no member with the id the member published"):
		return
	await then_eventually("the member's display name arrives, the one it signed in with", func() -> bool: return other.display_name == identity.name, 30.0)
	then_equal("and its Epic account id", other.epic_account_id == identity.epic_account_id, true)


func _identity() -> Dictionary:
	return {"product_user_id": HAuth.product_user_id, "epic_account_id": HAuth.epic_account_id, "name": HAuth.display_name}
