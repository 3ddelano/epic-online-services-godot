class_name ReportsView
extends VBoxContainer

@onready var reported_user_id_line_edit = %ReportedUserIdLineEdit
@onready var category_btn = %CategoryOptionBtn
@onready var message_line_edit = %MessageLineEdit
@onready var context_line_edit = %ContextLineEdit
@onready var send_btn = %SendBtn
@onready var status_label = %StatusLabel


func _ready() -> void:
	HAuth.logged_out.connect(_on_logged_out)

	reported_user_id_line_edit.text_changed.connect(_on_reported_user_id_text_changed)
	send_btn.pressed.connect(_on_send_btn_pressed)

	for category_name in EOS.Reports.PlayerReportsCategory:
		var category = EOS.Reports.PlayerReportsCategory[category_name]
		if category != EOS.Reports.PlayerReportsCategory.Invalid:
			category_btn.add_item(category_name.capitalize(), category)


func _on_logged_out():
	_clear_form()
	status_label.text = ""


func _on_reported_user_id_text_changed(new_text: String):
	send_btn.disabled = new_text.strip_edges() == ""


func _on_send_btn_pressed():
	send_btn.disabled = true
	status_label.text = "Sending report..."

	var opts = EOS.Reports.SendPlayerBehaviorReportOptions.new()
	opts.reported_user_id = reported_user_id_line_edit.text.strip_edges()
	opts.category = category_btn.get_selected_id()
	opts.message = message_line_edit.text.strip_edges()
	opts.context = context_line_edit.text.strip_edges()
	EOS.Reports.ReportsInterface.send_player_behavior_report(opts)
	var ret: Dictionary = await IEOS.reports_interface_send_player_behavior_report_callback
	if not EOS.is_success(ret):
		_on_reported_user_id_text_changed(reported_user_id_line_edit.text)
		status_label.text = "Report Failed: " + EOS.result_str(ret)
		return
	_clear_form()
	status_label.text = "Report sent: %s" % category_btn.get_item_text(category_btn.selected)


func _clear_form():
	reported_user_id_line_edit.clear()
	message_line_edit.clear()
	context_line_edit.clear()
	_on_reported_user_id_text_changed("")
