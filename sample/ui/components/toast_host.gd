class_name ToastHost
extends CanvasLayer

const WIDTH := 340.0
const BOTTOM_MARGIN := 24.0
const DOCK_HEIGHT := 76.0

@onready var _anchor: MarginContainer = $Anchor
@onready var _stack: VBoxContainer = %Stack


func _ready() -> void:
	add_to_group("toast_host")
	Appearance.follow_theme(_anchor)
	get_viewport().size_changed.connect(_fit)
	_fit()


func show_toast(text: String, seconds := 4.0) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"Toast"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"ToastLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = minf(WIDTH, _anchor.size.x - 28.0)
	panel.add_child(label)
	panel.modulate.a = 0.0
	_stack.add_child(panel)
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_interval(seconds)
	tween.tween_property(panel, "modulate:a", 0.0, 0.2)
	tween.tween_callback(panel.queue_free)


func _fit() -> void:
	var width := _anchor.get_viewport_rect().size.x
	_anchor.offset_bottom = -BOTTOM_MARGIN - (DOCK_HEIGHT if width < Shell.COMPACT_MAX else 0.0)
