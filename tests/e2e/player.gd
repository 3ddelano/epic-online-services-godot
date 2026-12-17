extends SceneTree


func _initialize() -> void:
	var spec_path := OS.get_environment("EOSG_E2E_SPEC")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(spec_path))
	if not parsed is Dictionary:
		printerr("E2E: no player spec at EOSG_E2E_SPEC")
		quit(2)
		return
	var spec: Dictionary = parsed
	var script: GDScript = load(spec.script)
	if script == null or not script.can_instantiate():
		printerr("E2E: the scenario script did not load")
		quit(2)
		return
	var scenario: Node = script.new()
	scenario.name = "E2E"
	scenario.call(&"configure", spec)
	root.add_child.call_deferred(scenario)
