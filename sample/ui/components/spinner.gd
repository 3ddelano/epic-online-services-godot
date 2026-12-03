@tool
class_name Spinner
extends Control

@export var color := Color(0, 0, 0, 0)
var _angle := 0.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_angle = fmod(_angle + delta * TAU * 1.1, TAU)
	queue_redraw()


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5 - 1.0
	draw_arc(size * 0.5, r, 0, TAU, 32, Palette.LINE, 2.0, true)
	draw_arc(size * 0.5, r, _angle, _angle + PI * 0.6, 16, color if color.a > 0.0 else Palette.INK, 2.0, true)
