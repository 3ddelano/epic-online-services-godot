extends "../../scenario.gd"

const TITLE := "Leaving or destroying a lobby that EOS no longer has ends the way the game asked"
const PLAYERS := {"player": "device"}
const COVERS := ["HLobby.leave_async", "HLobby.destroy_async", "HLobby.is_active", "HLobby.init_from_id", "EOS.Lobby.LobbyInterface.leave_lobby", "EOS.Lobby.LobbyInterface.destroy_lobby"]
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"


func player() -> void:
	given("the player has two lobbies")
	var lobbies: Array[HLobby] = []
	var reasons: Array[int] = []
	for index: int in 2:
		var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag, attributes = {e2e_map = "desert"}})
		if not done(lobby != null, HLobbies):
			return
		cleanup("the player destroys a lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
		lobby.left.connect(func(reason: HLobby.LeaveReason) -> void: reasons.append(reason))
		lobbies.append(lobby)

	when("a game fills a new HLobby from the id of the first lobby")
	var copy := HLobby.new()
	then("init_from_id returns true", copy.init_from_id(lobbies[0].lobby_id), result_of(copy))
	then("the copy has the lobby's id, owner, members and attributes", copy.lobby_id == lobbies[0].lobby_id and copy.is_owner() and copy.members.size() == 1 and copy.get_attribute_value("e2e_map") == "desert")

	when("it fills one from the id of a lobby the player is not in")
	var stranger := HLobby.new()
	then_failed("init_from_id fails and leaves the lobby empty", not stranger.init_from_id(UNKNOWN_ID) and stranger.lobby_id == "", stranger, "HLobby.init_from_id", EOS.Result.NotFound)

	given("the first lobby was left through the low-level API, behind the HLobby's back")
	var leave_opts := EOS.Lobby.LeaveLobbyOptions.new()
	leave_opts.lobby_id = lobbies[0].lobby_id
	var left: Dictionary = await EOS.Lobby.LobbyInterface.leave_lobby(leave_opts).completed
	if not check(EOS.is_success(left), EOS.result_str(left.result_code)):
		return
	then("the HLobby still counts as active", lobbies[0].is_active() and reasons.is_empty())

	when("the player leaves it")
	then_quiet("leave_async returns true without reporting a failure", await lobbies[0].leave_async(), lobbies[0], EOS.Result.Success)
	then_equal("the lobby emitted left with LEFT", reasons, [HLobby.LeaveReason.LEFT] as Array[int])
	then("it is no longer active or tracked", not lobbies[0].is_active() and HLobbies.get_joined_lobbies() == ([lobbies[1]] as Array[HLobby]))

	given("the second lobby was destroyed through the low-level API")
	var destroy_opts := EOS.Lobby.DestroyLobbyOptions.new()
	destroy_opts.lobby_id = lobbies[1].lobby_id
	var destroyed: Dictionary = await EOS.Lobby.LobbyInterface.destroy_lobby(destroy_opts).completed
	if not check(EOS.is_success(destroyed), EOS.result_str(destroyed.result_code)):
		return
	reasons.clear()

	when("the player destroys it")
	var was_active: bool = lobbies[1].is_active()
	var destroy_ok: bool = await lobbies[1].destroy_async()
	if was_active:
		then_quiet("destroy_async returns true without reporting a failure", destroy_ok, lobbies[1], EOS.Result.Success)
		then_equal("the lobby emitted left with DESTROYED", reasons, [HLobby.LeaveReason.DESTROYED] as Array[int])
	else:
		then_failed("the HLobby already saw the lobby close, so destroy_async fails with InvalidState", not destroy_ok, lobbies[1], "HLobby.destroy_async", EOS.Result.InvalidState)
	then("the player is in no lobby", HLobbies.get_joined_lobbies().is_empty())
