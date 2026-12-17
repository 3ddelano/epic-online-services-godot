extends "../../scenario.gd"

const TITLE := "Two players are in a lobby and the owner kicks the member"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async", "HLobby.get_member_by_product_user_id", "HLobbyMember.kick_async", "HLobbyMember.is_owner", "HLobby.is_active", "HLobby.destroy_async"]


func owner() -> void:
	given("the owner has a lobby for two players")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	publish("lobby_id", lobby.lobby_id)

	given("the member is in the lobby")
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var member: HLobbyMember = lobby.get_member_by_product_user_id(member_id)
	if not then("the owner finds the member by its product user id", member != null):
		return
	then("the member is not the owner", not member.is_owner())

	when("the owner kicks the member")
	then_done("kick_async returns true", await member.kick_async(), member)
	await then_eventually("the owner is alone in the lobby", func() -> bool: return lobby.members.size() == 1, 20.0)
	then("the lobby is still active for the owner", lobby.is_active() and lobby.is_owner())
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	var events := {"left": 0, "reason": -1, "kicked": 0}

	when("the member joins the lobby by its id")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	var on_left := func(reason: HLobby.LeaveReason) -> void:
		events.left += 1
		events.reason = reason
	lobby.left.connect(on_left)
	lobby.kicked_from_lobby.connect(func() -> void: events.kicked += 1)
	then_equal("the member sees two members", lobby.members.size(), 2)
	then("the member does not own the lobby", not lobby.is_owner())
	publish("member_joined", HAuth.product_user_id)

	await then_eventually("the member gets left", func() -> bool: return events.left > 0, 40.0)
	then_equal("the reason is KICKED", events.reason, HLobby.LeaveReason.KICKED)
	then_equal("left was emitted once", events.left, 1)
	then_equal("kicked_from_lobby was emitted once", events.kicked, 1)
	then("the lobby is no longer active for the member", not lobby.is_active())
	then("HLobbies no longer tracks it", HLobbies.get_joined_lobbies().is_empty())
	publish("member_done")
