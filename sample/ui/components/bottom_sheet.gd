class_name BottomSheet
extends Control

signal opened
signal closed

const HEIGHT_RATIO := 0.74

@onready var _scrim: ColorRect = %Scrim
@onready var _panel: PanelContainer = %Panel
@onready var _holder: Control = %Holder
@onready var _grab: Control = %Grab

var is_open := false
var _tween: Tween
var _drag_from := -1.0


func _ready() -> void:
	hide()
	_scrim.gui_input.connect(_on_scrim_input)
	_grab.gui_input.connect(_on_grab_input)
	resized.connect(_fit)


func holder() -> Control:
	return _holder


func open() -> void:
	if is_open:
		return
	is_open = true
	show()
	_fit()
	_panel.position.y = size.y
	_animate(size.y - _panel.size.y, 1.0)
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_animate(size.y, 0.0).tween_callback(hide)
	closed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func _fit() -> void:
	var width := minf(size.x, 720.0)
	_panel.size = Vector2(width, roundf(size.y * HEIGHT_RATIO))
	_panel.position.x = roundf((size.x - width) * 0.5)
	if is_open and (_tween == null or not _tween.is_running()):
		_panel.position.y = size.y - _panel.size.y


func _animate(y: float, alpha: float) -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	_tween.tween_property(_panel, "position:y", y, 0.24)
	_tween.tween_property(_scrim, "modulate:a", alpha, 0.24)
	_tween.set_parallel(false)
	return _tween


func _on_scrim_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		close()


func _on_grab_input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		_drag_from = event.position.y if event.pressed else -1.0
		if not event.pressed and _panel.position.y > size.y - _panel.size.y * 0.75:
			close()
		elif not event.pressed and is_open:
			_animate(size.y - _panel.size.y, 1.0)
	elif (event is InputEventMouseMotion or event is InputEventScreenDrag) and _drag_from >= 0.0:
		_panel.position.y = clampf(_panel.position.y + event.relative.y, size.y - _panel.size.y, size.y)


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
