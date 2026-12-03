@tool
class_name Dot
extends Control

@export var fill := Color("#12a37f"):
	set(value):
		fill = value
		queue_redraw()


func _draw() -> void:
	draw_circle(size * 0.5, minf(size.x, size.y) * 0.5, fill, true, -1.0, true)
