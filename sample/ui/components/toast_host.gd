class_name ToastHost
extends CanvasLayer

@onready var _stack: VBoxContainer = %Stack


func _ready() -> void:
	add_to_group("toast_host")
	Appearance.follow_theme($Anchor)


func show_toast(text: String, seconds := 4.0) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"Toast"
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"ToastLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 260
	panel.add_child(label)
	panel.modulate.a = 0.0
	_stack.add_child(panel)
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_interval(seconds)
	tween.tween_property(panel, "modulate:a", 0.0, 0.2)
	tween.tween_callback(panel.queue_free)
