class InitializeOptions extends RefCounted:
	var product_name: String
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
	var client_id: String
	var client_secret: String
	var deployment_id: String
	var encryption_key: String
	var product_id: String
	var sandbox_id: String

	var cache_directory: String = ProjectSettings.globalize_path("user://eosg-cache")
	var flags: int = 0 ## See [enum EOS.Platform.PlatformFlags]
	var is_server: bool
	var override_country_code: String
	var override_locale_code: String
	var tick_budget_in_milliseconds: int
	var task_network_timeout_seconds = null ## float

	var rtc_options: RTCOptions = RTCOptions.new()

	func _to_string() -> String:
		return _ObjectString.describe(self, "EOS.Platform.CreateOptions", PackedStringArray(["client_secret", "encryption_key"]))

class PlatformInterface:
	static func create(options: CreateOptions) -> bool:
		return IEOS.platform_interface_create(options)

	## Ids of the notifications subscribed when the platform was created, by signal name. Pass one to the interface's [code]remove_notify_*[/code] function to stop that signal. A notification the SDK could not subscribe to is left out, and the Dictionary is empty while no platform exists.
	static func get_notification_ids() -> Dictionary:
		return IEOS.platform_interface_get_notification_ids()

	## Whether the SDK gave the plugin each interface, by the interface's name in [code]EOS[/code] ([code]"Mods"[/code], [code]"AntiCheatClient"[/code], ...). An interface the platform doesn't provide, such as Mods on Linux, is [code]false[/code], and calling it prints an engine error. Every interface is [code]false[/code] while no platform exists.
	static func get_interface_availability() -> Dictionary:
		return IEOS.platform_interface_get_interface_availability()

	static func initialize(options: InitializeOptions) -> Result:
		return IEOS.platform_interface_initialize(options)

	static func release() -> void:
		IEOS.platform_interface_release()

	static func shutdown() -> Result:
		return IEOS.platform_interface_shutdown()
