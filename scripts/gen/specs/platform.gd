enum PlatformFlags {
	None = 0x0,
	LoadingInEditor = 0x00001,
	DisableOverlay = 0x00002,
	DisableSocialOverlay = 0x00004,
	Reserved1 = 0x00008,
	WindowsEnableOverlayD3D9 = 0x00010,
	WindowsEnableOverlayD3D10 = 0x00020,
	WindowsEnableOverlayOpengl = 0x00040,
	ConsoleEnableOverlayAutomaticUnloading = 0x00080,
	EnableOverlayDebugLogging = 0x00100,
}

enum RTCBackgroundMode {
	LeaveRooms = 0,
	KeepRoomsAlive = 1,
}

class InitializeOptions extends BaseClass:
	func _init():
		super._init("InitializeOptions")

	var product_name: String
	var product_version: String

	## Android only. Full path of the internal directory the SDK uses. Leave empty to let the SDK choose.
	var android_internal_directory: String
	## Android only. Full path of the external directory the SDK uses. Leave empty to let the SDK choose.
	var android_external_directory: String

class RTCOptions extends BaseClass:
	func _init():
		super._init("RTCOptions")

	var background_mode = null ## See [enum EOS.Platform.RTCBackgroundMode]

class CreateOptions extends BaseClass:
	func _init():
		super._init("CreateOptions")

	var client_id: String
	var client_secret: String
	var deployment_id: String
	var encryption_key: String
	var product_id: String
	var sandbox_id: String

	var cache_directory = ProjectSettings.globalize_path("user://eosg-cache")
	var flags: int = 0 ## See [enum EOS.Platform.PlatformFlags]
	var is_server: bool
	var override_country_code: String
	var override_locale_code: String
	var tick_budget_in_milliseconds: int
	var task_network_timeout_seconds = null ## float

	var rtc_options: RTCOptions = RTCOptions.new()

class PlatformInterface:
	static func create(options: CreateOptions) -> bool:
		return IEOS.platform_interface_create(options)

	static func get_desktop_crossplay_status_info() -> Dictionary:
		return IEOS.platform_interface_get_desktop_crossplay_status_info()

	## Ids of the notifications subscribed when the platform was created, by signal name. Pass one to the interface's [code]remove_notify_*[/code] function to stop that signal. A notification the SDK could not subscribe to is left out, and the Dictionary is empty while no platform exists.
	static func get_notification_ids() -> Dictionary:
		return IEOS.platform_interface_get_notification_ids()

	static func initialize(options: InitializeOptions) -> Result:
		return IEOS.platform_interface_initialize(options)

	static func release() -> void:
		IEOS.platform_interface_release()

	static func shutdown() -> Result:
		return IEOS.platform_interface_shutdown()
