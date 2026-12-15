class_name StepRow
extends PanelContainer

signal code_requested(step: StepRow)

enum State { TODO, ACTIVE, WAITING, DONE, FAILED, SKIPPED }

var id := ""
var region := ""
var index := 0
var repeatable := false
var actions_while_waiting := false
var continue_on_failure := false
var state := State.TODO
var _interactive := false
var _compact := false
var _mirrored := false
var _primary: BaseButton = null
var _reason := ""
var _description := ""

@onready var _indicator: StepIndicator = %Indicator
@onready var _title: Label = %Title
@onready var _desc: Label = %Description
@onready var _wait: HBoxContainer = %Wait
@onready var _wait_label: Label = %WaitLabel
@onready var _detail: Label = %Detail
@onready var _body: VBoxContainer = %Body
@onready var _actions: HBoxContainer = %Actions
@onready var _code_btn: Button = %CodeBtn


func _ready() -> void:
	add_to_group("themed")
	_code_btn.pressed.connect(func(): code_requested.emit(self))
	_apply()


func setup(p_index: int, p_id: String, title: String, description: String) -> void:
	index = p_index
	id = p_id
	_title.text = title
	_description = description
	_desc.text = description
	_desc.visible = description != ""
	_indicator.number = index + 1
	name = p_id


func title() -> String:
	return _title.text


func apply_palette() -> void:
	_apply()


func set_compact(on: bool) -> void:
	_compact = on
	var target: Node = $Margin/HB/Main if on else $Margin/HB
	if _actions.get_parent() != target:
		_actions.reparent(target, false)
	var margin: MarginContainer = $Margin
	margin.add_theme_constant_override("margin_left", 14 if on else 18)
	margin.add_theme_constant_override("margin_right", 14 if on else 18)
	_actions.add_theme_constant_override("separation", 8)
	for b in _actions.get_children():
		if b is Control:
			b.custom_minimum_size.y = 40 if on else 0
	_apply()


func set_mirrored(on: bool) -> void:
	if on == _mirrored:
		return
	_mirrored = on
	_apply()


func primary_action() -> BaseButton:
	if is_finished() and not repeatable:
		return null
	if _primary != null:
		return _primary
	for b in _actions.get_children():
		if b != _code_btn and b is BaseButton:
			return b
	return null


func wait_text() -> String:
	return _wait_label.text


func set_has_code(on: bool) -> void:
	_code_btn.visible = on


func add_action(text: String, callback: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = text.validate_node_name()
	b.text = text
	b.theme_type_variation = &"SmallPrimaryButton" if primary else &"SmallButton"
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(callback)
	b.custom_minimum_size.y = 40 if _compact else 0
	if primary and _primary == null:
		_primary = b
	_actions.add_child(b)
	_actions.move_child(_code_btn, -1)
	_apply()
	return b


func add_body(control: Control) -> Control:
	_body.add_child(control)
	_body.visible = true
	return control


func clear_body() -> void:
	for child in _body.get_children():
		child.queue_free()
	_body.visible = false


func body() -> VBoxContainer:
	return _body


func set_state(new_state: State, text := "") -> void:
	state = new_state
	match state:
		State.WAITING:
			_wait_label.text = text
			_detail.text = ""
		State.DONE, State.FAILED, State.SKIPPED:
			_detail.text = text
		_:
			_detail.text = ""
	_apply()


func set_interactive(on: bool, reason := "") -> void:
	_interactive = on
	_reason = reason
	_apply()


func is_finished() -> bool:
	return state == State.DONE or state == State.SKIPPED


func _apply() -> void:
	if not is_node_ready():
		return
	var looks := {
		State.TODO: StepIndicator.Look.TODO,
		State.ACTIVE: StepIndicator.Look.ACTIVE,
		State.WAITING: StepIndicator.Look.ACTIVE,
		State.DONE: StepIndicator.Look.DONE,
		State.FAILED: StepIndicator.Look.FAILED,
		State.SKIPPED: StepIndicator.Look.SKIPPED,
	}
	_indicator.look = looks[state]
	theme_type_variation = &"StepActive" if state in [State.ACTIVE, State.WAITING, State.FAILED] else &""
	_wait.visible = state == State.WAITING
	_detail.visible = _detail.text != ""
	match state:
		State.DONE:
			_detail.add_theme_color_override("font_color", Palette.SUCCESS_TEXT)
		State.FAILED:
			_detail.add_theme_color_override("font_color", Palette.ERROR_TEXT)
		_:
			_detail.add_theme_color_override("font_color", Palette.INK_3)
	var enabled := _interactive and (not is_finished() or repeatable) and (state != State.WAITING or actions_while_waiting)
	var mirrored_action: BaseButton = primary_action() if _mirrored else null
	for b in _actions.get_children():
		if b != _code_btn and b is BaseButton:
			b.disabled = not enabled
			b.tooltip_text = _reason if b.disabled else ""
			b.visible = (not is_finished() or repeatable) and b != mirrored_action
	for c in _body.find_children("*", "BaseButton", true, false):
		if not c.has_meta("always_enabled"):
			c.disabled = not enabled
	for c in _body.find_children("*", "Control", true, false):
		if c.has_meta("always_enabled") or c.get_parent() is SpinBox:
			continue
		if c is LineEdit or c is TextEdit or c is SpinBox:
			c.editable = enabled
