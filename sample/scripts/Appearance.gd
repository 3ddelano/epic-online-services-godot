extends Node

signal changed

enum Mode { SYSTEM, LIGHT, DARK }

const SETTINGS := "user://playground/settings.cfg"
const THEMES := {false: "res://ui/theme/playground_light.tres", true: "res://ui/theme/playground_dark.tres"}
const MODE_NAMES := ["System", "Light", "Dark"]
const LAYER_GROUP := &"theme_layer"

var mode := Mode.SYSTEM
var dark := false
var _applied := false


func _ready() -> void:
	var forced := PlayerLink.flag_value("--theme")
	if forced == "light":
		mode = Mode.LIGHT
	elif forced == "dark":
		mode = Mode.DARK
	else:
		var cfg := ConfigFile.new()
		if cfg.load(SETTINGS) == OK:
			mode = cfg.get_value("appearance", "mode", Mode.SYSTEM)
	apply()
	DisplayServer.set_system_theme_change_callback(_on_system_theme_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and mode == Mode.SYSTEM and is_node_ready():
		apply()


func cycle() -> void:
	set_mode((mode + 1) % MODE_NAMES.size())


func set_mode(new_mode: Mode) -> void:
	mode = new_mode
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("appearance", "mode", mode)
	cfg.save(SETTINGS)
	apply()


func follow_theme(control: Control) -> void:
	control.add_to_group(LAYER_GROUP)
	control.theme = get_tree().root.theme


func mode_name() -> String:
	return MODE_NAMES[mode]


func apply() -> void:
	var want := mode == Mode.DARK or (mode == Mode.SYSTEM and DisplayServer.is_dark_mode_supported() and DisplayServer.is_dark_mode())
	if _applied and want == dark:
		changed.emit()
		return
	_applied = true
	dark = want
	Palette.use(dark)
	var theme: Theme = load(THEMES[dark])
	get_tree().root.theme = theme
	for control in get_tree().get_nodes_in_group(LAYER_GROUP):
		control.theme = theme
	get_tree().call_group("themed", "apply_palette")
	changed.emit()


func _on_system_theme_changed() -> void:
	if mode == Mode.SYSTEM:
		apply()
