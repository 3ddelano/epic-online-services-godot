## Builds the text that [code]print()[/code] and [code]str()[/code] show for an EOSG object
extends RefCounted

const _MAX_STRING_LENGTH := 64
const _HIDDEN := "<hidden>"


## Returns [code]Type(name=value, ...)[/code] with the public script variables of [param object]. Strings are quoted and shortened, enum values show their name, and the variables in [param hidden] show [code]<hidden>[/code] when they are set.
static func describe(object: Object, type_name: String, hidden: PackedStringArray = PackedStringArray()) -> String:
	var parts: PackedStringArray = []
	for property: Dictionary in object.get_property_list():
		var name: String = property.name
		if not (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) or name.begins_with("_"):
			continue
		var value: Variant = object.get(name)
		if name in hidden and value:
			parts.append("%s=%s" % [name, _HIDDEN])
		elif property.usage & PROPERTY_USAGE_CLASS_IS_ENUM and value is int:
			parts.append("%s=%s" % [name, _enum_text(property.class_name, value)])
		else:
			parts.append("%s=%s" % [name, _value_text(value)])
	return "%s(%s)" % [type_name, ", ".join(parts)]


static func _value_text(value: Variant) -> String:
	match typeof(value):
		TYPE_STRING, TYPE_STRING_NAME:
			var text := str(value)
			if text.length() > _MAX_STRING_LENGTH:
				text = text.left(_MAX_STRING_LENGTH - 3) + "..."
			return "\"%s\"" % text.c_escape()
		TYPE_ARRAY:
			var items: PackedStringArray = []
			for item: Variant in value:
				items.append(_value_text(item))
			return "[%s]" % ", ".join(items)
		TYPE_DICTIONARY:
			var pairs: PackedStringArray = []
			for key: Variant in value:
				pairs.append("%s: %s" % [_value_text(key), _value_text(value[key])])
			return "{%s}" % ", ".join(pairs)
		TYPE_OBJECT:
			return str(value) if is_instance_valid(value) else "null"
	return str(value)


static func _enum_text(enum_path: String, value: int) -> String:
	var parts := enum_path.split(".")
	var scope: Variant = null
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if entry["class"] == parts[0]:
			scope = load(entry.path)
	for part: String in parts.slice(1):
		if not scope is Script:
			return str(value)
		scope = (scope as Script).get_script_constant_map().get(part)
	if scope is Dictionary:
		var key: Variant = (scope as Dictionary).find_key(value)
		if key != null:
			return str(key)
	return str(value)
