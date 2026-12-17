extends "../../scenario.gd"

const TITLE := "When the owner leaves, a member takes over a lobby with host migration, and a lobby without it closes"
const PLAYERS := {"owner": "device", "member": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async", "HLobby.leave_async", "HLobby.is_owner", "HLobby.is_active", "HLobbies.get_joined_lobbies"]


func owner() -> void:
	given("the owner has one lobby with host migration and one without")
	var migrating: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(migrating != null, HLobbies):
		return
	cleanup("the owner leaves the lobby with host migration", func() -> bool: return not migrating.is_active() or await migrating.leave_async())
	var closing: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, allow_host_migration = false})
	if not done(closing != null, HLobbies):
		return
	cleanup("the owner leaves the lobby without host migration", func() -> bool: return not closing.is_active() or await closing.leave_async())
	then("the lobbies report their host migration setting", migrating.allow_host_migration and not closing.allow_host_migration)
	then_equal("the player is in both lobbies, which a player without an Epic account can be", HLobbies.get_joined_lobbies().size(), 2)
	publish("lobby_ids", [migrating.lobby_id, closing.lobby_id])
	if await receive("member_joined") == null:
		return
	await then_eventually("the owner sees the member in both", func() -> bool: return migrating.members.size() == 2 and closing.members.size() == 2, 20.0)
	var reasons: Array[int] = []
	migrating.left.connect(func(reason: HLobby.LeaveReason) -> void: reasons.append(reason))
	closing.left.connect(func(reason: HLobby.LeaveReason) -> void: reasons.append(reason))

	when("the owner leaves both lobbies")
	then_done("leave_async returns true for the lobby with host migration", await migrating.leave_async(), migrating)
	then_done("leave_async returns true for the lobby without it", await closing.leave_async(), closing)
	then_equal("both emitted left with LEFT", reasons, [HLobby.LeaveReason.LEFT, HLobby.LeaveReason.LEFT] as Array[int])
	then("the owner is in no lobby", HLobbies.get_joined_lobbies().is_empty() and not migrating.is_active() and not closing.is_active())
	publish("owner_left")
	await receive("member_done")


func member() -> void:
	var ids: Variant = await receive("lobby_ids")
	if not ids is Array:
		return
	var lobby_ids: Array = ids
	given("the member is in both of the owner's lobbies")
	var migrating: HLobby = await HLobbies.join_by_id_async(lobby_ids[0])
	if not done(migrating != null, HLobbies):
		return
	cleanup("the member destroys the lobby it took over", _close.bind(migrating))
	var closing: HLobby = await HLobbies.join_by_id_async(lobby_ids[1])
	if not done(closing != null, HLobbies):
		return
	cleanup("the member leaves the lobby without host migration", func() -> bool: return not closing.is_active() or await closing.leave_async())
	var events := {"owner_changed": 0, "migrating_left": 0, "closing_left": 0, "reason": -1}
	migrating.lobby_owner_changed.connect(func() -> void: events.owner_changed += 1)
	migrating.left.connect(func(_reason: HLobby.LeaveReason) -> void: events.migrating_left += 1)
	var on_closed := func(reason: HLobby.LeaveReason) -> void:
		events.closing_left += 1
		events.reason = reason
	closing.left.connect(on_closed)
	publish("member_joined")

	given("the owner left both lobbies")
	if await receive("owner_left") == null:
		return
	await then_eventually("the member becomes the owner of the lobby with host migration", func() -> bool: return migrating.is_owner(), 40.0)
	then("lobby_owner_changed was emitted and the lobby is still active", events.owner_changed == 1 and migrating.is_active() and events.migrating_left == 0)
	await then_eventually("the member is alone in it", func() -> bool: return migrating.members.size() == 1, 20.0)
	await then_eventually("the lobby without host migration emits left", func() -> bool: return events.closing_left > 0, 40.0)
	then_equal("the reason is DESTROYED", events.reason, HLobby.LeaveReason.DESTROYED)
	then("it is no longer active and HLobbies tracks only the other one", not closing.is_active() and HLobbies.get_joined_lobbies() == ([migrating] as Array[HLobby]))

	when("the member leaves the lobby that is already gone")
	then_failed("leave_async fails with InvalidState without asking EOS", not await closing.leave_async(), closing, "HLobby.leave_async", EOS.Result.InvalidState)

	when("the member destroys the lobby it took over")
	then_done("destroy_async returns true", await migrating.destroy_async(), migrating)
	publish("member_done")


func _close(lobby: HLobby) -> bool:
	if not lobby.is_active():
		return true
	if lobby.is_owner():
		return await lobby.destroy_async()
	return await lobby.leave_async()
