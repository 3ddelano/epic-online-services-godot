extends SceneTree

const VERIFY_DIR_ARG := "--eosg-verify-dir="


func _initialize() -> void:
	var dir := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(VERIFY_DIR_ARG):
			dir = arg.substr(VERIFY_DIR_ARG.length())
	if dir.is_empty():
		printerr("[eosg-verify] missing %s<dir> user arg" % VERIFY_DIR_ARG)
		quit(2)
		return

	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	change_scene_to_file(main_scene)

	var driver := Driver.new()
	driver.name = "EOSGVerifyDriver"
	driver.dir = dir
	var script: Script = get_script()
	driver.harness_dir = script.resource_path.get_base_dir()
	root.add_child.call_deferred(driver)


class Driver extends Node:
	var dir: String
	var harness_dir: String
	var _busy := false
	var _ui: Node

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		DirAccess.make_dir_recursive_absolute(dir.path_join("req"))
		DirAccess.make_dir_recursive_absolute(dir.path_join("res"))
		var ui_script: GDScript = load(harness_dir.path_join("ui_driver.gd"))
		_ui = ui_script.new()
		_ui.name = "EOSGUiDriver"
		get_tree().root.add_child.call_deferred(_ui)
		_write_json(dir.path_join("harness.json"), {
			"pid": OS.get_process_id(),
			"godot": Engine.get_version_info().string,
		})
		print("[eosg-verify] harness ready dir=%s" % dir)

	func _process(_delta: float) -> void:
		if _busy or not _ui.is_inside_tree():
			return
		var req_dir := dir.path_join("req")
		var files := Array(DirAccess.get_files_at(req_dir)).filter(func(f): return f.ends_with(".json"))
		if files.is_empty():
			return
		files.sort()
		_busy = true
		_serve(req_dir.path_join(files[0]))

	func _serve(path: String) -> void:
		var id := path.get_file().get_basename()
		var text := FileAccess.get_file_as_string(path)
		DirAccess.remove_absolute(path)
		var req = JSON.parse_string(text)
		var reply: Dictionary
		if typeof(req) != TYPE_DICTIONARY or not req.has("cmd"):
			reply = {"ok": false, "error": {"code": "bad_request", "message": "request is not a JSON object with a cmd field", "fix": ""}}
		else:
			reply = await _ui.run(str(req.cmd), req.get("args", {}))
		_write_json(dir.path_join("res").path_join(id + ".json"), reply)
		_busy = false

	func _write_json(path: String, data: Dictionary) -> void:
		var tmp := path + ".tmp"
		var f := FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			printerr("[eosg-verify] cannot write ", tmp)
			return
		f.store_string(JSON.stringify(data, "", false))
		f.close()
		DirAccess.rename_absolute(tmp, path)
