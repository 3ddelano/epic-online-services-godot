## Autoload that sets up the EOS platform: initializes the SDK, creates the platform from [HCredentials] and forwards the SDK log.
##
## [signal operation_failed] reports every failed HEOS call in one place.
extends Node

#region Signals

## Emitted when the EOS platform was initialized successfully
signal platform_initialized

## Emitted when the EOS platform was created successfully
signal platform_created

## Emitted when the EOS SDK produces a log message
## Use this signal to handle the log however you want
signal log_msg(msg: HLogMessage)

## Emitted once whenever an HEOS call that talks to EOS fails, so a game can show errors in one place.[br]
## [param operation] names the failed call, like [code]"HLobbies.search_by_lobby_id_async"[/code], and [param result_code] is why it failed. The object that made the call also stores [param result_code] in its [code]last_result[/code].
signal operation_failed(operation: String, result_code: EOS.Result)

#endregion


#region Constants

## Number of times to retry initializing the EOS SDK after a failure that may go away. [code]InvalidParameters[/code] and [code]IncompatibleVersion[/code] are not retried
const INITIALIZE_RETRY_COUNT: int = 10
## Delay between retries initializing the EOS SDK in seconds
const INITIALIZE_RETRY_DELAY_SEC: float = 0.2
## Deprecated: use [constant INITIALIZE_RETRY_DELAY_SEC]
const INITIALIZE_RETRY_DElAY_SEC: float = INITIALIZE_RETRY_DELAY_SEC

## Number of times to retry creating the EOS platform after a failure that may go away. A platform that already exists, an SDK that isn't initialized and missing credentials are not retried
const CREATE_RETRY_COUNT: int = 10
## Delay between retries creating the EOS platform in seconds
const CREATE_RETRY_DELAY_SEC: float = 0.2
## Deprecated: use [constant CREATE_RETRY_DELAY_SEC]
const CREATE_RETRY_DElAY_SEC: float = CREATE_RETRY_DELAY_SEC

const _PERMANENT_INITIALIZE_ERRORS: Array[EOS.Result] = [EOS.Result.InvalidParameters, EOS.Result.IncompatibleVersion]

#endregion


#region Public vars

## Read-only. Result of the last call on HPlatform that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## Absolute path to the folder that is going to be used for caching temporary data
var cache_directory: String = ProjectSettings.globalize_path("user://eosg-cache")
## Platform creation flags. This is a bitwise (union) of [enum EOS.Platform.PlatformFlags]
var flags: int = 0
## Set to true if its a dedicated game server
var is_server: bool
## Override country code for the logged-in user
var override_country_code: String
## Override local code for the logged-in user
var override_locale_code: String
## Budget, measured in milliseconds, for EOS_Platform_Tick to do its work. Set it according to your desired FPS.
var tick_budget_in_milliseconds: int
## Number of seconds for a task to wait for the network to become available before timing out with an EOS_TimedOut error. [code]0[/code] uses the SDK default (30 seconds). Set it before [method setup_eos_async]: it is read when the platform is created, so a later change has no effect
var task_network_timeout_seconds: float = 0.0
## Configures RTC behavior upon entering to any background application statuses. See [enum EOS.Platform.RTCBackgroundMode]
var rtc_options_background_mode: EOS.Platform.RTCBackgroundMode = EOS.Platform.RTCBackgroundMode.LeaveRooms

#endregion


#region Private vars 

var _log := HLog.logger("HPlatform")
var _platform_created := false
var _has_encryption_key := false
var _client_id := ""

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.logging_interface_log_message.connect(_on_logging_callback)

#endregion


#region Public methods


## Easy setup for EOS: initializes the SDK and creates the platform. Returns true if EOS setup is success.[br]
## Without [param p_creds] it reads the credentials from the [code]eosg/credentials/*[/code] Project Settings that the plugin adds (see [method HCredentials.from_project_settings]).[br]
## The platform is created once per run. When it already exists this fails at once with [code]EOS.Result.AlreadyConfigured[/code], even with the same credentials, since it keeps the settings it was created with; check [method is_ready] first when the game may call it twice. Missing credentials fail with [code]EOS.Result.InvalidParameters[/code].
func setup_eos_async(p_creds: HCredentials = null) -> bool:
	return HUtil._report_result(self, "HPlatform.setup_eos_async", await _setup_eos_async(p_creds))


## Initialize the EOS SDK. Returns [code]true[/code] when it worked, also when the SDK was already initialized
func initialize_async(opts: EOS.Platform.InitializeOptions) -> bool:
	var res: EOS.Result = await _initialize_async(opts)
	return HUtil._report_result(self, "HPlatform.initialize_async", EOS.Result.Success if res == EOS.Result.AlreadyConfigured else res)


## Set the logging level for the EOS SDK. Returns [code]true[/code] when it worked. A [param log_category] or [param log_level] that is not a value of its enum fails with [code]EOS.Result.InvalidParameters[/code], which the SDK itself doesn't check
func set_eos_log_level(log_category: EOS.Logging.LogCategory, log_level: EOS.Logging.LogLevel) -> bool:
	if not log_category in EOS.Logging.LogCategory.values():
		return HUtil._report_problem(self, "HPlatform.set_eos_log_level", EOS.Result.InvalidParameters, "log_category must be an EOS.Logging.LogCategory, got %d" % log_category)
	if not log_level in EOS.Logging.LogLevel.values():
		return HUtil._report_problem(self, "HPlatform.set_eos_log_level", EOS.Result.InvalidParameters, "log_level must be an EOS.Logging.LogLevel, got %d" % log_level)
	var log_cat_str: String = str(EOS.Logging.LogCategory.find_key(log_category))
	_log.verbose("Setting log level: log_category=%s, log_level=%s" % [log_cat_str, log_level])
	var res: EOS.Result = EOS.Logging.LoggingInterface.set_log_level(log_category, log_level)
	return HUtil._report_result(self, "HPlatform.set_eos_log_level", res)


## Create the EOS Platform. Returns [code]true[/code] when it worked. On failure [member last_result] is [code]EOS.Result.AlreadyConfigured[/code] when the platform already exists, [code]EOS.Result.NotConfigured[/code] when the SDK isn't initialized (see [method initialize_async]), [code]EOS.Result.InvalidParameters[/code] when [code]product_id[/code], [code]sandbox_id[/code], [code]deployment_id[/code], [code]client_id[/code] or [code]client_secret[/code] is empty, and [code]EOS.Result.UnexpectedError[/code] otherwise, as the SDK gives no reason
func create_platform_async(opts: EOS.Platform.CreateOptions) -> bool:
	return HUtil._report_result(self, "HPlatform.create_platform_async", await _create_platform_async(opts))


## Whether the EOS platform is set up: [method setup_eos_async] or [method create_platform_async] created it, and it wasn't released since with [method EOS.Platform.PlatformInterface.release] or [method EOS.Platform.PlatformInterface.shutdown]. Other HEOS calls need it, and fail with [code]EOS.Result.NotConfigured[/code] without it
func is_ready() -> bool:
	return _platform_created and EOS.Platform.PlatformInterface.is_created()


## Tell EOS whether the game can reach the internet. Backend calls wait for [code]Online[/code] (up to [member task_network_timeout_seconds]) while the status is [code]Offline[/code] or [code]Disabled[/code]. Desktop platforms start [code]Online[/code]; on consoles, and when the game knows the connection dropped, set it yourself. Returns [code]true[/code] when it worked; fails with [code]EOS.Result.NotConfigured[/code] before [method setup_eos_async]
func set_network_status(status: EOS.Platform.NetworkStatus) -> bool:
	if not HUtil._check_ready(self, "HPlatform.set_network_status", HUtil._NEEDS_PLATFORM):
		return false
	return HUtil._report_result(self, "HPlatform.set_network_status", EOS.Platform.PlatformInterface.set_network_status(status))


## The network status EOS last got from [method set_network_status]. Returns [code]Disabled[/code] before [method setup_eos_async]
func get_network_status() -> EOS.Platform.NetworkStatus:
	if not is_ready():
		return EOS.Platform.NetworkStatus.Disabled
	return EOS.Platform.PlatformInterface.get_network_status()


## Whether the platform provides the EOS interface [param interface_name], named as in [code]EOS[/code]: [code]"Mods"[/code], [code]"AntiCheatClient"[/code], [code]"Lobby"[/code], ... Some interfaces exist only on some platforms or setups, for example Mods only on Windows and macOS, and the anti-cheat client only in a game started through the Easy Anti-Cheat bootstrapper. Calling a missing interface prints an engine error, so check first to hide a feature instead.[br]
## An available interface can still fail its calls, for example when the feature isn't set up in the Developer Portal, or the social overlay outside Windows.[br]
## Returns [code]false[/code] for a missing interface. Also fails with [code]EOS.Result.NotConfigured[/code] before [method setup_eos_async], and with [code]EOS.Result.InvalidParameters[/code] for a name that isn't an interface.
func is_interface_available(interface_name: String) -> bool:
	if not HUtil._check_ready(self, "HPlatform.is_interface_available", HUtil._NEEDS_PLATFORM):
		return false
	var availability: Dictionary = EOS.Platform.PlatformInterface.get_interface_availability()
	if not availability.has(interface_name):
		_log.error("HPlatform.is_interface_available failed: %s is not an interface, use one of %s" % [interface_name, ", ".join(PackedStringArray(availability.keys()))])
		HUtil._report_result(self, "HPlatform.is_interface_available", EOS.Result.InvalidParameters, false)
		return false
	HUtil._report_result(self, "HPlatform.is_interface_available", EOS.Result.Success)
	return availability[interface_name]


## Whether the platform has the anti-cheat client interface. The SDK provides it only to a game started through the Easy Anti-Cheat bootstrapper. Unlike calling an [code]EOS.AntiCheatClient[/code] function, this logs no error when the interface is missing. The same as [code]is_interface_available("AntiCheatClient")[/code], but without reporting a failure before [method setup_eos_async]
func is_anticheat_client_available() -> bool:
	return EOS.Platform.PlatformInterface.get_interface_availability().get("AntiCheatClient", false)

#endregion


#region Private methods

func _setup_eos_async(p_creds: HCredentials) -> EOS.Result:
	_log.debug("Setting up EOS")
	if _platform_created or EOS.Platform.PlatformInterface.is_created():
		return _report_platform_exists("HPlatform.setup_eos_async")
	if p_creds == null:
		p_creds = HCredentials.from_project_settings()
		if not (p_creds.product_id and p_creds.sandbox_id and p_creds.deployment_id and p_creds.client_id and p_creds.client_secret):
			_log.error("Missing EOS credentials: set the %s* Project Settings or pass HCredentials to setup_eos_async" % HCredentials.PROJECT_SETTINGS_PREFIX)
			return EOS.Result.InvalidParameters
	
	if not p_creds.product_name:
		_log.error("HCredentials.product_name cannot be empty")
		return EOS.Result.InvalidParameters
	
	var init_opts := EOS.Platform.InitializeOptions.new()
	init_opts.product_name = p_creds.product_name
	init_opts.product_version = p_creds.product_version
	
	var init_ret: EOS.Result = await _initialize_async(init_opts)
	if not (EOS.is_success(init_ret) or init_ret == EOS.Result.AlreadyConfigured):
		return init_ret

	var create_opts := EOS.Platform.CreateOptions.new()
	create_opts.product_id = p_creds.product_id
	create_opts.sandbox_id = p_creds.sandbox_id
	create_opts.deployment_id = p_creds.deployment_id
	create_opts.client_id = p_creds.client_id
	create_opts.client_secret = p_creds.client_secret
	create_opts.encryption_key = p_creds.encryption_key
	
	create_opts.cache_directory = cache_directory
	if not flags:
		_log.debug("Using default flags for creating platform")
		if OS.get_name() == "Windows":
			create_opts.flags = EOS.Platform.PlatformFlags.WindowsEnableOverlayOpengl
	else:
		create_opts.flags = flags
	create_opts.is_server = is_server
	create_opts.override_country_code = override_country_code
	create_opts.override_locale_code = override_locale_code
	if not tick_budget_in_milliseconds:
		var max_fps: float = maxf(Engine.get_max_fps(), 60.0)
		var budget_ms: int = maxi(floori((0.3 * 1000) / max_fps), 2)
		_log.debug("Using default tick_budget_in_milliseconds as %s" % budget_ms)
		create_opts.tick_budget_in_milliseconds = budget_ms
	else:
		create_opts.tick_budget_in_milliseconds = tick_budget_in_milliseconds
	if task_network_timeout_seconds > 0.0:
		create_opts.task_network_timeout_seconds = task_network_timeout_seconds
	create_opts.rtc_options.background_mode = rtc_options_background_mode
	
	return await _create_platform_async(create_opts)


func _initialize_async(opts: EOS.Platform.InitializeOptions) -> EOS.Result:
	_log.debug("Initializing EOS SDK")
	var res: EOS.Result = EOS.Platform.PlatformInterface.initialize(opts)
	if res == EOS.Result.AndroidJavaVMNotStored and OS.has_feature("editor"):
		_log.error("The Godot Android editor lacks the EOS Java plugin. Export the project with Gradle to run EOS on the device.")
		return res
	
	var retry_count: int = INITIALIZE_RETRY_COUNT
	while not (EOS.is_success(res) or res == EOS.Result.AlreadyConfigured or res in _PERMANENT_INITIALIZE_ERRORS) and retry_count > 0:
		_log.debug("Failed to initialize EOS SDK: result_code=%s, retry_count=%s" % [EOS.result_str(res), INITIALIZE_RETRY_COUNT - retry_count + 1])
		await get_tree().create_timer(INITIALIZE_RETRY_DELAY_SEC).timeout
		res = EOS.Platform.PlatformInterface.initialize(opts)
		retry_count -= 1

	if not (EOS.is_success(res) or res == EOS.Result.AlreadyConfigured):
		_log.error("Failed to initialize EOS SDK: %s" % EOS.result_str(res))
		return res

	_log.debug("EOS SDK initialized: result_code=%s" % EOS.result_str(res))
	if EOS.is_success(res):
		platform_initialized.emit()

	return res


func _create_platform_async(opts: EOS.Platform.CreateOptions) -> EOS.Result:
	_log.debug("Creating EOS Platform")
	if _platform_created or EOS.Platform.PlatformInterface.is_created():
		return _report_platform_exists("HPlatform.create_platform_async")
	if not EOS.Platform.PlatformInterface.is_initialized():
		_log.error("Failed to create EOS Platform: initialize the EOS SDK first with HPlatform.initialize_async(), or use HPlatform.setup_eos_async()")
		return EOS.Result.NotConfigured
	var missing: PackedStringArray = []
	for option: String in ["product_id", "sandbox_id", "deployment_id", "client_id", "client_secret"]:
		if str(opts.get(option)).is_empty():
			missing.append(option)
	if not missing.is_empty():
		_log.error("Failed to create EOS Platform: %s cannot be empty" % ", ".join(missing))
		return EOS.Result.InvalidParameters

	var created: bool = EOS.Platform.PlatformInterface.create(opts)
	var retry_count: int = CREATE_RETRY_COUNT
	while not created and retry_count > 0:
		_log.debug("Failed to create EOS Platform: retry_count=%s" % (CREATE_RETRY_COUNT - retry_count + 1))
		await get_tree().create_timer(CREATE_RETRY_DELAY_SEC).timeout
		created = EOS.Platform.PlatformInterface.create(opts)
		retry_count -= 1
	
	if not created:
		_log.error("Failed to create EOS Platform")
		return EOS.Result.UnexpectedError
	
	_platform_created = true
	_has_encryption_key = not opts.encryption_key.is_empty()
	_client_id = opts.client_id
	platform_created.emit()
	
	return EOS.Result.Success


func _report_platform_exists(operation: String) -> EOS.Result:
	if _platform_created and not is_ready():
		_log.error("%s: the EOS platform was released. HEOS creates it once per run" % operation)
	else:
		_log.error("%s: the EOS platform already exists. It is created once per run; check HPlatform.is_ready() first" % operation)
	return EOS.Result.AlreadyConfigured


func _on_logging_callback(p_msg: Dictionary) -> void:
	var msg := HLogMessage.new()
	msg.category = p_msg.category
	msg.level = p_msg.level
	msg.message = p_msg.message
	log_msg.emit(msg)

#endregion
