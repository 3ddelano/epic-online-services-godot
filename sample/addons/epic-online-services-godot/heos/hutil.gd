## Internal helpers shared by HEOS classes
class_name HUtil
extends RefCounted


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


static func _attribute_type(value: Variant) -> EOS.AttributeType:
	match typeof(value):
		TYPE_BOOL:
			return EOS.AttributeType.Boolean
		TYPE_INT:
			return EOS.AttributeType.Int64
		TYPE_FLOAT:
			return EOS.AttributeType.Double
	return EOS.AttributeType.String


static func _report_result(source: Object, operation: String, result_code: EOS.Result) -> bool:
	source.set(&"last_result", result_code)
	if result_code == EOS.Result.Success:
		return true
	var tree := Engine.get_main_loop() as SceneTree
	var platform: Node = tree.root.get_node_or_null(^"/root/HPlatform") if tree else null
	if platform:
		platform.emit_signal(&"operation_failed", operation, result_code)
	return false


static func _acknowledge_ui_event(ui_event_id: int, result_code: EOS.Result) -> void:
	if ui_event_id == 0:
		return
	var opts := EOS.UI.AcknowledgeEventIdOptions.new()
	opts.ui_event_id = ui_event_id
	opts.result = result_code
	EOS.UI.UIInterface.acknowledge_event_id(opts)


static func _typed_array(values: Array, type: Variant.Type) -> Array:
	return Array(values, type, &"", null)
