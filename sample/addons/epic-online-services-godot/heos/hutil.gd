## Internal helpers shared by HEOS classes
class_name HUtil
extends RefCounted

const _NEEDS_PLATFORM := 0
const _NEEDS_LOGIN := 1
const _NEEDS_EPIC_ACCOUNT := 2
const _ID_LENGTH := 32


static func _check_diff_and_set(p_obj: Object, p_key: String, p_value: Variant, p_name: String = "") -> bool:
	if p_key in p_obj:
		var orig: Variant = p_obj.get(p_key)
		p_obj.set(p_key, p_value)
		if orig != p_value:
			if HLog.log_level >= HLog.LogLevel.VERBOSE:
				print_rich("[color=yellow]CHANGED %s[/color]: %s = %s -> %s" % [p_name, p_key, orig, p_value])
			return true

	return false


static func _check_diff_and_set_dict(p_dict: Dictionary, p_key: Variant, p_value: Variant, p_name: String = "") -> bool:
	if p_dict.has(p_key):
		var orig: Variant = p_dict[p_key]
		p_dict[p_key] = p_value
		if orig != p_value:
			if HLog.log_level >= HLog.LogLevel.VERBOSE:
				print_rich("[color=yellow]CHANGED %s[/color]: %s = %s -> %s" % [p_name, p_key, orig, p_value])
			return true
	return false


static func _check_attr_diff(orig_attrs: Array, new_attrs: Array, p_name: String = "") -> void:
	if HLog.log_level < HLog.LogLevel.VERBOSE:
		return

	var orig_map: Dictionary = {}
	for attr: Dictionary in orig_attrs:
		orig_map[attr.key] = attr
	
	var new_map: Dictionary = {}
	for attr: Dictionary in new_attrs:
		new_map[attr.key] = attr
	
	for id: Variant in orig_map.keys():
		if not new_map.has(id):
			print_rich("[color=yellow]CHANGED %s[/color]: attr removed: %s = (%s,%s)" % [p_name, id, orig_map[id].value, orig_map[id].visibility])
		else:
			var old_attr: Variant = orig_map[id]
			var new_attr: Variant = new_map[id]
			if not (old_attr.value == new_attr.value and old_attr.visibility == new_attr.visibility):
				print_rich("[color=yellow]CHANGED %s[/color]: attr updated: %s = (%s,%s) -> (%s,%s)" % [p_name, id, old_attr.value, old_attr.visibility, new_attr.value, new_attr.visibility])
	
	for id: Variant in new_map.keys():
		if not orig_map.has(id):
			print_rich("[color=yellow]CHANGED %s[/color]: attr added: %s = (%s,%s)" % [p_name, id, new_map[id].value, new_map[id].visibility])


static func _find_attribute(attributes: Array[Dictionary], key: String) -> Dictionary:
	for attr: Dictionary in attributes:
		if attr.key.nocasecmp_to(key) == 0:
			return attr
	return {}


static func _new_attribute(key: String, value: Variant, scope_key: StringName, scope: int) -> Dictionary:
	if not _attribute_problem(key, value).is_empty():
		return {}
	if value is StringName:
		value = String(value)
	var attr := {key = key, value = value}
	attr[scope_key] = scope
	return attr


static func _attribute_problem(key: Variant, value: Variant, kind: String = "attribute") -> String:
	if str(key).is_empty():
		return "%s keys must not be empty" % kind
	if not typeof(value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME]:
		return "%s %s must be a bool, int, float or String, got %s" % [kind, str(key), type_string(typeof(value))]
	return ""


static func _attributes_problem(attributes: Dictionary, kind: String = "attribute") -> String:
	for key: Variant in attributes:
		var problem := _attribute_problem(key, attributes[key], kind)
		if not problem.is_empty():
			return problem
	return ""


static func _queue_attribute(to_add: Dictionary, to_remove: Array[String], attr: Dictionary) -> bool:
	if attr.is_empty():
		return false
	var upper_key: String = attr.key.to_upper()
	to_remove.erase(upper_key)
	to_add[upper_key] = attr
	return true


static func _queue_attribute_removal(to_add: Dictionary, to_remove: Array[String], key: String) -> bool:
	if key.is_empty():
		return false
	var upper_key := key.to_upper()
	to_add.erase(upper_key)
	if not upper_key in to_remove:
		to_remove.append(upper_key)
	return true


static func _clear_sent_attributes(to_add: Dictionary, to_remove: Array[String], sent: Dictionary, sent_removals: Array[String]) -> void:
	for key: String in sent:
		if to_add.get(key) == sent[key]:
			to_add.erase(key)
	for key: String in sent_removals:
		to_remove.erase(key)


static func _set_search_parameter(search: RefCounted, options_class: GDScript, attr: Dictionary) -> EOS.Result:
	var opts: RefCounted = options_class.new()
	opts.set(&"key", attr.key)
	opts.set(&"value", attr.value)
	opts.set(&"value_type", _attribute_type(attr.value))
	opts.set(&"comparison_op", attr.comparison)
	return search.call(&"set_parameter", opts)


static func _attribute_type(value: Variant) -> EOS.AttributeType:
	match typeof(value):
		TYPE_BOOL:
			return EOS.AttributeType.Boolean
		TYPE_INT:
			return EOS.AttributeType.Int64
		TYPE_FLOAT:
			return EOS.AttributeType.Double
	return EOS.AttributeType.String


static func _search_filters(attributes: Variant) -> Array[Dictionary]:
	var filters: Array[Dictionary] = []
	var groups: Array = attributes if attributes is Array else [attributes]
	for group: Variant in groups:
		if not group is Dictionary or group.is_empty():
			return []
		var entries: Array[Dictionary] = []
		if group.has("key"):
			entries.append({key = group.key, value = group.get("value"), comparison = group.get("comparison", EOS.ComparisonOp.Equal)})
		else:
			for key: Variant in group:
				entries.append({key = key, value = group[key], comparison = EOS.ComparisonOp.Equal})
		for entry: Dictionary in entries:
			if entry.value is StringName:
				entry.value = String(entry.value)
			if not (entry.key is String or entry.key is StringName) or not typeof(entry.value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]:
				return []
			entry.key = str(entry.key)
			filters.append(entry)
	return filters


static func _autoload(path: NodePath) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null(path) if tree else null


static func _local_user_id() -> String:
	var auth: Node = _autoload(^"/root/HAuth")
	return auth.product_user_id if auth else ""


static func _is_logged_in() -> bool:
	var auth: Node = _autoload(^"/root/HAuth")
	return auth != null and auth.is_logged_in()


static func _has_epic_account() -> bool:
	var auth: Node = _autoload(^"/root/HAuth")
	return auth != null and auth.has_epic_account()


static func _report_result(source: Object, operation: String, result_code: EOS.Result, log_failure: bool = true) -> bool:
	source.set(&"last_result", result_code)
	if result_code == EOS.Result.Success:
		return true
	if log_failure:
		var auth: Node = _autoload(^"/root/HAuth")
		var reason := "result_code=%s" % EOS.result_str(result_code)
		if result_code == EOS.Result.InvalidUser and auth and not auth.call(&"is_logged_in"):
			reason = "no user is logged in"
		HLog.logger(operation.get_slice(".", 0)).error("%s failed: %s" % [operation, reason])
	var platform: Node = _autoload(^"/root/HPlatform")
	if platform:
		platform.emit_signal(&"operation_failed", operation, result_code)
	return false


static func _report_problem(source: Object, operation: String, result_code: EOS.Result, problem: String) -> bool:
	HLog.logger(operation.get_slice(".", 0)).error("%s failed: %s" % [operation, problem])
	return _report_result(source, operation, result_code, false)


static func _report_lookup(source: Object, operation: String, result_code: EOS.Result, missing: String) -> bool:
	if result_code != EOS.Result.NotFound:
		return _report_result(source, operation, result_code)
	HLog.logger(operation.get_slice(".", 0)).debug("%s: %s" % [operation, missing])
	source.set(&"last_result", result_code)
	return false


static func _check_ready(source: Object, operation: String, needs: int = _NEEDS_LOGIN) -> bool:
	var result_code := _ready_result(operation, needs)
	return result_code == EOS.Result.Success or _report_result(source, operation, result_code, false)


static func _ready_result(operation: String, needs: int = _NEEDS_LOGIN) -> EOS.Result:
	var platform: Node = _autoload(^"/root/HPlatform")
	var logger := HLog.logger(operation.get_slice(".", 0))
	if platform == null or not platform.call(&"is_ready"):
		if platform and platform.get(&"_platform_created"):
			logger.error("%s failed: the EOS platform was released" % operation)
		else:
			logger.error("%s failed: the EOS platform is not set up. Call HPlatform.setup_eos_async() first" % operation)
		return EOS.Result.NotConfigured
	if needs == _NEEDS_PLATFORM:
		return EOS.Result.Success
	var auth: Node = _autoload(^"/root/HAuth")
	if needs == _NEEDS_EPIC_ACCOUNT:
		if auth and auth.call(&"has_epic_account"):
			return EOS.Result.Success
		logger.error("%s failed: it needs a user logged in with an Epic account" % operation)
		return EOS.Result.InvalidUser
	if auth and auth.call(&"is_logged_in"):
		return EOS.Result.Success
	logger.error("%s failed: no user is logged in" % operation)
	return EOS.Result.InvalidUser


static func _check_product_user_ids(source: Object, operation: String, product_user_ids: PackedStringArray) -> bool:
	return _check_ids(source, operation, product_user_ids, "a product user id", "HAuth.product_user_id")


static func _check_epic_account_ids(source: Object, operation: String, epic_account_ids: PackedStringArray) -> bool:
	return _check_ids(source, operation, epic_account_ids, "an Epic account id", "HAuth.epic_account_id or HUserInfo.user_id")


static func _check_ids(source: Object, operation: String, ids: PackedStringArray, kind: String, example: String) -> bool:
	for id: String in ids:
		if not _is_id(id):
			var reason := "the %s is empty" % kind.substr(kind.find(" ") + 1) if id.is_empty() else "%s has %d hexadecimal characters, like %s" % [kind, _ID_LENGTH, example]
			return _report_problem(source, operation, EOS.Result.InvalidParameters, reason)
	return true


static func _is_id(id: String) -> bool:
	return id.length() == _ID_LENGTH and id.to_lower().lstrip("0123456789abcdef").is_empty()


static func _acknowledge_ui_event(ui_event_id: int, result_code: EOS.Result) -> void:
	if ui_event_id == 0:
		return
	var opts := EOS.UI.AcknowledgeEventIdOptions.new()
	opts.ui_event_id = ui_event_id
	opts.result = result_code
	EOS.UI.UIInterface.acknowledge_event_id(opts)


static func _typed_array(values: Array, type: Variant.Type) -> Array:
	return Array(values, type, &"", null)
