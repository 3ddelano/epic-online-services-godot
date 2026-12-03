@tool
class_name Avatar
extends Control

@export var fill := Color("#2f6fdf"):
	set(value):
		fill = value
		queue_redraw()
@export var letter := "1":
	set(value):
		letter = value
		queue_redraw()
@export var outlined := false:
	set(value):
		outlined = value
		queue_redraw()


func _ready() -> void:
	add_to_group("themed")


func apply_palette() -> void:
	queue_redraw()


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5
	var c := size * 0.5
	if outlined:
		draw_arc(c, r - 0.75, 0, TAU, 48, Palette.LINE_STRONG, 1.5, true)
	else:
		draw_circle(c, r, fill, true, -1.0, true)
	var font := get_theme_font("font", "Avatar")
	var font_size := get_theme_font_size("font_size", "Avatar")
	if font_size <= 0:
		font_size = int(r)
	var text_size := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var color := Palette.INK_3 if outlined else Palette.ON_COLOR
	draw_string(font, Vector2(c.x - text_size.x * 0.5, c.y + font.get_ascent(font_size) * 0.5 - font.get_descent(font_size) * 0.35), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
