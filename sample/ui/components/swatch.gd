@tool
class_name Swatch
extends Control

@export var fill := Color("#12a37f"):
	set(value):
		fill = value
		queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2(0, (size.y - 5.0) * 0.5), Vector2(size.x, 5.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(3)
	sb.anti_aliasing = true
	draw_style_box(sb, r)
