extends "../../scenario.gd"

const TITLE := "A join on EOS that cannot work fails with the reason, a cancelled one is not a failure, and a logout ends the game"
const PLAYERS := {"owner": "device", "player": "device"}
const COVERS := ["HMultiplayer.join_async", "HMultiplayer.host_async", "HMultiplayer.leave_async", "HMultiplayer.is_active", "HAuth.logout_async"]
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _events := {"joined": 0, "join_failed": 0, "ended": []}


func owner() -> void:
	given("the owner has a plain lobby and runs no game in it")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 4, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the owner destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	publish("lobby_id", lobby.lobby_id)
	await receive("player_done")
	then_equal("the owner is alone in its lobby again", lobby.members.size(), 1)


func player() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	HMultiplayer.joined.connect(func() -> void: _events.joined += 1)
	HMultiplayer.join_failed.connect(func() -> void: _events.join_failed += 1)
	HMultiplayer.ended.connect(func(reason: HMultiplayer.EndReason) -> void: _events.ended.append(reason))
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return

	when("the player joins a lobby id that does not exist")
	then_failed("join_async fails with NotFound", not await HMultiplayer.join_async(UNKNOWN_ID), HMultiplayer, "HMultiplayer.join_async", EOS.Result.NotFound)
	then_equal("join_failed was emitted", _events.join_failed, 1)

	when("the player joins something that is neither a lobby nor a lobby id")
	then_failed("join_async fails with InvalidParameters", not await HMultiplayer.join_async(42), HMultiplayer, "HMultiplayer.join_async", EOS.Result.InvalidParameters)
	then_equal("join_failed was emitted", _events.join_failed, 2)

	when("the player hosts with a lobby setting HMultiplayer does not take")
	then_failed("host_async fails with InvalidParameters", not await HMultiplayer.host_async({bucket_id = tag, rtc_room_enabled = true}), HMultiplayer, "HMultiplayer.host_async", EOS.Result.InvalidParameters)

	when("the player joins the lobby whose owner runs no game, with a join timeout of 3 seconds")
	HMultiplayer.join_timeout = 3.0
	var started: int = Time.get_ticks_msec()
	then_failed("join_async fails with TimedOut", not await HMultiplayer.join_async(lobby_id), HMultiplayer, "HMultiplayer.join_async", EOS.Result.TimedOut)
	var waited: float = (Time.get_ticks_msec() - started) / 1000.0
	then("after about the join timeout", waited > 2.5 and waited < 15.0, "%.1f s" % waited)
	then("join_failed was emitted, and neither joined nor ended", _events.join_failed == 3 and _events.joined == 0 and _events.ended.is_empty())
	await then_eventually("the player is out of the lobby again and no game is active", func() -> bool: return not HMultiplayer.is_active() and HMultiplayer.lobby == null and HLobbies.get_joined_lobbies().is_empty(), 20.0)

	when("the player joins it again and calls leave_async while the join waits")
	HMultiplayer.join_timeout = 20.0
	var join := {"done": false, "ok": true, "result": EOS.Result.Success, "result_in_signal": EOS.Result.Success}
	var on_failed := func() -> void: join.result_in_signal = HMultiplayer.last_result
	HMultiplayer.join_failed.connect(on_failed)
	var run_join := func() -> void:
		join.ok = await HMultiplayer.join_async(lobby_id)
		join.result = HMultiplayer.last_result
		join.done = true
	run_join.call()
	await sleep(2.0)
	then("the join is still waiting", not join.done)
	var left: bool = await HMultiplayer.leave_async()
	then_equal("leave_async returns with Success", HMultiplayer.last_result, EOS.Result.Success)
	await then_eventually("join_async returns", func() -> bool: return join.done, 20.0)
	then("it returned false", not join.ok)
	then_equal("last_result is Canceled when join_failed is emitted", join.result_in_signal, EOS.Result.Canceled)
	then_equal("and when join_async returns", join.result, EOS.Result.Canceled)
	then_no_failures("the cancel is not reported as a failure")
	then("leave_async returned true", left)
	then("join_failed was emitted and ended was not", _events.join_failed == 4 and _events.ended.is_empty())
	await then_eventually("the player is in no lobby", func() -> bool: return HLobbies.get_joined_lobbies().is_empty() and not HMultiplayer.is_active(), 20.0)
	publish("player_done")

	when("the player hosts a game and logs out")
	if not then_done("host_async returns true", await HMultiplayer.host_async({max_players = 2, bucket_id = tag}), HMultiplayer):
		return
	cleanup("the player leaves the game", func() -> bool: return not HMultiplayer.is_active() or await HMultiplayer.leave_async())
	then_done("logout_async returns true", await HAuth.logout_async(), HAuth)
	then_equal("the game ended with LEFT", _events.ended, [HMultiplayer.EndReason.LEFT])
	then("no game is active", not HMultiplayer.is_active() and HMultiplayer.lobby == null)

	when("the player hosts while logged out")
	then_failed("host_async fails with InvalidUser", not await HMultiplayer.host_async({bucket_id = tag}), HMultiplayer, "HMultiplayer.host_async", EOS.Result.InvalidUser)
