extends "../../scenario.gd"

const TITLE := "A game written for 3.0 still works with the deprecated lobby names"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobby.is_valid", "HLobby.add_attribute", "HLobby.add_current_member_attribute", "HLobbyMember.promote_member_async", "HLobbyMember.kick_member_async"]


func owner() -> void:
	given("the owner creates a lobby with the deprecated max_members setting")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_members = 3, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the first owner leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	then_equal("the lobby has three slots", lobby.max_members, 3)
	then("is_valid is true and available_slots is open_slots", lobby.is_valid() and lobby.available_slots == lobby.open_slots and lobby.open_slots == 2)
	var events := {"left": 0, "kicked": 0}
	lobby.left.connect(func(_reason: HLobby.LeaveReason) -> void: events.left += 1)
	lobby.kicked_from_lobby.connect(func() -> void: events.kicked += 1)

	when("the owner uses add_attribute and add_current_member_attribute")
	then("add_attribute takes a map", lobby.add_attribute("e2e_map", "desert"), result_of(lobby))
	then("add_current_member_attribute takes a team", lobby.add_current_member_attribute("e2e_team", "red"), result_of(lobby))
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then("the lobby has both", lobby.get_attribute_value("e2e_map") == "desert" and lobby.get_current_member_attribute_value("e2e_team") == "red")
	publish("lobby_id", lobby.lobby_id)
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var member: HLobbyMember = lobby.get_member_by_product_user_id(member_id)
	if not check(member != null, "the owner has no member with the id the member published"):
		return

	when("the owner uses promote_member_async on the member")
	then_done("it returns true", await member.promote_member_async(), member)
	publish("promoted")
	await then_eventually("the new owner kicks the first owner, whose lobby emits left", func() -> bool: return events.left > 0, 40.0)
	then_equal("and the deprecated kicked_from_lobby once", events.kicked, 1)
	then("is_valid is false for the lobby that was left", not lobby.is_valid())


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	given("the member is in the lobby")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member destroys or leaves the lobby", _close.bind(lobby))
	then("the member sees the attributes set with the deprecated names", lobby.get_attribute_value("e2e_map") == "desert" and lobby.get_owner().get_attribute_value("e2e_team") == "red")
	var first_owner: HLobbyMember = lobby.get_owner()
	publish("member_joined", HAuth.product_user_id)
	if await receive("promoted") == null:
		return
	await then_eventually("the member owns the lobby", func() -> bool: return lobby.is_owner(), 30.0)

	when("the new owner uses kick_member_async on the first owner")
	then_done("it returns true", await first_owner.kick_member_async(), first_owner)
	await then_eventually("the new owner is alone", func() -> bool: return lobby.members.size() == 1, 20.0)


func _close(lobby: HLobby) -> bool:
	if not lobby.is_active():
		return true
	if lobby.is_owner():
		return await lobby.destroy_async()
	return await lobby.leave_async()
