class_name AddPlayerPopover
extends PopupPanel

signal launched

const SETTINGS := "user://playground/settings.cfg"

@onready var _title: Label = %Title
@onready var _local: VBoxContainer = %Local
@onready var _credential: LineEdit = %Credential
@onready var _open: Button = %Open
@onready var _pair_body: Label = %PairBody
@onready var _show_code: Button = %ShowCode
@onready var _code_label: Label = %Code
@onready var _code_input: LineEdit = %CodeInput
@onready var _join: Button = %Join
@onready var _status: Label = %Status
@onready var _unpair: Button = %Unpair
@onready var _entry: HBoxContainer = %Entry


func _ready() -> void:
	_open.pressed.connect(_on_open)
	_credential.text_submitted.connect(func(_t): _on_open())
	_show_code.pressed.connect(Pairing.host)
	_join.pressed.connect(func(): Pairing.join(_code_input.text))
	_code_input.text_submitted.connect(func(t): Pairing.join(t))
	_unpair.pressed.connect(Pairing.leave)
	Pairing.state_changed.connect(_refresh)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		_credential.text = cfg.get_value("launch", "credential", "")


func open_below(anchor: Control) -> void:
	_refresh()
	PopoverPlacement.place(self, anchor)


func _refresh() -> void:
	if not is_node_ready():
		return
	var next := PlayerLink.next_free_slot()
	_title.text = "Add %s" % PlayerLink.player_title(next if next != 0 else 2)
	_local.visible = PlayerLink.can_launch_windows() and not Pairing.is_paired()
	_status.visible = true
	_code_label.visible = false
	_unpair.visible = false
	_entry.visible = true
	_show_code.visible = true
	_show_code.disabled = HAuth.product_user_id == ""
	_join.disabled = HAuth.product_user_id == ""
	match Pairing.state:
		Pairing.State.HOSTING:
			_code_label.text = "%s %s" % [Pairing.code.substr(0, 3), Pairing.code.substr(3)]
			_code_label.visible = true
			_show_code.visible = false
			_entry.visible = false
			_status.text = "Enter this code on the other device. It stays valid while this window is open."
			_unpair.text = "Cancel"
			_unpair.visible = true
		Pairing.State.JOINING:
			_status.text = "Working…"
			_show_code.disabled = true
			_join.disabled = true
		Pairing.State.PAIRED:
			_entry.visible = false
			_show_code.visible = false
			_status.text = "Paired with %s through an EOS lobby." % PlayerLink.display_name(PlayerLink.partner_slot())
			_unpair.text = "Unpair"
			_unpair.visible = true
		Pairing.State.FAILED:
			_status.text = Pairing.error
		_:
			_status.text = "Sign in first." if HAuth.product_user_id == "" else "One device shows a code, the other enters it."
	reset_size()


func _on_open() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("launch", "credential", _credential.text.strip_edges())
	cfg.save(SETTINGS)
	var pid := PlayerLink.launch_player(_credential.text)
	if pid <= 0:
		_status.text = "Godot could not start a second window."
		return
	launched.emit()
	hide()
