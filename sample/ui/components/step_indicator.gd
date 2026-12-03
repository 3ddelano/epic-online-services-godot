@tool
class_name StepIndicator
extends Control

enum Look { TODO, ACTIVE, DONE, FAILED, SKIPPED }

@export var look := Look.TODO:
	set(value):
		look = value
		queue_redraw()
@export var number := 1:
	set(value):
		number = value
		queue_redraw()


func _enter_tree() -> void:
	add_to_group("themed")


func apply_palette() -> void:
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	match look:
		Look.DONE:
			draw_circle(c, r, Palette.SUCCESS, true, -1.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-4.5, 0.3), c + Vector2(-1.4, 3.3), c + Vector2(4.6, -3.2)]), Palette.ON_COLOR, 2.0, true)
		Look.FAILED:
			draw_circle(c, r, Palette.ERROR, true, -1.0, true)
			draw_line(c + Vector2(0, -5), c + Vector2(0, 1.5), Palette.ON_COLOR, 2.0, true)
			draw_circle(c + Vector2(0, 4.6), 1.2, Palette.ON_COLOR, true, -1.0, true)
		Look.SKIPPED:
			draw_circle(c, r, Palette.NEUTRAL_BG, true, -1.0, true)
			draw_line(c + Vector2(-4, 0), c + Vector2(4, 0), Palette.INK_3, 2.0, true)
		_:
			var active := look == Look.ACTIVE
			draw_arc(c, r - 0.75, 0, TAU, 48, Palette.INK if active else Palette.LINE_STRONG, 1.5, true)
			var font := get_theme_font("font", "Strong")
			var text := str(number)
			var font_size := 12
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			draw_string(font, Vector2(c.x - w * 0.5, c.y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Palette.INK if active else Palette.INK_3)
