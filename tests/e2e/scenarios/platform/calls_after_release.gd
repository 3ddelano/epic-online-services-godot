extends "../../scenario.gd"

const TITLE := "After the platform is released nobody is logged in and calls fail with NotConfigured"
const PLAYERS := {"player": "device"}
const COVERS := ["HPlatform.is_ready", "HAuth.is_logged_in", "HAuth.has_epic_account", "HPlatform.setup_eos_async", "HPlatform.get_network_status", "HPlatform.set_network_status", "HPlatform.is_interface_available", "HAuth.logout_async", "HAuth.login_anonymous_async", "HStats.ingest_stat_async", "HStorage.load_async", "HAchievements.get_player_achievements_async", "HLeaderboards.get_leaderboard_records_async", "EOS.Platform.PlatformInterface.release", "EOS.Platform.PlatformInterface.is_created"]


func player() -> void:
	given("a signed in player on a ready platform")
	then("the platform is ready and the player is logged in", HPlatform.is_ready() and HAuth.is_logged_in())

	when("the game releases the platform")
	EOS.Platform.PlatformInterface.release()
	then("is_ready is false", not HPlatform.is_ready())
	then("the SDK has no platform", not EOS.Platform.PlatformInterface.is_created())
	then("nobody is logged in", not HAuth.is_logged_in() and not HAuth.has_epic_account())
	then_equal("the network status is Disabled", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Disabled)

	when("the game calls the high-level API anyway")
	forget_failures()
	then_failed("set_network_status fails", not HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online), HPlatform, "HPlatform.set_network_status", EOS.Result.NotConfigured)
	then_failed("is_interface_available fails", not HPlatform.is_interface_available("Stats"), HPlatform, "HPlatform.is_interface_available", EOS.Result.NotConfigured)
	then_failed("logout_async fails", not await HAuth.logout_async(), HAuth, "HAuth.logout_async", EOS.Result.NotConfigured)
	then_failed("login_anonymous_async fails", not await HAuth.login_anonymous_async(player_name()), HAuth, "HAuth.login_anonymous_async", EOS.Result.NotConfigured)
	then_failed("ingest_stat_async fails", not await HStats.ingest_stat_async("stat_sum", 1), HStats, "HStats.ingest_stat_async", EOS.Result.NotConfigured)
	then_failed("load_async returns null", await HStorage.load_async(tag + "-never.dat") == null, HStorage, "HStorage.load_async", EOS.Result.NotConfigured)
	then_failed("get_player_achievements_async returns an empty array", (await HAchievements.get_player_achievements_async()).is_empty(), HAchievements, "HAchievements.get_player_achievements_async", EOS.Result.NotConfigured)
	then_failed("get_leaderboard_records_async returns an empty array", (await HLeaderboards.get_leaderboard_records_async("any")).is_empty(), HLeaderboards, "HLeaderboards.get_leaderboard_records_async", EOS.Result.NotConfigured)

	when("the game sets the platform up again")
	then_failed("setup_eos_async fails, since the platform is created once per run", not await HPlatform.setup_eos_async(credentials()), HPlatform, "HPlatform.setup_eos_async", EOS.Result.AlreadyConfigured)
	then("the platform is still not ready", not HPlatform.is_ready())
