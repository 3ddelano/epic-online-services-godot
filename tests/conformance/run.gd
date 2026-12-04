extends SceneTree

const DIR_ARG := "--eosg-conformance-dir="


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
		if case.has("skip"):
			print("CASE skip %s: %s" % [case.binding, case.skip])
			continue
		var args: Array = case.args.map(_default)
		if case.has("options"):
			args.push_front(_constant(eos, case.options).new())
		var result
		if case.has("handle"):
			result = ClassDB.instantiate(case.handle).callv(case.method, args)
		else:
			result = _constant(eos, case.path.slice(0, -1)).callv(case.path[-1], args)
		var problem := _problem(case.expected, result, eos)
		print("CASE %s %s%s" % ["ok" if problem.is_empty() else "fail", case.binding, "" if problem.is_empty() else ": " + problem])
	for method in ClassDB.class_get_method_list("IEOS", true):
		if not method.name.begins_with("_") and not covered.has(method.name):
			print("CASE fail %s: no conformance case" % method.name)
	for name in ClassDB.get_class_list():
		if name.begins_with("EOSG") and ClassDB.can_instantiate(name):
			for method in ClassDB.class_get_method_list(name, true):
				var binding: String = "%s.%s" % [name, method.name]
				if not method.name.begins_with("_") and not covered.has(binding) and not _hand_written_class(name):
					print("CASE fail %s: no conformance case" % binding)
	print("CONFORMANCE DONE")
	quit()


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
			if not result is EOSGRequest or not result.is_done() or result.get_result().get("result_code") != code:
				return "expected an EOSGRequest completed with %s, got %s" % [want, var_to_str(result)]
		"void":
			if result != null:
				return "expected null, got %s" % var_to_str(result)
		_:
			if typeof(result) != typeof(want if kind != "int" else 0) or result != want:
				return "expected %s, got %s" % [var_to_str(want), var_to_str(result)]
	return ""
