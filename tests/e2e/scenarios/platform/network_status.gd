extends "../../scenario.gd"

const TITLE := "A game tells EOS it is offline: backend calls time out after task_network_timeout_seconds and work again when online"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HPlatform.set_network_status", "HPlatform.get_network_status", "HStats.get_stats_async", "EOS.Platform.PlatformInterface.get_network_status"]
const WAIT_S := 4.0


func player() -> void:
	given("the platform is set up with a task network timeout of %d seconds" % int(WAIT_S))
	HPlatform.task_network_timeout_seconds = WAIT_S
	if not await sign_in():
		return
	then_equal("the network status starts Online", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Online)
	await HStats.get_stats_async()
	then_equal("a backend call works", result_of(HStats), "Success")

	when("the game sets the network status to Offline")
	then_done("set_network_status returns true", HPlatform.set_network_status(EOS.Platform.NetworkStatus.Offline), HPlatform)
	then_equal("get_network_status returns Offline", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Offline)
	then_equal("the SDK reports the same status", EOS.Platform.PlatformInterface.get_network_status(), EOS.Platform.NetworkStatus.Offline)

	when("the game makes a backend call while offline")
	forget_failures()
	var start := Time.get_ticks_msec()
	var stats: Array[HStat] = await HStats.get_stats_async()
	var waited_s: float = (Time.get_ticks_msec() - start) / 1000.0
	then_failed("get_stats_async fails with TimedOut", stats.is_empty(), HStats, "HStats.get_stats_async", EOS.Result.TimedOut)
	then("it waited about the task network timeout, not the SDK's 30 seconds", waited_s > WAIT_S - 1.5 and waited_s < WAIT_S + 6.0, "%.1f s" % waited_s)

	when("the game sets the network status to Disabled")
	then_done("set_network_status returns true", HPlatform.set_network_status(EOS.Platform.NetworkStatus.Disabled), HPlatform)
	then_equal("get_network_status returns Disabled", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Disabled)

	when("the game sets the network status back to Online")
	then_done("set_network_status returns true", HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online), HPlatform)
	then_equal("get_network_status returns Online", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Online)
	var works := func() -> bool:
		await HStats.get_stats_async()
		return HStats.last_result == EOS.Result.Success
	await then_eventually("backend calls work again", works, 30.0)

	when("a call is waiting offline and the game goes back online before the timeout")
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Offline)
	var waiting := {"done": false, "ok": false}
	var call_stats := func() -> void:
		await HStats.get_stats_async()
		waiting.ok = HStats.last_result == EOS.Result.Success
		waiting.done = true
	call_stats.call()
	await sleep(1.0)
	then("the call is still waiting after a second", not waiting.done)
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online)
	await then_eventually("the call finishes", func() -> bool: return waiting.done, 20.0)
	then("it succeeded", waiting.ok, result_of(HStats))
