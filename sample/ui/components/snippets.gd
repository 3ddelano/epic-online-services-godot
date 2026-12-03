class_name Snippets
extends RefCounted

static var _cache := {}
static var _track := RegEx.create_from_string("track\\((.*), \"[^\"]*\"(?:, [^)]*)?\\)")


static func available(script_path: String) -> bool:
	return FileAccess.file_exists(script_path) and _lines(script_path).size() > 0


static func extract(script_path: String, region: String) -> String:
	var lines := _lines(script_path)
	var out: PackedStringArray = []
	var depth := 0
	var inside := false
	for line in lines:
		var stripped := line.strip_edges()
		if stripped.begins_with("#region"):
			if inside:
				depth += 1
			elif stripped == "#region " + region:
				inside = true
				depth = 0
				if out.size() > 0:
					out.append("")
				continue
		elif stripped.begins_with("#endregion") and inside:
			if depth == 0:
				inside = false
				continue
			depth -= 1
		if inside and not stripped.begins_with("#region") and not stripped.begins_with("#endregion"):
			out.append(line)
	return _clean(out)


static func _clean(lines: PackedStringArray) -> String:
	var indent := 1000
	for line in lines:
		if line.strip_edges() == "":
			continue
		var n := 0
		while n < line.length() and line[n] == "\t":
			n += 1
		indent = mini(indent, n)
	var result: PackedStringArray = []
	for line in lines:
		var l := line.substr(indent) if line.strip_edges() != "" else ""
		var m := _track.search(l)
		if m:
			l = l.replace(m.get_string(0), m.get_string(1))
		result.append(l.replace("\t", "    "))
	return "\n".join(result).strip_edges(false, true)


static func _lines(script_path: String) -> PackedStringArray:
	if _cache.has(script_path):
		return _cache[script_path]
	var text := ""
	if FileAccess.file_exists(script_path):
		text = FileAccess.get_file_as_string(script_path)
	var lines := text.split("\n")
	_cache[script_path] = lines if text != "" else PackedStringArray()
	return _cache[script_path]
