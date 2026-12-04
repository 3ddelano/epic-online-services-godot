extends SceneTree

const ADDON := "res://addons/epic-online-services-godot"
const OUT_ARG := "--eosg-api-out="

var _lines: PackedStringArray = []


func _initialize() -> void:
	var out := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG):
			out = arg.substr(OUT_ARG.length())
	if out.is_empty():
		printerr("missing %s<path>" % OUT_ARG)
		quit(2)
		return
	for name in ClassDB.get_class_list():
		if name == "IEOS" or name.begins_with("EOSG"):
			_native_class(name)
	for path in _scripts(ADDON):
		var script: Script = load(path)
		var name: String = script.get_global_name()
		_script_class(script, name if name else path.trim_prefix(ADDON + "/"), true)
	_lines.sort()
	var file := FileAccess.open(out, FileAccess.WRITE)
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	quit()


func _scripts(dir: String) -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		if sub != "bin":
			found.append_array(_scripts(dir.path_join(sub)))
	found.sort()
	return found


func _type(info: Dictionary) -> String:
	if info.get("class_name", ""):
		return info.class_name
	if info.type == TYPE_NIL:
		return "Variant" if info.get("usage", 0) & PROPERTY_USAGE_NIL_IS_VARIANT or info.get("name", "") != "" else "void"
	return type_string(info.type)


func _args(method: Dictionary) -> String:
	var args: PackedStringArray = []
	var defaults: Array = method.get("default_args", [])
	var first_default: int = method.args.size() - defaults.size()
	for i in method.args.size():
		var arg: Dictionary = method.args[i]
		var text := "%s: %s" % [arg.name, _type(arg)]
		if i >= first_default:
			text += " = %s" % var_to_str(defaults[i - first_default])
		args.append(text)
	return ", ".join(args)


func _return(method: Dictionary) -> String:
	var info: Dictionary = method.get("return", {})
	if info.is_empty() or (info.type == TYPE_NIL and not info.get("usage", 0) & PROPERTY_USAGE_NIL_IS_VARIANT):
		return "void"
	return _type(info)


func _native_class(name: String) -> void:
	_lines.append("class %s extends %s" % [name, ClassDB.get_parent_class(name)])
	for method in ClassDB.class_get_method_list(name, true):
		if method.name.begins_with("_"):
			continue
		var prefix := "static func" if method.flags & METHOD_FLAG_STATIC else "func"
		_lines.append("%s %s.%s(%s) -> %s" % [prefix, name, method.name, _args(method), _return(method)])
	for signal_info in ClassDB.class_get_signal_list(name, true):
		_lines.append("signal %s.%s(%s)" % [name, signal_info.name, _args(signal_info)])
	for constant in ClassDB.class_get_integer_constant_list(name, true):
		var value := var_to_str(ClassDB.class_get_integer_constant(name, constant))
		var enum_name := ClassDB.class_get_integer_constant_enum(name, constant, true)
		if enum_name:
			_lines.append("enum %s.%s.%s = %s" % [name, enum_name, constant, value])
		else:
			_lines.append("const %s.%s: int = %s" % [name, constant, value])


func _script_class(script: Script, name: String, top_level: bool) -> void:
	var base: Script = script.get_base_script()
	var parent: String = base.get_global_name() if base else script.get_instance_base_type()
	_lines.append("class %s extends %s" % [name, parent])
	var inherited := {}
	if base:
		for method in base.get_script_method_list():
			inherited[method.name] = true
		for property in base.get_script_property_list():
			inherited[property.name] = true
	for method in script.get_script_method_list():
		if method.name.begins_with("_") or inherited.has(method.name) or method.name.begins_with("@"):
			continue
		var prefix := "static func" if method.flags & METHOD_FLAG_STATIC else "func"
		_lines.append("%s %s.%s(%s) -> %s" % [prefix, name, method.name, _args(method), _return(method)])
	for property in script.get_script_property_list():
		if property.name.begins_with("_") or inherited.has(property.name) or not property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			continue
		_lines.append("var %s.%s: %s" % [name, property.name, _type(property)])
	for signal_info in script.get_script_signal_list():
		if not signal_info.name.begins_with("_"):
			_lines.append("signal %s.%s(%s)" % [name, signal_info.name, _args(signal_info)])
	for constant_name in script.get_script_constant_map():
		var value = script.get_script_constant_map()[constant_name]
		var full: String = "%s.%s" % [name, constant_name]
		if value is Script:
			if value != script and (value as Script).resource_path.is_empty():
				_script_class(value, full, false)
		elif value is Dictionary:
			for key in value:
				_lines.append("enum %s.%s = %s" % [full, key, var_to_str(value[key])])
		elif not constant_name.begins_with("_"):
			_lines.append("const %s: %s = %s" % [full, type_string(typeof(value)), var_to_str(value)])
