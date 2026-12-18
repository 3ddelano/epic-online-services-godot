extends "../../scenario.gd"

const TITLE := "A lobby emits left once with the reason when its member leaves, its owner destroys it or the player logs out, and is unusable afterwards"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobby.leave_async", "HLobby.destroy_async", "HLobby.is_active", "HLobby.update_async", "HLobby.invite_async", "HLobby.set_current_member_attribute", "HLobby.remove_current_member_attribute", "HLobbies.get_joined_lobbies", "HLobbies.get_lobby", "HLobbyMember.kick_async", "HLobbyMember.promote_async", "HLobbyMember.get_lobby", "HAuth.logout_async"]

var _reasons: Dictionary = {}


func owner() -> void:
	given("the owner has three lobbies")
	var lobbies: Array[HLobby] = []
	for index: int in 3:
		var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
		if not done(lobby != null, HLobbies):
			return
		cleanup("the owner destroys a lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
		_watch(lobby, index)
		lobbies.append(lobby)
	publish("lobby_ids", lobbies.map(func(lobby: HLobby) -> String: return lobby.lobby_id))
	if await receive("member_joined") == null:
		return
	await then_eventually("the owner sees the member in each", func() -> bool: return lobbies.all(func(lobby: HLobby) -> bool: return lobby.members.size() == 2), 20.0)
	publish("owner_ready")

	given("the member left the first lobby")
	if await receive("member_left_first") == null:
		return
	await then_eventually("the owner is alone in the first lobby, which stays active", func() -> bool: return lobbies[0].members.size() == 1 and lobbies[0].is_active(), 20.0)

	when("the owner destroys the second lobby")
	var second: HLobby = lobbies[1]
	var second_id: String = second.lobby_id
	var second_member: HLobbyMember = second.get_current_member()
	then_done("destroy_async returns true", await second.destroy_async(), second)
	then_equal("it emitted left once with DESTROYED", _reasons.get(1), [HLobby.LeaveReason.DESTROYED])
	then("its lobby_id is empty and HLobbies no longer tracks it", second.lobby_id == "" and HLobbies.get_lobby(second_id) == null and not second.is_active())
	then_failed("destroying it again fails with InvalidState", not await second.destroy_async(), second, "HLobby.destroy_async", EOS.Result.InvalidState)
	then_failed("a kick through one of its old members fails with InvalidState", not await second_member.kick_async(), second_member, "HLobbyMember.kick_async", EOS.Result.InvalidState)
	publish("second_destroyed")

	given("the member logged out while in the third lobby")
	if await receive("member_logged_out") == null:
		return
	await then_eventually("the owner is alone in the third lobby", func() -> bool: return lobbies[2].members.size() == 1, 30.0)
	then("no lobby of the owner emitted left for what the member did", not _reasons.has(0) and not _reasons.has(2), str(_reasons))


func member() -> void:
	var ids: Variant = await receive("lobby_ids")
	if not ids is Array:
		return
	given("the member is in all three lobbies of the owner")
	var lobbies: Array[HLobby] = []
	for lobby_id: String in ids:
		var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
		if not done(lobby != null, HLobbies):
			return
		cleanup("the member leaves a lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
		_watch(lobby, lobbies.size())
		lobbies.append(lobby)
	then("HLobbies returns the same three lobbies", HLobbies.get_joined_lobbies() == lobbies and HLobbies.get_lobby(ids[1]) == lobbies[1])
	publish("member_joined")
	if await receive("owner_ready") == null:
		return

	when("the member leaves the first lobby")
	var first: HLobby = lobbies[0]
	var first_owner: HLobbyMember = first.get_owner()
	then_done("leave_async returns true", await first.leave_async(), first)
	then_equal("it emitted left once with LEFT", _reasons.get(0), [HLobby.LeaveReason.LEFT])
	then("its lobby_id is empty and it is no longer active or tracked", first.lobby_id == "" and not first.is_active() and HLobbies.get_joined_lobbies().size() == 2)
	publish("member_left_first")

	when("the member goes on using the lobby it left")
	then_failed("leave_async fails with InvalidState", not await first.leave_async(), first, "HLobby.leave_async", EOS.Result.InvalidState)
	then_failed("update_async fails with InvalidState", not await first.update_async(), first, "HLobby.update_async", EOS.Result.InvalidState)
	then_failed("invite_async fails with InvalidState", not await first.invite_async(HAuth.product_user_id), first, "HLobby.invite_async", EOS.Result.InvalidState)
	then_failed("set_current_member_attribute fails with InvalidState", not first.set_current_member_attribute("e2e_ready", true), first, "HLobby.set_current_member_attribute", EOS.Result.InvalidState)
	then_failed("remove_current_member_attribute fails with InvalidState", not first.remove_current_member_attribute("e2e_ready"), first, "HLobby.remove_current_member_attribute", EOS.Result.InvalidState)
	then_failed("promoting a member it still holds fails with InvalidState", first_owner != null and not await first_owner.promote_async(), first_owner, "HLobbyMember.promote_async", EOS.Result.InvalidState)

	given("the owner destroyed the second lobby")
	if await receive("second_destroyed") == null:
		return
	await then_eventually("the member's second lobby emits left", func() -> bool: return _reasons.has(1), 40.0)
	then_equal("once, with DESTROYED", _reasons.get(1), [HLobby.LeaveReason.DESTROYED])
	then("only the third lobby is tracked", HLobbies.get_joined_lobbies() == ([lobbies[2]] as Array[HLobby]))

	when("the member logs out")
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("the third lobby emitted left once with LEFT", _reasons.get(2), [HLobby.LeaveReason.LEFT])
	then("the member is in no lobby", HLobbies.get_joined_lobbies().is_empty() and not lobbies[2].is_active())
	publish("member_logged_out")


func _watch(lobby: HLobby, index: int) -> void:
	lobby.left.connect(func(reason: HLobby.LeaveReason) -> void: _reasons[index] = _reasons.get(index, []) + [reason])
