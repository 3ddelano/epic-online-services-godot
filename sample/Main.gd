extends Control

@onready var PRODUCT_NAME: String = Env.get_var("PRODUCT_NAME")
@onready var PRODUCT_VERSION: String = Env.get_var("PRODUCT_VERSION")
@onready var PRODUCT_ID: String = Env.get_var("PRODUCT_ID")
@onready var SANDBOX_ID: String = Env.get_var("SANDBOX_ID")
@onready var DEPLOYMENT_ID: String = Env.get_var("DEPLOYMENT_ID")
@onready var CLIENT_ID: String = Env.get_var("CLIENT_ID")
@onready var CLIENT_SECRET: String = Env.get_var("CLIENT_SECRET")
@onready var ENCRYPTION_KEY: String = Env.get_var("ENCRYPTION_KEY")

@onready var shell: Shell = $Shell

const QUIT_TIMEOUT := 3.0

var _in_game := false
var _shut_down := false


func _ready() -> void:
	if _check_for_dedicated_server_sample():
		return
	print("Ready!")
	get_tree().auto_accept_quit = false
	Store._main_node = self
	_size_window_for_screen()
	get_window().size_changed.connect(_fit_window)
	Appearance.changed.connect(_on_appearance_changed)
	$Network.game_shown.connect(func(): _in_game = true; _fit_window())
	$Network.game_hidden.connect(func(): _in_game = false; _fit_window(); _on_appearance_changed())
	_fit_window()
	_on_appearance_changed()
	get_window().title = "EOS Playground · %s" % PlayerLink.player_title()
	
	HLog.log_level = HLog.LogLevel.INFO
	HPlatform.platform_initialized.connect(_on_platform_initialized)
	HPlatform.log_msg.connect(_on_sdk_log)

	#region Create the platform
	var credentials = HCredentials.new()
	credentials.product_name = PRODUCT_NAME
	credentials.product_version = PRODUCT_VERSION
	credentials.product_id = PRODUCT_ID
	credentials.sandbox_id = SANDBOX_ID
	credentials.deployment_id = DEPLOYMENT_ID
	credentials.client_id = CLIENT_ID
	credentials.client_secret = CLIENT_SECRET
	credentials.encryption_key = ENCRYPTION_KEY
	
	print("Setting up EOS...")
	var setup_success := await HPlatform.setup_eos_async(credentials)
	#endregion
	if not setup_success:
		printerr("Failed to setup EOS. See logs for error details")
		Activity.note("Platform not created", "See the Boot the SDK mission", "error")
		shell.start()
		return
	
	Playground.sdk_version = EOS.Version.VersionInterface.get_version()
	Playground.platform_ready = true
	print("EOS SDK Version: %s (%s)" % [Playground.sdk_version, EOS.Version.COPYRIGHT_STRING])

	shell.start()
	_parse_cmdline_user_args()


func _auto_sign_in() -> void:
	var method: String = Playground.setting("sign_in", "method", "")
	Activity.note("Signing in", "Automatically, with %s" % method)
	Playground.begin_sign_in(method)
	match method:
		"Dev Auth Tool":
			HAuth.login_devtool_async(Playground.setting("sign_in", "server", "localhost:4545"), Playground.setting("sign_in", "credential", ""))
		"Persistent Auth":
			HAuth.login_persistent_auth_async()
		"Device ID":
			HAuth.login_anonymous_async(Playground.setting("sign_in", "display_name", "Player 1"))


func _fit_window() -> void:
	var win := get_window()
	if _in_game:
		win.content_scale_size = Vector2i(1152, 648)
		_set_insets(Vector4.ZERO)
		return
	var scale := _ui_scale()
	win.content_scale_size = Vector2i(maxi(320, roundi(win.size.x / scale)), maxi(320, roundi(win.size.y / scale)))
	var insets := Vector4.ZERO
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		insets = Vector4(safe.position.x, safe.position.y, screen.x - safe.end.x, screen.y - safe.end.y) / scale
	_set_insets(insets)


func _ui_scale() -> float:
	var forced := PlayerLink.flag_value("--ui-scale")
	if forced != "":
		return maxf(0.5, forced.to_float())
	var screen := get_window().current_screen
	match OS.get_name():
		"macOS", "iOS":
			return maxf(1.0, DisplayServer.screen_get_scale(screen))
		"Android":
			return clampf(DisplayServer.screen_get_dpi(screen) / 160.0, 1.0, 4.0)
		"Windows":
			return clampf(DisplayServer.screen_get_dpi(screen) / 96.0, 1.0, 4.0)
	return maxf(1.0, DisplayServer.screen_get_scale(screen))


func _size_window_for_screen() -> void:
	var win := get_window()
	if OS.has_feature("mobile") or PlayerLink.flag_value("--screenpos") != "" or "--resolution" in OS.get_cmdline_args() or win.mode != Window.MODE_WINDOWED:
		return
	var scale := _ui_scale()
	var base := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
	if scale <= 1.0 or win.size.x >= base.x * scale * 0.75:
		return
	var usable := DisplayServer.screen_get_usable_rect(win.current_screen)
	var size := Vector2i(mini(int(base.x * scale), usable.size.x - 40), mini(int(base.y * scale), usable.size.y - 40))
	win.size = size
	win.position = usable.position + (usable.size - size) / 2


func _set_insets(insets: Vector4) -> void:
	for node: Control in [$Shell, $Overlays]:
		node.offset_left = insets.x
		node.offset_top = insets.y
		node.offset_right = -insets.z
		node.offset_bottom = -insets.w


func _on_appearance_changed() -> void:
	if not _in_game:
		$Background.color = Palette.PAPER


func _on_platform_initialized() -> void:
	HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Info)


func _on_sdk_log(msg: HLogMessage) -> void:
	if PlayerLink.has_flag("--eos-logs-stdout"):
		print("[%s] %s" % [msg.category, msg.message])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_DPI_CHANGE and is_node_ready():
		_fit_window()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if get_tree().auto_accept_quit:
			_shutdown_eos()
		else:
			_quit_async()


func _quit_async() -> void:
	if Playground.shutting_down:
		return
	Playground.shutting_down = true
	get_tree().create_timer(QUIT_TIMEOUT).timeout.connect(_shutdown_and_quit)
	if HMultiplayer.is_active():
		await HMultiplayer.leave_async()
	await Pairing.leave()
	_shutdown_and_quit()


func _shutdown_and_quit() -> void:
	_shutdown_eos()
	get_tree().quit()


func _shutdown_eos() -> void:
	if _shut_down:
		return
	_shut_down = true
	print("Shutting down EOS...")
	EOS.Platform.PlatformInterface.release()
	var res := EOS.Platform.PlatformInterface.shutdown()
	if not EOS.is_success(res):
		printerr("Failed to shutdown EOS: ", EOS.result_str(res))


func _check_for_dedicated_server_sample() -> bool:
	
	var args = OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--screenpos="):
			var rows = 2
			var cols = 2

			var pos := int(arg.replace("--screenpos=", ""))
			var screen_size = DisplayServer.screen_get_size()

			var scale_x = screen_size.x / cols
			var scale_y = screen_size.y / rows

			var x = (pos - 1) % cols
			@warning_ignore("integer_division")
			var y = (pos - 1) / rows

			get_window().position = Vector2(x * scale_x, y * scale_y)
			get_window().size = Vector2(screen_size.x / cols, screen_size.y / rows)
	
	if Env.get_var("IS_ANTICHEAT_SERVER", "false") != "false":
		add_child(AntiCheatServerMain.new())
		return true

	if "--eosg-dedicated-server-example" in args:
		if "--eosg-server" in args:
			_load_dedicated_server_script()
			return true
		if "--eosg-client" in args:
			_load_dedicated_client_script()
			return true
	return false


func _load_dedicated_server_script():
	var SCENE := load("res://dedicated_server_example/server_main.tscn") as PackedScene
	var server = SCENE.instantiate()
	add_child(server)


func _load_dedicated_client_script():
	var SCENE := load("res://dedicated_server_example/client_main.tscn") as PackedScene
	var client = SCENE.instantiate()
	add_child(client)


func _parse_cmdline_user_args():
	var args = OS.get_cmdline_user_args()
	var from_cli := false
	for arg in args:
		from_cli = from_cli or arg.begins_with("--devuser=") or arg.begins_with("--deviceid=")
	if not from_cli and PlayerLink.is_host() and Playground.setting("sign_in", "auto", false):
		_auto_sign_in()


	for arg in args:
		if arg.begins_with("--devuser="):
			var username = arg.replace("--devuser=", "")
			Activity.note("Signing in", "Dev Auth credential from the command line")
			Playground.begin_sign_in("Dev Auth Tool")
			HAuth.login_devtool_async(PlayerLink.flag_value("--devauth-host") if PlayerLink.flag_value("--devauth-host") != "" else "localhost:4545", username)

		if arg.begins_with("--deviceid="):
			Activity.note("Signing in", "Device ID from the command line")
			Playground.begin_sign_in("Device ID")
			HAuth.login_anonymous_async(arg.replace("--deviceid=", ""))

