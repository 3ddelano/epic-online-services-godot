extends Node

var _env = {}
var _has_file := false


func load_env(p_path := "res://.env"):
	if not FileAccess.file_exists(p_path):
		push_error("%s not found. Copy sample/.env.example to sample/.env and fill in your Epic Developer Portal credentials." % p_path)
		return {}

	_has_file = true
	var file = FileAccess.open(p_path, FileAccess.READ)
	var ret = {}
	while not file.eof_reached():
		var line = file.get_line()
		if line.lstrip(" ").begins_with("#"): continue
		var tokens = line.split("=", false, 1)
		if tokens.size() == 2:
			ret[tokens[0]] = tokens[1].lstrip("\"").rstrip("\"");
	return ret


func _ready() -> void:
	_env = load_env()


func get_var(p_name: String, p_default = null):
	if _env.has(p_name):
		return _env[p_name]
	if p_default == null:
		if _has_file:
			push_error("%s is missing from sample/.env. See sample/.env.example." % p_name)
		return ""
	return p_default
