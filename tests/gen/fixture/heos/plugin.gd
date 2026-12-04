@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_autoload_singleton("EOSGRuntime", "res://addons/epic-online-services-godot/runtime.gd")
	add_autoload_singleton("HWidgets", "res://addons/epic-online-services-godot/heos/hwidgets.gd")
