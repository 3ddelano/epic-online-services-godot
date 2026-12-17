extends "../../scenario.gd"

const TITLE := "The owner promotes a member, who becomes the owner for both players"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobbyMember.promote_async", "HLobbyMember.kick_async", "HLobbyMember.is_owner", "HLobby.is_owner", "HLobby.get_owner", "HLobby.destroy_async", "HLobby.leave_async"]


func owner() -> void:
	given("the owner has a lobby for two players")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the first owner leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	var changes := {"count": 0}
	lobby.lobby_owner_changed.connect(func() -> void: changes.count += 1)
	publish("lobby_id", lobby.lobby_id)
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var member: HLobbyMember = lobby.get_member_by_product_user_id(member_id)
	if not check(member != null, "the owner has no member with the id the member published"):
		return

	when("the owner kicks itself")
	var me: HLobbyMember = lobby.get_current_member()
	then_failed("kick_async fails with InvalidParameters", not await me.kick_async(), me, "HLobbyMember.kick_async", EOS.Result.InvalidParameters)
	then("the owner is still in the lobby and owns it", lobby.is_active() and lobby.is_owner() and lobby.members.size() == 2)

	when("the owner promotes itself")
	then("promote_async does not change the owner", await me.promote_async() == (me.last_result == EOS.Result.Success) and lobby.is_owner() and changes.count == 0, result_of(me))

	when("the owner promotes the member")
	then_done("promote_async returns true", await member.promote_async(), member)
	await then_eventually("lobby_owner_changed is emitted for the first owner", func() -> bool: return changes.count > 0, 20.0)
	then("the member is the owner now", member.is_owner() and lobby.get_owner() == member and lobby.is_owner(member_id))
	then("the local player no longer owns the lobby", not lobby.is_owner())
	then_equal("lobby_owner_changed was emitted once", changes.count, 1)

	when("the first owner, who is a plain member now, tries what only the owner can do")
	then_failed("promote_async fails with LobbyNotOwner", not await lobby.get_current_member().promote_async(), lobby.get_current_member(), "HLobbyMember.promote_async", EOS.Result.LobbyNotOwner)
	then_failed("kick_async fails with LobbyNotOwner", not await member.kick_async(), member, "HLobbyMember.kick_async", EOS.Result.LobbyNotOwner)
	then_failed("destroy_async fails with LobbyNotOwner", not await lobby.destroy_async(), lobby, "HLobby.destroy_async", EOS.Result.LobbyNotOwner)
	then("the lobby is still active", lobby.is_active() and lobby.members.size() == 2)
	publish("owner_checked")
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	given("the member is in the owner's lobby")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member destroys or leaves the lobby", _close.bind(lobby))
	var changes := {"count": 0}
	lobby.lobby_owner_changed.connect(func() -> void: changes.count += 1)
	then("the member does not own the lobby", not lobby.is_owner())
	publish("member_joined", HAuth.product_user_id)

	await then_eventually("lobby_owner_changed is emitted for the member", func() -> bool: return changes.count > 0, 40.0)
	then("the member owns the lobby now", lobby.is_owner() and lobby.get_owner() == lobby.get_current_member())
	then_equal("owner_product_user_id is the member's id", lobby.owner_product_user_id == HAuth.product_user_id, true)
	if await receive("owner_checked") == null:
		return

	when("the new owner changes the lobby size and sends the update")
	lobby.max_members = 3
	then_done("update_async returns true, which only the owner can do", await lobby.update_async(), lobby)
	then_equal("the lobby has three slots", lobby.max_members, 3)

	when("the new owner destroys the lobby")
	then_done("destroy_async returns true", await lobby.destroy_async(), lobby)
	publish("member_done")


func _close(lobby: HLobby) -> bool:
	if not lobby.is_active():
		return true
	if lobby.is_owner():
		return await lobby.destroy_async()
	return await lobby.leave_async()
