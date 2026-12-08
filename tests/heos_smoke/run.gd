extends SceneTree

const DIR_ARG := "--eosg-heos-smoke-dir="
const MARK := "HEOS_SMOKE "
const SENTINEL := -1
const TIMEOUT_MS := 10000
const BUILTINS := {
	"Variant": TYPE_NIL,
	"bool": TYPE_BOOL,
	"int": TYPE_INT,
	"float": TYPE_FLOAT,
	"String": TYPE_STRING,
	"StringName": TYPE_STRING_NAME,
	"Dictionary": TYPE_DICTIONARY,
	"Array": TYPE_ARRAY,
	"PackedByteArray": TYPE_PACKED_BYTE_ARRAY,
	"PackedStringArray": TYPE_PACKED_STRING_ARRAY,
	"PackedInt32Array": TYPE_PACKED_INT32_ARRAY,
	"PackedInt64Array": TYPE_PACKED_INT64_ARRAY,
}

var _eos: GDScript
var _classes := {}
var _failed: Array[Array] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var dir := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(DIR_ARG):
			dir = arg.substr(DIR_ARG.length())
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("cases.json"))).cases
	var manual: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("manual.json")))
	_eos = load("res://addons/epic-online-services-godot/eos.gd")
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		_classes[entry["class"]] = entry.path
	var log_class: GDScript = load(_classes["HLog"])
	log_class.set(&"log_level", 1)
	var platform := root.get_node_or_null(^"/root/HPlatform")
	if platform == null:
		printerr("SCRIPT ERROR: the HPlatform autoload is missing")
		quit(1)
		return
	platform.connect(&"operation_failed", _on_operation_failed)
	await process_frame
	for phase in ["before", "after", "released"]:
		if phase == "after" and not await _setup():
			_emit("setup-failed", phase, "HPlatform.setup_eos_async", str(root.get_node(^"/root/HPlatform").get(&"last_result")))
			break
		if phase == "released":
			_eos_constant("EOS.Platform.PlatformInterface").call(&"release")
		for case: Dictionary in cases:
			await _run_case(phase, case, manual)
	_check_printing(cases)
	_emit("done", "", "", "")
	quit()


func _check_printing(cases: Array) -> void:
	var inits := {}
	for case: Dictionary in cases:
		if case.has("init"):
			inits[case["class"]] = case.init
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if entry.base != &"RefCounted" or not str(entry.path).begins_with("res://addons/epic-online-services-godot/heos/"):
			continue
		var object: Object = _instantiate(load(entry.path), inits.get(entry["class"], []))
		var has_fields := false
		for property: Dictionary in object.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not str(property.name).begins_with("_"):
				has_fields = true
		if has_fields:
			var text := str(object)
			_emit("print", "", entry["class"], "prints as %s, add _to_string() with object_string.gd" % text if text.begins_with("<") else "")


func _setup() -> bool:
	var creds: Object = load(_classes["HCredentials"]).new()
	creds.set(&"product_name", "heos smoke test")
	creds.set(&"product_version", "1.0")
	for key in ["product_id", "sandbox_id", "deployment_id", "client_id"]:
		creds.set(key, "0123456789abcdef0123456789abcdef")
	creds.set(&"client_secret", "heos-smoke-test-client-secret-0123456789")
	var ok: bool = await root.get_node(^"/root/HPlatform").call(&"setup_eos_async", creds)
	_failed.clear()
	return ok


func _run_case(phase: String, case: Dictionary, manual: Dictionary) -> void:
	var name: String = case.case
	var skip: Dictionary = manual.get("skip", {})
	if skip.has(name) or skip.has("%s@%s" % [name, phase]):
		_emit("skip", phase, name, "")
		return
	var target: Object
	if case.get("autoload", false):
		target = root.get_node(NodePath("/root/" + case["class"]))
	elif case.get("static", false):
		target = _script(case)
	else:
		target = _instantiate(_script(case), case.get("init", []))
	var args: Array = manual.get("args", {}).get(name, []).duplicate() if manual.get("args", {}).has(name) else case.args.map(_default)
	var has_result: bool = not case.get("static", false) and &"last_result" in target
	if has_result:
		target.set(&"last_result", SENTINEL)
	_failed.clear()
	_emit("begin", phase, name, "")
	var state := {done = false, value = null}
	_invoke(target, case.method, args, state)
	var deadline := Time.get_ticks_msec() + TIMEOUT_MS
	while not state.done and Time.get_ticks_msec() < deadline:
		await process_frame
	var problem := ""
	if not state.done:
		problem = "did not return within %d ms" % TIMEOUT_MS
	else:
		problem = _type_problem(case.returns, state.value)
		var values: Dictionary = manual.get("values", {})
		if problem.is_empty() and values.has(name) and not _same(values[name], state.value):
			problem = "expected %s, got %s" % [var_to_str(values[name]), var_to_str(state.value)]
		if problem.is_empty():
			var last_result: int = target.get(&"last_result") if has_result else SENTINEL
			if not (last_result == _eos.Result.NotFound and _failed.is_empty() and name in manual.get("not_found", [])):
				problem = _signal_problem(case, last_result, manual.get("aliases", {}).get(name, name))
	if _failed.size() == 1:
		_emit("reported", phase, name, _failed[0][0])
	_emit("end", phase, name, problem)


func _same(expected: Variant, value: Variant) -> bool:
	if typeof(expected) == TYPE_FLOAT and typeof(value) == TYPE_INT:
		return int(expected) == value
	return typeof(expected) == typeof(value) and expected == value


func _invoke(target: Object, method: String, args: Array, state: Dictionary) -> void:
	state.value = await target.callv(method, args)
	state.done = true


func _on_operation_failed(operation: String, result_code: int) -> void:
	_failed.append([operation, result_code])


func _signal_problem(case: Dictionary, last_result: int, expected_operation: String) -> String:
	var failed := _failed.map(func(f: Array) -> String: return "%s=%s" % [f[0], _result_name(f[1])])
	if last_result == SENTINEL or last_result == _eos.Result.Success:
		if not _failed.is_empty():
			return "last_result is %s but operation_failed fired: %s" % ["unset" if last_result == SENTINEL else "Success", ", ".join(failed)]
		return ""
	if _failed.size() != 1:
		return "last_result is %s, expected one operation_failed, got %d: %s" % [_result_name(last_result), _failed.size(), ", ".join(failed)]
	var operation: String = _failed[0][0]
	if operation != expected_operation and not (case.get("deprecated", false) and operation.begins_with(case["class"] + ".")):
		return "operation_failed named %s, expected %s" % [operation, expected_operation]
	if _failed[0][1] != last_result:
		return "operation_failed sent %s but last_result is %s" % [_result_name(_failed[0][1]), _result_name(last_result)]
	return ""


func _result_name(code: int) -> String:
	var name: Variant = _eos.Result.find_key(code)
	return str(name) if name != null else str(code)


func _default(type: String) -> Variant:
	if type.begins_with("Array["):
		return _typed_array(type.trim_prefix("Array[").trim_suffix("]"))
	if BUILTINS.has(type):
		return type_convert(null, BUILTINS[type]) if type != "Variant" else null
	if type.begins_with("EOS."):
		var value: Variant = _eos_constant(type)
		if value is Dictionary:
			return value.values()[0]
		return value.new()
	if ClassDB.class_exists(type):
		return ClassDB.instantiate(type)
	return null


func _script(case: Dictionary) -> Script:
	var script: Script = load(case.script)
	return script.get_script_constant_map()[case.inner] if case.has("inner") else script


func _instantiate(script: Script, init: Array) -> Object:
	var args: Array = init.map(func(type: String) -> Variant: return _instantiate(load(_classes[type]), []) if _classes.has(type) else _default(type))
	return script.callv(&"new", args)


func _typed_array(element: String) -> Array:
	if BUILTINS.has(element):
		return Array([], BUILTINS[element], &"", null)
	if _classes.has(element):
		var script: Script = load(_classes[element])
		return Array([], TYPE_OBJECT, script.get_instance_base_type(), script)
	return Array([], TYPE_OBJECT, StringName(element), null)


func _eos_constant(type: String) -> Variant:
	var value: Variant = _eos
	for part in type.split(".").slice(1):
		value = value.get_script_constant_map()[part] if value is Script else value[part]
	return value


func _type_problem(type: String, value: Variant) -> String:
	if type == "Variant":
		return ""
	if type == "void":
		return "" if value == null else "returned %s from a void method" % _describe(value)
	if type.begins_with("Array["):
		var element := type.trim_prefix("Array[").trim_suffix("]")
		if not value is Array:
			return "expected %s, got %s" % [type, _describe(value)]
		var expected := _typed_array(element)
		if not value.is_same_typed(expected):
			return "expected %s, got an Array typed %s" % [type, _array_type(value)]
		return ""
	if BUILTINS.has(type):
		return "" if typeof(value) == BUILTINS[type] else "expected %s, got %s" % [type, _describe(value)]
	if type.begins_with("EOS."):
		var constant: Variant = _eos_constant(type)
		if constant is Dictionary:
			return "" if typeof(value) == TYPE_INT else "expected an %s value, got %s" % [type, _describe(value)]
		return "" if value == null or is_instance_of(value, constant) else "expected %s, got %s" % [type, _describe(value)]
	if value == null:
		return ""
	if _classes.has(type):
		return "" if value is Object and is_instance_of(value, load(_classes[type])) else "expected %s, got %s" % [type, _describe(value)]
	if ClassDB.class_exists(type):
		return "" if value is Object and value.is_class(type) else "expected %s, got %s" % [type, _describe(value)]
	if value is Object and value.get_script() and _inner_class_name(value.get_script()) == type:
		return ""
	return "expected %s, got %s" % [type, _describe(value)]


func _inner_class_name(script: Script) -> String:
	for owner_path: String in _classes.values():
		var constants: Dictionary = load(owner_path).get_script_constant_map()
		for key: String in constants:
			if constants[key] is Script and constants[key] == script:
				return key
	return ""


func _array_type(value: Array) -> String:
	if not value.is_typed():
		return "Variant"
	if value.get_typed_script():
		return str(value.get_typed_script().resource_path)
	if value.get_typed_builtin() == TYPE_OBJECT:
		return str(value.get_typed_class_name())
	return type_string(value.get_typed_builtin())


func _describe(value: Variant) -> String:
	if value is Object and value.get_script():
		return "a %s (%s)" % [value.get_class(), value.get_script().resource_path.get_file()]
	return "%s %s" % [type_string(typeof(value)), var_to_str(value).left(60)]


func _emit(kind: String, phase: String, name: String, detail: String) -> void:
	printerr(MARK + " ".join([kind, phase, name, detail]).strip_edges())
