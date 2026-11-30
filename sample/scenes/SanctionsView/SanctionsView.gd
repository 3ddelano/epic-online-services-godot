class_name SanctionsView
extends VBoxContainer

var sanctions = []

@onready var refresh_btn = %RefreshBtn
@onready var status_label = %StatusLabel
@onready var sanctions_label = %SanctionsRichTextLabel
@onready var reference_id_line_edit = %ReferenceIdLineEdit
@onready var reason_btn = %ReasonOptionBtn
@onready var appeal_btn = %AppealBtn
@onready var appeal_status_label = %AppealStatusLabel


func _ready() -> void:
	visibility_changed.connect(_on_query_sanctions)
	HAuth.logged_out.connect(_on_logged_out)

	refresh_btn.pressed.connect(_on_query_sanctions)
	reference_id_line_edit.text_changed.connect(_on_reference_id_text_changed)
	appeal_btn.pressed.connect(_on_appeal_btn_pressed)

	for reason_name in EOS.Sanctions.AppealReason:
		var reason = EOS.Sanctions.AppealReason[reason_name]
		if reason != EOS.Sanctions.AppealReason.Invalid:
			reason_btn.add_item(reason_name.capitalize(), reason)
	_rebuild_ui()


func _on_query_sanctions():
	if not visible or refresh_btn.disabled:
		return
	refresh_btn.disabled = true
	status_label.text = "Querying sanctions..."

	var query_opts = EOS.Sanctions.QueryActivePlayerSanctionsOptions.new()
	EOS.Sanctions.SanctionsInterface.query_active_player_sanctions(query_opts)
	var ret: Dictionary = await IEOS.sanctions_interface_query_active_player_sanctions_callback
	refresh_btn.disabled = false
	if not EOS.is_success(ret):
		status_label.text = "Query Failed: " + EOS.result_str(ret)
		return

	sanctions = []
	var count := EOS.Sanctions.SanctionsInterface.get_player_sanction_count(EOS.Sanctions.GetPlayerSanctionCountOptions.new())
	for i in count:
		var copy_opts = EOS.Sanctions.CopyPlayerSanctionByIndexOptions.new()
		copy_opts.sanction_index = i
		var copy_ret = EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			sanctions.append(copy_ret.sanction)

	status_label.text = "Found %d active sanction(s)" % sanctions.size()
	_rebuild_ui()


func _on_logged_out():
	sanctions = []
	status_label.text = ""
	appeal_status_label.text = ""
	_rebuild_ui()


func _on_reference_id_text_changed(new_text: String):
	appeal_btn.disabled = new_text.strip_edges() == ""


func _on_appeal_btn_pressed():
	appeal_btn.disabled = true
	appeal_status_label.text = "Sending appeal..."

	var opts = EOS.Sanctions.CreatePlayerSanctionAppealOptions.new()
	opts.reference_id = reference_id_line_edit.text.strip_edges()
	opts.reason = reason_btn.get_selected_id()
	EOS.Sanctions.SanctionsInterface.create_player_sanction_appeal(opts)
	var ret: Dictionary = await IEOS.sanctions_interface_create_player_sanction_appeal_callback
	_on_reference_id_text_changed(reference_id_line_edit.text)
	if not EOS.is_success(ret):
		appeal_status_label.text = "Appeal Failed: " + EOS.result_str(ret)
		return
	appeal_status_label.text = "Appeal sent for " + ret.reference_id


func _rebuild_ui():
	if sanctions.is_empty():
		sanctions_label.text = "No active sanctions"
		return

	var base_bbcode = """[table=4]
[cell][b]Action[/b][/cell]
[cell][b]Placed[/b][/cell]
[cell][b]Expires[/b][/cell]
[cell][b]Reference Id[/b][/cell]
%s
[/table]"""

	var rows_bbcode = ""
	for sanction in sanctions:
		rows_bbcode += "[cell]%s[/cell]" % sanction.action
		rows_bbcode += "[cell]%s[/cell]" % Time.get_datetime_string_from_unix_time(sanction.time_placed, true)
		if sanction.time_expires == 0:
			rows_bbcode += "[cell]Permanent[/cell]"
		else:
			rows_bbcode += "[cell]%s[/cell]" % Time.get_datetime_string_from_unix_time(sanction.time_expires, true)
		rows_bbcode += "[cell]%s[/cell]" % sanction.reference_id

	sanctions_label.text = base_bbcode % rows_bbcode
