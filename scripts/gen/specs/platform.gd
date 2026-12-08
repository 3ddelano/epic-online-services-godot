class InitializeOptions extends RefCounted:
	## The game's name. Required.
	var product_name: String
	## The game's version, such as [code]"1.0"[/code]. Required.
	var product_version: String

	## Android only. Full path of the internal directory the SDK uses. Leave empty to let the SDK choose.
	var android_internal_directory: String
	## Android only. Full path of the external directory the SDK uses. Leave empty to let the SDK choose.
	var android_external_directory: String

	func _to_string() -> String:
		return _ObjectString.describe(self, "EOS.Platform.InitializeOptions")

class RTCOptions extends RefCounted:
	var background_mode = null ## See [enum EOS.Platform.RTCBackgroundMode]

	func _to_string() -> String:
		return _ObjectString.describe(self, "EOS.Platform.RTCOptions")

class CreateOptions extends RefCounted:
	## The client id from the Developer Portal.
	var client_id: String
	## The client secret from the Developer Portal.
	var client_secret: String
	## The deployment id from the Developer Portal.
	var deployment_id: String
	## A 64 character hex string that encrypts Player Data Storage and Title Storage files. Leave it empty to go without those interfaces.
	var encryption_key: String
	## The product id from the Developer Portal.
	var product_id: String
	## The sandbox id from the Developer Portal.
	var sandbox_id: String

	## The absolute path of the folder where the SDK caches data, such as storage files. It is created when missing.
	var cache_directory: String = ProjectSettings.globalize_path("user://eosg-cache")
	var flags: int = 0 ## See [enum EOS.Platform.PlatformFlags]
	## [code]true[/code] for a dedicated server, which has no local user.
	var is_server: bool
	## A country code to use for the logged in user instead of theirs.
	var override_country_code: String
	## A locale code, such as [code]"en"[/code], to use for the logged in user instead of theirs.
	var override_locale_code: String
	## The most milliseconds each tick may spend on the SDK's work, or [code]0[/code] for no limit.
	var tick_budget_in_milliseconds: int
	## A float: how many seconds the SDK waits for the network before a task fails. [code]null[/code] keeps the SDK's default.
	var task_network_timeout_seconds = null

	## Options of the voice interfaces. Set it to [code]null[/code] to create the platform without them.
	var rtc_options: RTCOptions = RTCOptions.new()

	func _to_string() -> String:
		return _ObjectString.describe(self, "EOS.Platform.CreateOptions", PackedStringArray(["client_secret", "encryption_key"]))

class PlatformInterface:
	## Creates the platform with [url=https://dev.epicgames.com/docs/api-ref/functions/eos-platform-create]EOS_Platform_Create[/url] after [method initialize], and gets every interface. Returns [code]false[/code] when the SDK could not create it, or when a platform already exists. [method HPlatform.setup_eos_async] calls it for you.
	static func create(options: CreateOptions) -> bool:
		return IEOS.platform_interface_create(options)

	## Ids of the notifications subscribed when the platform was created, by signal name. Pass one to the interface's [code]remove_notify_*[/code] function to stop that signal. A notification the SDK could not subscribe to is left out, and the Dictionary is empty while no platform exists. It lists only those default subscriptions and doesn't change after creation: an id you removed stays in it, and an id from your own [code]add_notify_*[/code] call isn't added, so keep those yourself.
	static func get_notification_ids() -> Dictionary:
		return IEOS.platform_interface_get_notification_ids()

	## Whether the SDK gave the plugin each interface, by the interface's name in [code]EOS[/code] ([code]"Mods"[/code], [code]"AntiCheatClient"[/code], ...). An interface the platform doesn't provide, such as Mods on Linux, is [code]false[/code], and calling it prints an engine error. Every interface is [code]false[/code] while no platform exists.
	static func get_interface_availability() -> Dictionary:
		return IEOS.platform_interface_get_interface_availability()

	## Initializes the SDK with [url=https://dev.epicgames.com/docs/api-ref/functions/eos-initialize]EOS_Initialize[/url], once per run before [method create], and forwards its log as [signal IEOS.logging_interface_log_message].
	static func initialize(options: InitializeOptions) -> Result:
		return IEOS.platform_interface_initialize(options)

	## Whether the SDK is initialized: [method initialize] worked and [method shutdown] wasn't called since.
	static func is_initialized() -> bool:
		return IEOS.platform_interface_is_initialized()

	## Whether a platform exists: [method create] worked and [method release] or [method shutdown] wasn't called since.
	static func is_created() -> bool:
		return IEOS.platform_interface_is_created()

	## Releases the platform with [url=https://dev.epicgames.com/docs/api-ref/functions/eos-platform-release]EOS_Platform_Release[/url], stops the P2P packet mediator and drops the interface handles and pending requests. The SDK stays initialized, so [method create] can make a new platform.
	static func release() -> void:
		IEOS.platform_interface_release()

	## Releases the platform, then shuts the SDK down with [url=https://dev.epicgames.com/docs/api-ref/functions/eos-shutdown]EOS_Shutdown[/url]. The SDK can't be initialized again in the same run.
	static func shutdown() -> Result:
		return IEOS.platform_interface_shutdown()
