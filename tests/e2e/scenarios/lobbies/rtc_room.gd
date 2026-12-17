extends "../../scenario.gd"

const TITLE := "Two players in a lobby with a voice room see each other in it, and mute and hard mute work"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbyMember.set_muted_async", "HLobbyMember.is_muted", "HLobbyMember.set_hard_muted_async", "HLobbyMember.is_hard_muted", "HLobbyMember.toggle_mute_member_async", "HLobbyMember.toggle_hard_mute_member_async"]


func owner() -> void:
	given("the owner has a lobby with a voice room and one without")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, rtc_room_enabled = true})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby with the voice room", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	var plain: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(plain != null, HLobbies):
		return
	cleanup("the owner destroys the lobby without a voice room", func() -> bool: return not plain.is_active() or await plain.destroy_async())
	then("the first lobby has a voice room with a name and the second has none", lobby.rtc_room_enabled and lobby.rtc_room_name != "" and not plain.rtc_room_enabled and plain.rtc_room_name == "")
	await then_eventually("the owner is connected to the voice room", func() -> bool: return lobby.rtc_room_connected, 30.0)
	var me: HLobbyMember = lobby.get_current_member()
	await then_eventually("the owner's own member is in the voice room", func() -> bool: return me.rtc_state.is_in_rtc_room, 20.0)
	publish("lobby_id", lobby.lobby_id)

	given("the member joined the lobby and its voice room")
	var member_id: String = await receive_text("member_joined")
	if member_id == "":
		return
	await then_eventually("the owner sees two members", func() -> bool: return lobby.members.size() == 2, 20.0)
	var other: HLobbyMember = lobby.get_member_by_product_user_id(member_id)
	if not check(other != null, "the owner has no member with the id the member published"):
		return
	var updates := {"count": 0}
	other.rtc_state_updated.connect(func() -> void: updates.count += 1)
	if not await then_eventually("the owner sees the member in the voice room", func() -> bool: return other.rtc_state.is_in_rtc_room, 40.0):
		return

	when("the owner mutes itself")
	then_done("set_muted_async returns true", await me.set_muted_async(true), me)
	then("the owner's member is muted", me.is_muted())
	then_done("and unmuting returns true", await me.set_muted_async(false), me)
	then("the owner's member is no longer muted", not me.is_muted())

	when("the owner mutes the member on its own device")
	then_done("set_muted_async returns true", await other.set_muted_async(true), other)
	then("the member is muted for the owner", other.is_muted() and other.rtc_state.is_locally_muted)
	then("rtc_state_updated was emitted for the member", updates.count > 0)
	then_done("the deprecated toggle_mute_member_async unmutes it", await other.toggle_mute_member_async(), other)
	then("the member is no longer muted for the owner", not other.is_muted())

	when("the owner hard mutes the member")
	then_done("set_hard_muted_async returns true", await other.set_hard_muted_async(true), other)
	then("the member is hard muted for the owner", other.is_hard_muted())
	publish("hard_muted")
	if await receive("member_saw_hard_mute") == null:
		return
	then_done("the deprecated toggle_hard_mute_member_async lifts it", await other.toggle_hard_mute_member_async(), other)
	then("the member is no longer hard muted", not other.is_hard_muted())
	publish("hard_mute_lifted")

	when("the owner mutes itself in the lobby without a voice room")
	var plain_me: HLobbyMember = plain.get_current_member()
	then_failed("set_muted_async fails with InvalidState", not await plain_me.set_muted_async(true), plain_me, "HLobbyMember.set_muted_async", EOS.Result.InvalidState)
	await receive("member_done")


func member() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	when("the member joins the lobby with the voice room, with its microphone muted from the start")
	HLobbies.local_rtc_options.local_audio_device_input_starts_muted = true
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the member leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	then("the member sees the voice room and its name", lobby.rtc_room_enabled and lobby.rtc_room_name != "")
	await then_eventually("the member is connected to the voice room", func() -> bool: return lobby.rtc_room_connected, 30.0)
	publish("member_joined", HAuth.product_user_id)
	var me: HLobbyMember = lobby.get_current_member()
	var lobby_owner: HLobbyMember = lobby.get_owner()
	then("the member's own member is muted from the start", me.is_muted())
	await then_eventually("the member sees the owner in the voice room", func() -> bool: return lobby_owner.rtc_state.is_in_rtc_room, 40.0)

	given("the owner hard muted the member")
	if await receive("hard_muted") == null:
		return
	await then_eventually("the member sees itself as hard muted", func() -> bool: return me.is_hard_muted(), 30.0)

	when("the member, who is not the owner, hard mutes the owner")
	then_failed("set_hard_muted_async fails with LobbyNotOwner", not await lobby_owner.set_hard_muted_async(true), lobby_owner, "HLobbyMember.set_hard_muted_async", EOS.Result.LobbyNotOwner)
	publish("member_saw_hard_mute")
	if await receive("hard_mute_lifted") == null:
		return
	then_done("the member unmutes itself", await me.set_muted_async(false), me)
	then("and is no longer muted", not me.is_muted())
	await then_eventually("the member sees the hard mute lifted", func() -> bool: return not me.is_hard_muted(), 30.0)
	publish("member_done")
