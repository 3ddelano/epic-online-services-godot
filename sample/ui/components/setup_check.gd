class_name SetupCheck
extends PopupPanel

const ROW := preload("res://ui/components/CheckRow.tscn")

@onready var _rows: VBoxContainer = %Rows
@onready var _reset: Button = %Reset
@onready var _footer_text: Label = %FooterText


func _ready() -> void:
	_reset.pressed.connect(_on_reset)


func _on_reset() -> void:
	if _reset.text != "Confirm reset":
		_reset.text = "Confirm reset"
		_footer_text.text = "This clears %d finished missions." % Playground.done_count()
		return
	Playground.reset_progress()
	_reset.text = "Reset progress"
	_footer_text.text = "Progress cleared."


func open_below(anchor: Control) -> void:
	_refresh()
	_reset.text = "Reset progress"
	_footer_text.text = "%d of %d missions done, saved on this device." % [Playground.done_count(), Playground.total_count()]
	PopoverPlacement.place(self, anchor)
	await get_tree().process_frame
	reset_size()


func _refresh() -> void:
	for child in _rows.get_children():
		child.queue_free()
	var env_ok := FileAccess.file_exists("res://.env")
	_add(env_ok, "Credentials file", "sample/.env is loaded." if env_ok else "Copy sample/.env.example to sample/.env and fill in your Developer Portal ids.")
	var platform_ok := Playground.platform_ready
	_add(platform_ok, "EOS platform", "The SDK started and created a platform." if platform_ok else "The platform was not created. Check the Activity panel for the error.")
	var signed_in := HAuth.product_user_id != ""
	_add(signed_in, "Signed in", ("Epic account and game services." if HAuth.epic_account_id != "" else "Game services only (no Epic account).") if signed_in else "Open Get connected › Sign in.")
	var devauth := _devauth_running()
	_add(devauth, "Dev Auth Tool", "Listening on localhost:4545." if devauth else "Not running. Dev Auth sign-in and Add Player 2 with a credential need it.", "warn")
	var partner := PlayerLink.is_partner_online()
	_add(partner, "Second player", "%s is connected." % PlayerLink.player_title(PlayerLink.partner_slot()) if partner else "Use Add Player 2 in the top bar: open another window, or pair another device with a code.", "warn")
	var overlay := OS.get_name() == "Windows"
	_add(overlay, "Epic overlay", "Available on Windows." if overlay else "Not available on %s." % OS.get_name(), "warn")
	_add(false, "Portal features", "Progression snapshots, title storage, KWS and the store need Developer Portal setup. Their missions say so when a call fails.", "info")


func _add(ok: bool, title: String, detail: String, failure := "error") -> void:
	var row: CheckRow = ROW.instantiate()
	_rows.add_child(row)
	row.setup("ok" if ok else failure, title, detail)


func _devauth_running() -> bool:
	var tcp := StreamPeerTCP.new()
	if tcp.connect_to_host("127.0.0.1", 4545) != OK:
		return false
	var deadline := Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < deadline:
		tcp.poll()
		var status := tcp.get_status()
		if status == StreamPeerTCP.STATUS_CONNECTED:
			tcp.disconnect_from_host()
			return true
		if status == StreamPeerTCP.STATUS_ERROR:
			return false
		OS.delay_msec(10)
	return false
