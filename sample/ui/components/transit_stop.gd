@tool
class_name TransitStop
extends Button

enum State { TODO, DONE, CURRENT, OFF }

const LINE_X := 15.0

@export var line_color := Color("#12a37f"):
	set(value):
		line_color = value
		queue_redraw()
@export var state := State.TODO:
	set(value):
		state = value
		button_pressed = state == State.CURRENT
		_refresh_font()
		queue_redraw()
@export var first := false:
	set(value):
		first = value
		queue_redraw()
@export var last := false:
	set(value):
		last = value
		queue_redraw()
@export var note := "":
	set(value):
		note = value
		queue_redraw()

var mission_id := ""


func _ready() -> void:
	add_to_group("themed")
	toggle_mode = true
	button_pressed = state == State.CURRENT
	_refresh_font()


func apply_palette() -> void:
	_refresh_font()
	queue_redraw()


func _toggled(_on: bool) -> void:
	set_pressed_no_signal(state == State.CURRENT)


func _refresh_font() -> void:
	if state == State.CURRENT:
		add_theme_font_override("font", load(Palette.FONT_SEMIBOLD))
		add_theme_color_override("font_color", Palette.INK)
	else:
		remove_theme_font_override("font")
		if state == State.OFF:
			add_theme_color_override("font_color", Palette.INK_3)
		else:
			remove_theme_color_override("font_color")


func _draw() -> void:
	var cy := size.y * 0.5
	var top := cy if first else -1.0
	var bottom := cy if last else size.y + 1.0
	draw_line(Vector2(LINE_X, top), Vector2(LINE_X, bottom), line_color, 3.0)
	match state:
		State.DONE:
			draw_circle(Vector2(LINE_X, cy), 7.5, line_color, true, -1.0, true)
		State.CURRENT:
			draw_circle(Vector2(LINE_X, cy), 9.5, line_color, true, -1.0, true)
			draw_circle(Vector2(LINE_X, cy), 4.5, Palette.PAPER, true, -1.0, true)
		State.OFF:
			draw_circle(Vector2(LINE_X, cy), 7.5, Palette.RAIL, true, -1.0, true)
			var steps := 10
			for i in steps:
				if i % 2 == 0:
					var a := TAU * i / steps
					draw_arc(Vector2(LINE_X, cy), 6.0, a, a + TAU / steps, 4, line_color, 3.0, true)
		_:
			draw_circle(Vector2(LINE_X, cy), 7.5, Palette.RAIL, true, -1.0, true)
			draw_arc(Vector2(LINE_X, cy), 6.0, 0, TAU, 32, line_color, 3.0, true)
	if note != "":
		var font := get_theme_font("font", "Small")
		var font_size := get_theme_font_size("font_size", "Small")
		var w := font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var baseline := cy + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
		draw_string(font, Vector2(size.x - w - 10.0, baseline), note, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Palette.INK_3)
