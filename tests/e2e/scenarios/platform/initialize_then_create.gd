extends "../../scenario.gd"

const TITLE := "A game initializes the SDK and creates the platform in two steps"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HPlatform.initialize_async", "HPlatform.create_platform_async", "HPlatform.is_ready", "HAuth.login_anonymous_async"]


func player() -> void:
	var events := {"initialized": 0, "created": 0}
	HPlatform.platform_initialized.connect(func() -> void: events.initialized += 1)
	HPlatform.platform_created.connect(func() -> void: events.created += 1)
	var creds: HCredentials = credentials()

	when("the game initializes the SDK")
	var init_opts := EOS.Platform.InitializeOptions.new()
	init_opts.product_name = creds.product_name
	init_opts.product_version = creds.product_version
	then_done("initialize_async returns true", await HPlatform.initialize_async(init_opts), HPlatform)
	then("the SDK is initialized but the platform is not ready", EOS.Platform.PlatformInterface.is_initialized() and not HPlatform.is_ready())
	then_equal("platform_initialized was emitted once", events.initialized, 1)

	when("the game initializes it again")
	then_done("initialize_async returns true", await HPlatform.initialize_async(init_opts), HPlatform)
	then_equal("platform_initialized was not emitted again", events.initialized, 1)

	when("the game creates the platform without a client secret")
	var create_opts := EOS.Platform.CreateOptions.new()
	create_opts.product_id = creds.product_id
	create_opts.sandbox_id = creds.sandbox_id
	create_opts.deployment_id = creds.deployment_id
	create_opts.client_id = creds.client_id
	create_opts.encryption_key = creds.encryption_key
	create_opts.cache_directory = HPlatform.cache_directory
	then_failed("create_platform_async fails", not await HPlatform.create_platform_async(create_opts), HPlatform, "HPlatform.create_platform_async", EOS.Result.InvalidParameters)
	then("the platform is not ready", not HPlatform.is_ready())

	when("the game creates the platform with every credential")
	create_opts.client_secret = creds.client_secret
	then_done("create_platform_async returns true", await HPlatform.create_platform_async(create_opts), HPlatform)
	then("the platform is ready", HPlatform.is_ready())
	then_equal("platform_created was emitted once", events.created, 1)

	when("the game creates it again")
	then_failed("create_platform_async fails", not await HPlatform.create_platform_async(create_opts), HPlatform, "HPlatform.create_platform_async", EOS.Result.AlreadyConfigured)

	when("a player signs in on the platform made this way")
	then_done("the player is signed in", await sign_in(), HAuth)
	then("the player has a product user id", HAuth.is_logged_in())
