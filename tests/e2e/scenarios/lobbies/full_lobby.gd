extends "../../scenario.gd"

const TITLE := "A full lobby turns a second player away until its owner adds a slot"
const PLAYERS := {"owner": "device", "guest": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async", "HLobby.can_invite", "HLobby.invite_async", "HLobby.update_async"]


func owner() -> void:
	when("the owner creates a lobby with no slot, with 65 slots or with an empty bucket id")
	for settings: Dictionary in [{max_players = 0, bucket_id = tag}, {max_players = 65, bucket_id = tag}, {max_players = 2, bucket_id = ""}]:
		then_failed("create_lobby_async fails with InvalidParameters for %d slots in a bucket id of %d characters" % [settings.max_players, str(settings.bucket_id).length()], await HLobbies.create_lobby_async(settings) == null, HLobbies, "HLobbies.create_lobby_async", EOS.Result.InvalidParameters)
	then("the player is in no lobby", HLobbies.get_joined_lobbies().is_empty())

	given("the owner has a lobby with one slot, which it fills itself")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 1, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	then_equal("the lobby has one slot", lobby.max_members, 1)
	then_equal("and no open slot", lobby.open_slots, 0)
	var guest_id: String = await receive_text("guest_id")
	if guest_id == "":
		return
	then("the owner cannot invite the guest to the full lobby", not lobby.can_invite(guest_id))
	publish("lobby_id", lobby.lobby_id)
	if await receive("guest_turned_away") == null:
		return
	then_equal("the owner is still alone", lobby.members.size(), 1)

	when("the owner raises the lobby to two slots and sends the update")
	lobby.max_members = 2
	then_done("update_async returns true", await lobby.update_async(), lobby)
	then_equal("the lobby has an open slot", lobby.open_slots, 1)
	then("the owner can invite the guest now", lobby.can_invite(guest_id))
	publish("slot_added")
	if await receive("guest_joined") == null:
		return
	await then_eventually("the owner sees the guest", func() -> bool: return lobby.members.size() == 2, 20.0)
	await then_eventually("and no open slot", func() -> bool: return lobby.open_slots == 0, 20.0)

	when("the owner makes the lobby smaller than its two members")
	lobby.max_members = 1
	then_failed("update_async fails with LimitExceeded", not await lobby.update_async(), lobby, "HLobby.update_async", EOS.Result.LimitExceeded)
	then_equal("both players are still in the lobby", lobby.members.size(), 2)
	lobby.max_members = 2
	then_done("with two slots again update_async works", await lobby.update_async(), lobby)
	publish("owner_done")


func guest() -> void:
	publish("guest_id", HAuth.product_user_id)
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return

	when("the guest joins the full lobby by its id")
	then_failed("join_by_id_async fails with LobbyTooManyPlayers", await HLobbies.join_by_id_async(lobby_id) == null, HLobbies, "HLobbies.join_by_id_async", EOS.Result.LobbyTooManyPlayers)
	then("the guest is in no lobby", HLobbies.get_joined_lobbies().is_empty())
	publish("guest_turned_away")

	given("the owner added a slot")
	if await receive("slot_added") == null:
		return
	when("the guest joins again")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not then_done("join_by_id_async returns the lobby", lobby != null, HLobbies):
		return
	cleanup("the guest leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	then_equal("the guest sees no open slot", lobby.open_slots, 0)
	publish("guest_joined")
	await receive("owner_done")
