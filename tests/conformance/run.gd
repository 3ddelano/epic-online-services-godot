extends SceneTree

const DIR_ARG := "--eosg-conformance-dir="
const DUMMY_ID := "0123456789abcdef0123456789abcdef"
const DUMMY_SECRET := "conformance-test-client-secret-0123456789"
const PAYLOAD_TYPES := ["bool", "int", "float", "String", "Dictionary", "Array", "PackedByteArray", "PackedInt32Array", "Vector3", "Quaternion"]
const RELEASED_HANDLES := {
	"EOSGLobbySearch": [["Lobby", "LobbyInterface", "create_lobby_search"], ["Lobby", "CreateLobbySearchOptions"], "lobby_search"],
	"EOSGSessionSearch": [["Sessions", "SessionsInterface", "create_session_search"], ["Sessions", "CreateSessionSearchOptions"], "session_search"],
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var eos: GDScript = load("res://addons/epic-online-services-godot/eos.gd")
	var dir := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(DIR_ARG):
			dir = arg.substr(DIR_ARG.length())
	var cases: Array = []
	for file in ["cases.json", "manual_cases.json"]:
		cases.append_array(JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(file))).cases)
	var covered := {}
	for case in cases:
		covered[case.binding] = true
		_run_case(eos, case, "")
		if case.has("payload") and not case.get("null_options", false):
			_run_payload(case)
	if await _setup():
		for case in cases:
			if case.get("platform", false):
				_run_case(eos, case, "after setup ")
		for case in cases:
			if case.has("remove") and not case.get("null_options", false):
				_run_double_subscription(eos, case)
		await _run_after_release(eos, cases)
	else:
		printerr("CASE fail setup: HPlatform.setup_eos_async with dummy credentials failed")
	for method in ClassDB.class_get_method_list("IEOS", true):
		if not method.name.begins_with("_") and not covered.has(method.name):
			printerr("CASE fail %s: no conformance case" % method.name)
	for name in ClassDB.get_class_list():
		if name.begins_with("EOSG") and ClassDB.can_instantiate(name):
			for method in ClassDB.class_get_method_list(name, true):
				var binding: String = "%s.%s" % [name, method.name]
				if not method.name.begins_with("_") and not covered.has(binding) and not _hand_written_class(name):
					printerr("CASE fail %s: no conformance case" % binding)
	print("CONFORMANCE DONE")
	quit()


func _run_case(eos: GDScript, case: Dictionary, prefix: String, target: Object = null) -> void:
	if case.has("skip"):
		printerr("CASE skip %s%s: %s" % [prefix, case.binding, case.skip])
		return
	var args: Array = case.args.map(_default)
	if case.get("null_options", false):
		args.push_front(null)
	elif case.has("options"):
		args.push_front(_constant(eos, case.options).new())
	var result
	if target != null:
		result = target.callv(case.method, args)
	elif case.has("handle"):
		result = ClassDB.instantiate(case.handle).callv(case.method, args)
	else:
		result = _constant(eos, case.path.slice(0, -1)).callv(case.path[-1], args)
	var problem := _problem(case.expected, result, eos)
	printerr("CASE %s %s%s%s" % ["ok" if problem.is_empty() else "fail", prefix, case.binding, "" if problem.is_empty() else ": " + problem])


func _run_payload(case: Dictionary) -> void:
	var payload = IEOS.call(&"_notification_payload", case.signal)
	var problem := ""
	if typeof(payload) != TYPE_DICTIONARY:
		problem = "no payload for %s" % case.signal
	else:
		var want: Array = case.payload.keys()
		var got: Array = payload.keys()
		want.sort()
		got.sort()
		if got != want:
			problem = "keys %s, documented %s" % [got, want]
		for key in payload:
			var documented: String = case.payload.get(key, "")
			var type_name: String = "int" if documented == "Result" else documented
			if payload[key] != null and type_name in PAYLOAD_TYPES and type_string(typeof(payload[key])) != type_name:
				problem = "%s is a %s, documented %s" % [key, type_string(typeof(payload[key])), documented]
	printerr("CASE %s payload %s%s" % ["ok" if problem.is_empty() else "fail", case.signal, "" if problem.is_empty() else ": " + problem])


func _run_double_subscription(eos: GDScript, case: Dictionary) -> void:
	var interface: Object = _constant(eos, case.path.slice(0, -1))
	var first: int = interface.call(case.path[-1], _constant(eos, case.options).new())
	if first == 0:
		printerr("CASE skip double %s: the dummy platform has no subscription for it" % case.binding)
		return
	var second: int = interface.call(case.path[-1], _constant(eos, case.options).new())
	interface.call(case.remove, first)
	interface.call(case.remove, second)
	var problem := "" if second != 0 and second != first else "a second subscription returned %d after %d" % [second, first]
	printerr("CASE %s double %s%s" % ["ok" if problem.is_empty() else "fail", case.binding, "" if problem.is_empty() else ": " + problem])


func _run_after_release(eos: GDScript, cases: Array) -> void:
	var handles := {}
	for name in RELEASED_HANDLES:
		var creator: Array = RELEASED_HANDLES[name]
		var ret: Dictionary = _constant(eos, creator[0].slice(0, -1)).callv(creator[0][-1], [_constant(eos, creator[1]).new()])
		if ret.get(creator[2]) == null:
			printerr("CASE fail release: %s did not return a %s" % [creator[0][-1], name])
			return
		handles[name] = ret[creator[2]]
	IEOS.platform_interface_release()
	for case in cases:
		if handles.has(case.get("handle", "")) and not case.has("skip"):
			_run_case(eos, case, "after release ", handles[case.handle])
	var opts: RefCounted = eos.Platform.CreateOptions.new()
	for key in ["product_id", "sandbox_id", "deployment_id", "client_id"]:
		opts.set(key, DUMMY_ID)
	opts.client_secret = DUMMY_SECRET
	if not IEOS.platform_interface_create(opts):
		printerr("CASE fail release: the platform could not be created again")
		return
	for case in cases:
		if handles.has(case.get("handle", "")) and not case.has("skip"):
			_run_case(eos, case, "after a new platform ", handles[case.handle])


func _setup() -> bool:
	var classes := {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		classes[entry["class"]] = entry.path
	var creds: Object = load(classes["HCredentials"]).new()
	creds.set(&"product_name", "conformance test")
	creds.set(&"product_version", "1.0")
	for key in ["product_id", "sandbox_id", "deployment_id", "client_id"]:
		creds.set(key, DUMMY_ID)
	creds.set(&"client_secret", DUMMY_SECRET)
	return await root.get_node(^"/root/HPlatform").call(&"setup_eos_async", creds)


func _default(kind: String):
	match kind:
		"int", "int64_t":
			return 0
		"String":
			return ""
		"bool":
			return false
		"double":
			return 0.0
		"Array":
			return []
		"Dictionary":
			return {}
		"PackedByteArray":
			return PackedByteArray()
	return null


func _hand_written_class(name: String) -> bool:
	return name in ["EOSGContinuanceToken", "EOSGMultiplayerPeer", "EOSGPacketPeerMediator", "EOSGPlayerDataStorageFileTransferRequest", "EOSGTitleStorageFileTransferRequest"]


func _constant(root: GDScript, path: Array):
	var value = root
	for name in path:
		value = value.get_script_constant_map()[name]
	return value


func _problem(expected: Dictionary, result, eos: GDScript) -> String:
	var kind: String = expected.keys()[0]
	var want = expected[kind]
	match kind:
		"dict":
			var code = eos.Result[want]
			if typeof(result) != TYPE_DICTIONARY or result.size() != 1 or result.get("result_code") != code:
				return "expected {result_code = %s}, got %s" % [want, var_to_str(result)]
		"result":
			if typeof(result) != TYPE_INT or result != eos.Result[want]:
				return "expected %s, got %s" % [want, var_to_str(result)]
		"type":
			if type_string(typeof(result)) != want:
				return "expected a %s, got %s" % [want, type_string(typeof(result))]
		"empty":
			if type_string(typeof(result)) != want or not result.is_empty():
				return "expected an empty %s, got %s" % [want, var_to_str(result)]
		"request":
			var code = eos.Result[want]
			if not result is EOSGRequest or not result.is_done():
				return "expected an EOSGRequest completed with {result_code = %s}, got %s" % [want, var_to_str(result)]
			var completed: Dictionary = result.get_result()
			if completed.size() != 1 or completed.get("result_code") != code:
				return "expected an EOSGRequest completed with {result_code = %s}, got %s" % [want, var_to_str(completed)]
		"void":
			if result != null:
				return "expected null, got %s" % var_to_str(result)
		_:
			if typeof(result) != typeof(want if kind != "int" else 0) or result != want:
				return "expected %s, got %s" % [var_to_str(want), var_to_str(result)]
	return ""
