class_name Drawer
extends Control

signal closed

const WIDTH := 316.0

@onready var _scrim: ColorRect = %Scrim
@onready var _panel: PanelContainer = %Panel
@onready var _holder: Control = %Holder

var is_open := false
var _tween: Tween


func _ready() -> void:
	hide()
	_scrim.gui_input.connect(_on_scrim_input)


func holder() -> Control:
	return _holder


func open() -> void:
	if is_open:
		return
	is_open = true
	show()
	_panel.size.x = minf(WIDTH, size.x * 0.86)
	_animate(0.0, 1.0)


func close() -> void:
	if not is_open:
		return
	is_open = false
	_animate(-_panel.size.x, 0.0).tween_callback(hide)
	closed.emit()


func _animate(x: float, alpha: float) -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	_tween.tween_property(_panel, "position:x", x, 0.22)
	_tween.tween_property(_scrim, "modulate:a", alpha, 0.22)
	_tween.set_parallel(false)
	return _tween


func _on_scrim_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		close()


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
