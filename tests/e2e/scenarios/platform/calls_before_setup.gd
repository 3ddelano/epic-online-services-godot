extends "../../scenario.gd"

const TITLE := "Calls made before the platform is set up fail with NotConfigured, and a wrong setup fails without creating it"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HPlatform.is_ready", "HPlatform.get_network_status", "HPlatform.set_network_status", "HPlatform.is_interface_available", "HPlatform.is_anticheat_client_available", "HPlatform.create_platform_async", "HPlatform.setup_eos_async", "HAuth.login_anonymous_async", "HAuth.logout_async", "HStats.get_stats_async", "HStorage.save_async", "HAchievements.get_achievement_definitions_async", "HLeaderboards.get_leaderboard_definitions_async", "HEcom.get_offers_async", "EOS.Platform.PlatformInterface.is_initialized", "EOS.Platform.PlatformInterface.is_created"]


func player() -> void:
	var events := {"login_error": 0, "initialized": 0, "created": 0}
	HAuth.login_error.connect(func(_code: EOS.Result) -> void: events.login_error += 1)
	HPlatform.platform_initialized.connect(func() -> void: events.initialized += 1)
	HPlatform.platform_created.connect(func() -> void: events.created += 1)

	given("the game has not set up the platform")
	then("is_ready is false", not HPlatform.is_ready())
	then("the SDK is neither initialized nor created", not EOS.Platform.PlatformInterface.is_initialized() and not EOS.Platform.PlatformInterface.is_created())
	then("nobody is logged in", not HAuth.is_logged_in() and not HAuth.has_epic_account())
	then_equal("the network status is Disabled", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Disabled)
	then("the anti-cheat client is not available, without a failure", not HPlatform.is_anticheat_client_available())

	when("the game calls the high-level API anyway")
	then_failed("set_network_status fails", not HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online), HPlatform, "HPlatform.set_network_status", EOS.Result.NotConfigured)
	then_failed("is_interface_available fails", not HPlatform.is_interface_available("Lobby"), HPlatform, "HPlatform.is_interface_available", EOS.Result.NotConfigured)
	then_failed("login_anonymous_async fails", not await HAuth.login_anonymous_async(player_name()), HAuth, "HAuth.login_anonymous_async", EOS.Result.NotConfigured)
	then_equal("login_error was emitted once", events.login_error, 1)
	then_failed("logout_async fails", not await HAuth.logout_async(), HAuth, "HAuth.logout_async", EOS.Result.NotConfigured)
	then_failed("get_stats_async returns an empty array", (await HStats.get_stats_async()).is_empty(), HStats, "HStats.get_stats_async", EOS.Result.NotConfigured)
	then_failed("save_async fails", not await HStorage.save_async(tag + "-never.dat", 1), HStorage, "HStorage.save_async", EOS.Result.NotConfigured)
	then_failed("get_achievement_definitions_async returns an empty array", (await HAchievements.get_achievement_definitions_async()).is_empty(), HAchievements, "HAchievements.get_achievement_definitions_async", EOS.Result.NotConfigured)
	then_failed("get_leaderboard_definitions_async returns an empty array", (await HLeaderboards.get_leaderboard_definitions_async()).is_empty(), HLeaderboards, "HLeaderboards.get_leaderboard_definitions_async", EOS.Result.NotConfigured)
	then_failed("get_offers_async returns an empty array", (await HEcom.get_offers_async()).is_empty(), HEcom, "HEcom.get_offers_async", EOS.Result.NotConfigured)

	when("the game creates the platform before initializing the SDK")
	var create_opts := EOS.Platform.CreateOptions.new()
	var creds: HCredentials = credentials()
	create_opts.product_id = creds.product_id
	create_opts.sandbox_id = creds.sandbox_id
	create_opts.deployment_id = creds.deployment_id
	create_opts.client_id = creds.client_id
	create_opts.client_secret = creds.client_secret
	then_failed("create_platform_async fails", not await HPlatform.create_platform_async(create_opts), HPlatform, "HPlatform.create_platform_async", EOS.Result.NotConfigured)

	when("the game sets up with no credentials in the Project Settings")
	then_failed("setup_eos_async fails", not await HPlatform.setup_eos_async(), HPlatform, "HPlatform.setup_eos_async", EOS.Result.InvalidParameters)

	when("the game sets up with an empty product name")
	var unnamed: HCredentials = credentials()
	unnamed.product_name = ""
	then_failed("setup_eos_async fails", not await HPlatform.setup_eos_async(unnamed), HPlatform, "HPlatform.setup_eos_async", EOS.Result.InvalidParameters)

	when("the game sets up with an empty client id")
	var no_client: HCredentials = credentials()
	no_client.client_id = ""
	then_failed("setup_eos_async fails", not await HPlatform.setup_eos_async(no_client), HPlatform, "HPlatform.setup_eos_async", EOS.Result.InvalidParameters)
	then("the platform is still not ready", not HPlatform.is_ready() and not EOS.Platform.PlatformInterface.is_created())
	then_equal("platform_created was never emitted", events.created, 0)

	when("the game sets up with the sample's credentials")
	then_done("setup_eos_async returns true", await HPlatform.setup_eos_async(credentials()), HPlatform)
	then("is_ready is true", HPlatform.is_ready())
	then("the SDK is initialized and created", EOS.Platform.PlatformInterface.is_initialized() and EOS.Platform.PlatformInterface.is_created())
	then_equal("platform_initialized and platform_created were emitted once each", [events.initialized, events.created], [1, 1])
	then_equal("the network status is Online", HPlatform.get_network_status(), EOS.Platform.NetworkStatus.Online)

	when("the game sets up a second time")
	forget_failures()
	then_failed("setup_eos_async fails", not await HPlatform.setup_eos_async(credentials()), HPlatform, "HPlatform.setup_eos_async", EOS.Result.AlreadyConfigured)
	then("the platform is still ready", HPlatform.is_ready())
	then_equal("platform_created was not emitted again", events.created, 1)
