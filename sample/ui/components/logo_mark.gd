@tool
class_name LogoMark
extends Control


func _ready() -> void:
	add_to_group("themed")


func apply_palette() -> void:
	queue_redraw()


func _draw() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Palette.INK
	sb.set_corner_radius_all(7)
	sb.anti_aliasing = true
	draw_style_box(sb, Rect2(Vector2.ZERO, size))
	draw_arc(size * 0.5, minf(size.x, size.y) * 0.18, 0, TAU, 32, Palette.PAPER, 2.0, true)
