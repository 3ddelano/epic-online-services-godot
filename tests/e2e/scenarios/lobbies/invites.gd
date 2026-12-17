extends "../../scenario.gd"

const TITLE := "A player invites another to its lobby, who rejects the first invite and joins with the second, then invites back"
const PLAYERS := {"owner": "device", "guest": "device"}
const COVERS := ["HLobby.invite_async", "HLobby.can_invite", "HLobbies.query_invites_async", "HLobbies.get_lobby_by_invite_id", "HLobbies.reject_invite_async", "HLobbies.join_by_invite_async", "HLobby.leave_async"]
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _invites: Array[Dictionary] = []


func owner() -> void:
	HLobbies.lobby_invite_received.connect(_on_invite)
	given("the owner has an invite-only lobby for two players")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, permission_level = EOS.Lobby.LobbyPermissionLevel.InviteOnly})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	var guest_id: String = await receive_text("guest_id")
	if guest_id == "":
		return
	publish("owner_id", HAuth.product_user_id)
	then("the owner can invite the guest", lobby.can_invite(guest_id))
	then("but not itself or an id that is not a product user id", not lobby.can_invite(HAuth.product_user_id) and not lobby.can_invite("guest"))

	when("the owner invites the guest")
	await sleep(2.0)
	then_done("invite_async returns true", await lobby.invite_async(guest_id), lobby)
	publish("first_invite_sent")
	if await receive("first_invite_rejected") == null:
		return

	when("the owner invites the guest again")
	then_done("invite_async returns true", await lobby.invite_async(guest_id), lobby)
	publish("second_invite_sent")
	if await receive("guest_joined") == null:
		return
	await then_eventually("the owner sees the guest in the lobby", func() -> bool: return lobby.members.size() == 2, 20.0)
	then("the owner can no longer invite the guest, who is in the full lobby", not lobby.can_invite(guest_id))

	when("the owner invites an id that is not a product user id")
	then_failed("invite_async fails with InvalidParameters", not await lobby.invite_async("guest"), lobby, "HLobby.invite_async", EOS.Result.InvalidParameters)
	publish("owner_checked")

	given("the guest left and made a lobby of its own")
	if await receive("guest_lobby_ready") == null:
		return
	await then_eventually("the owner gets an invite from the guest", func() -> bool: return _invite_from(guest_id) != "", 40.0)
	var invite_id: String = _invite_from(guest_id)
	if invite_id == "":
		return
	var invited_to: HLobby = HLobbies.get_lobby_by_invite_id(invite_id)
	then("the invite is for a lobby the guest owns", invited_to != null and invited_to.owner_product_user_id == guest_id and not invited_to.is_active(), result_of(HLobbies))

	when("the owner rejects the invite")
	then_done("reject_invite_async returns true", await HLobbies.reject_invite_async(invite_id), HLobbies)
	await then_eventually("query_invites_async no longer returns it", func() -> bool: return not invite_id in await HLobbies.query_invites_async(), 20.0)
	publish("owner_done")


func guest() -> void:
	HLobbies.lobby_invite_received.connect(_on_invite)
	await sleep(2.0)
	publish("guest_id", HAuth.product_user_id)
	var owner_id: String = await receive_text("owner_id")
	if owner_id == "":
		return

	given("the owner invited the guest")
	if await receive("first_invite_sent") == null:
		return
	await then_eventually("the guest gets lobby_invite_received from the owner", func() -> bool: return _invite_from(owner_id) != "", 40.0)
	var first: String = _invite_from(owner_id)
	if first == "":
		return
	await then_eventually("query_invites_async returns the invite", func() -> bool: return first in await HLobbies.query_invites_async(), 30.0)
	var invited_to: HLobby = HLobbies.get_lobby_by_invite_id(first)
	then("get_lobby_by_invite_id returns the owner's lobby without joining it", invited_to != null and invited_to.owner_product_user_id == owner_id and not invited_to.is_active(), result_of(HLobbies))
	then("the guest is in no lobby yet", HLobbies.get_joined_lobbies().is_empty())

	when("the guest rejects the invite")
	then_done("reject_invite_async returns true", await HLobbies.reject_invite_async(first), HLobbies)
	await then_eventually("query_invites_async no longer returns it", func() -> bool: return not first in await HLobbies.query_invites_async(), 20.0)
	_invites.clear()
	publish("first_invite_rejected")

	given("the owner invited the guest again")
	if await receive("second_invite_sent") == null:
		return
	await then_eventually("the guest gets a second invite", func() -> bool: return _invite_from(owner_id) != "", 40.0)
	var second: String = _invite_from(owner_id)
	if second == "":
		return

	when("the guest joins with the invite")
	var lobby: HLobby = await HLobbies.join_by_invite_async(second)
	if not then_done("join_by_invite_async returns the invite-only lobby", lobby != null, HLobbies):
		return
	cleanup("the guest leaves the owner's lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	then("the guest is a member and the owner owns it", lobby.is_active() and lobby.is_owner(owner_id) and lobby.members.size() == 2)
	publish("guest_joined")
	if await receive("owner_checked") == null:
		return

	when("the guest rejects an empty invite id")
	then_failed("reject_invite_async fails with InvalidParameters", not await HLobbies.reject_invite_async(""), HLobbies, "HLobbies.reject_invite_async", EOS.Result.InvalidParameters)

	when("the guest reads the lobby of an invite id EOS does not know")
	then("get_lobby_by_invite_id returns null and reports the failure", HLobbies.get_lobby_by_invite_id(UNKNOWN_ID) == null and HLobbies.last_result != EOS.Result.Success, result_of(HLobbies))

	when("the guest leaves and invites the owner to a lobby of its own")
	then_done("leave_async returns true", await lobby.leave_async(), lobby)
	var own: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(own != null, HLobbies):
		return
	cleanup("the guest destroys its own lobby", func() -> bool: return not own.is_active() or await own.destroy_async())
	then_done("invite_async returns true", await own.invite_async(owner_id), own)
	publish("guest_lobby_ready")
	await receive("owner_done")


func _on_invite(invite_id: String, sender_product_user_id: String) -> void:
	_invites.append({"id": invite_id, "sender": sender_product_user_id})


func _invite_from(sender: String) -> String:
	for invite: Dictionary in _invites:
		if invite.sender == sender:
			return invite.id
	return ""
