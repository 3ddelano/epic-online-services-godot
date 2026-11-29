class_name KWSView
extends VBoxContainer

var permissions = []

@onready var age_gate_btn = %AgeGateBtn
@onready var age_gate_label = %AgeGateLabel
@onready var refresh_btn = %RefreshBtn
@onready var status_label = %StatusLabel
@onready var permissions_label = %PermissionsRichTextLabel
@onready var permission_key_line_edit = %PermissionKeyLineEdit
@onready var check_btn = %CheckBtn
@onready var check_status_label = %CheckStatusLabel


func _ready() -> void:
	visibility_changed.connect(_on_query_permissions)
	HAuth.logged_out.connect(_on_logged_out)

	age_gate_btn.pressed.connect(_on_age_gate_btn_pressed)
	refresh_btn.pressed.connect(_on_query_permissions)
	permission_key_line_edit.text_changed.connect(_on_permission_key_text_changed)
	check_btn.pressed.connect(_on_check_btn_pressed)
	_rebuild_ui()


func _on_age_gate_btn_pressed():
	age_gate_btn.disabled = true
	age_gate_label.text = "Querying age gate..."

	EOS.KWS.KWSInterface.query_age_gate(EOS.KWS.QueryAgeGateOptions.new())
	var ret: Dictionary = await IEOS.kws_interface_query_age_gate_callback
	age_gate_btn.disabled = false
	if not EOS.is_success(ret):
		age_gate_label.text = "Query Failed: " + EOS.result_str(ret)
		return
	age_gate_label.text = "Age of consent in %s is %d" % [ret.country_code, ret.age_of_consent]


func _on_query_permissions():
	if not visible or refresh_btn.disabled:
		return
	refresh_btn.disabled = true
	status_label.text = "Querying permissions..."

	EOS.KWS.KWSInterface.query_permissions(EOS.KWS.QueryPermissionsOptions.new())
	var ret: Dictionary = await IEOS.kws_interface_query_permissions_callback
	refresh_btn.disabled = false
	permissions = []
	if not EOS.is_success(ret):
		status_label.text = "Query Failed: " + EOS.result_str(ret)
		_rebuild_ui()
		return

	var count := EOS.KWS.KWSInterface.get_permissions_count(EOS.KWS.GetPermissionsCountOptions.new())
	for i in count:
		var copy_opts = EOS.KWS.CopyPermissionByIndexOptions.new()
		copy_opts.index = i
		var copy_ret = EOS.KWS.KWSInterface.copy_permission_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			permissions.append(copy_ret.permission)

	status_label.text = "Found %d permission(s)" % permissions.size()
	_rebuild_ui()


func _on_logged_out():
	permissions = []
	age_gate_label.text = ""
	status_label.text = ""
	check_status_label.text = ""
	_rebuild_ui()


func _on_permission_key_text_changed(new_text: String):
	check_btn.disabled = new_text.strip_edges() == ""


func _on_check_btn_pressed():
	var opts = EOS.KWS.GetPermissionByKeyOptions.new()
	opts.key = permission_key_line_edit.text.strip_edges()
	var ret = EOS.KWS.KWSInterface.get_permission_by_key(opts)
	if not EOS.is_success(ret):
		check_status_label.text = "Check Failed: " + EOS.result_str(ret)
		return
	check_status_label.text = "%s is %s" % [opts.key, _status_name(ret.permission)]


func _status_name(status: int) -> String:
	return EOS.KWS.KWSPermissionStatus.find_key(status)


func _rebuild_ui():
	if permissions.is_empty():
		permissions_label.text = "No permissions"
		return

	var rows_bbcode = ""
	for permission in permissions:
		rows_bbcode += "[cell]%s[/cell][cell]%s[/cell]" % [permission.name, _status_name(permission.status)]
	permissions_label.text = "[table=2][cell][b]Permission[/b][/cell][cell][b]Status[/b][/cell]%s[/table]" % rows_bbcode
