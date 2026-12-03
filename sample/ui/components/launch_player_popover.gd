class_name LaunchPlayerPopover
extends PopupPanel

signal launched

const SETTINGS := "user://playground/settings.cfg"

@onready var _title: Label = %Title
@onready var _credential: LineEdit = %Credential
@onready var _open: Button = %Open
@onready var _cancel: Button = %Cancel
@onready var _error: Label = %Error


func _ready() -> void:
	_open.pressed.connect(_on_open)
	_cancel.pressed.connect(hide)
	_credential.text_submitted.connect(func(_t): _on_open())
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		_credential.text = cfg.get_value("launch", "credential", "")


func open_below(anchor: Control) -> void:
	_title.text = "Open %s" % PlayerLink.player_title(PlayerLink.next_free_slot())
	_error.hide()
	reset_size()
	var rect := anchor.get_global_rect()
	var pos := Vector2i(int(rect.end.x - size.x), int(rect.end.y + 8))
	popup(Rect2i(pos, size))
	_credential.grab_focus()


func _on_open() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("launch", "credential", _credential.text.strip_edges())
	cfg.save(SETTINGS)
	var pid := PlayerLink.launch_player(_credential.text)
	if pid <= 0:
		_error.text = "Godot could not start a second window."
		_error.show()
		return
	launched.emit()
	hide()
