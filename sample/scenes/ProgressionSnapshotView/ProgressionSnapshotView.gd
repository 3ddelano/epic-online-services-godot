class_name ProgressionSnapshotView
extends VBoxContainer

var snapshot_id = null
var progression: Array[String] = []

@onready var begin_btn = %BeginBtn
@onready var snapshot_label = %SnapshotLabel
@onready var key_line_edit = %KeyLineEdit
@onready var value_line_edit = %ValueLineEdit
@onready var add_btn = %AddBtn
@onready var progression_label = %ProgressionLabel
@onready var submit_btn = %SubmitBtn
@onready var end_btn = %EndBtn
@onready var delete_btn = %DeleteBtn
@onready var status_label = %StatusLabel


func _ready() -> void:
	HAuth.logged_out.connect(_on_logged_out)

	begin_btn.pressed.connect(_on_begin_btn_pressed)
	key_line_edit.text_changed.connect(_on_key_text_changed)
	add_btn.pressed.connect(_on_add_btn_pressed)
	submit_btn.pressed.connect(_on_submit_btn_pressed)
	end_btn.pressed.connect(_on_end_btn_pressed)
	delete_btn.pressed.connect(_on_delete_btn_pressed)
	_rebuild_ui()


func _on_logged_out():
	_close_snapshot()
	status_label.text = ""


func _on_key_text_changed(_new_text: String):
	_rebuild_ui()


func _on_begin_btn_pressed():
	var opts := EOS.ProgressionSnapshot.BeginSnapshotOptions.new()
	var ret: Dictionary = EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot(opts)
	if not EOS.is_success(ret):
		status_label.text = "Begin Failed: " + EOS.result_str(ret)
		return
	snapshot_id = ret.snapshot_id
	progression = []
	status_label.text = "Snapshot started"
	_rebuild_ui()


func _on_add_btn_pressed():
	var opts := EOS.ProgressionSnapshot.AddProgressionOptions.new()
	opts.snapshot_id = snapshot_id
	opts.key = key_line_edit.text.strip_edges()
	opts.value = value_line_edit.text.strip_edges()
	var res: EOS.Result = EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(opts)
	if not EOS.is_success(res):
		status_label.text = "Add Failed: " + EOS.result_str(res)
		return
	progression.append("%s = %s" % [opts.key, opts.value])
	key_line_edit.clear()
	value_line_edit.clear()
	status_label.text = "Added %s" % opts.key
	_rebuild_ui()


func _on_submit_btn_pressed():
	submit_btn.disabled = true
	status_label.text = "Submitting snapshot..."

	var opts := EOS.ProgressionSnapshot.SubmitSnapshotOptions.new()
	opts.snapshot_id = snapshot_id
	EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot(opts)
	var ret: Dictionary = await IEOS.progression_snapshot_interface_submit_snapshot_callback
	_rebuild_ui()
	if not EOS.is_success(ret):
		status_label.text = "Submit Failed: " + EOS.result_str(ret)
		return
	status_label.text = "Snapshot submitted"


func _on_end_btn_pressed():
	var opts := EOS.ProgressionSnapshot.EndSnapshotOptions.new()
	opts.snapshot_id = snapshot_id
	var res: EOS.Result = EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(opts)
	if not EOS.is_success(res):
		status_label.text = "End Failed: " + EOS.result_str(res)
		return
	_close_snapshot()
	status_label.text = "Snapshot ended"


func _on_delete_btn_pressed():
	delete_btn.disabled = true
	status_label.text = "Deleting snapshots..."

	EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot(EOS.ProgressionSnapshot.DeleteSnapshotOptions.new())
	var ret: Dictionary = await IEOS.progression_snapshot_interface_delete_snapshot_callback
	delete_btn.disabled = false
	if not EOS.is_success(ret):
		status_label.text = "Delete Failed: " + EOS.result_str(ret)
		return
	status_label.text = "Snapshots deleted"


func _close_snapshot():
	snapshot_id = null
	progression = []
	key_line_edit.clear()
	value_line_edit.clear()
	_rebuild_ui()


func _rebuild_ui():
	var is_open: bool = snapshot_id != null
	begin_btn.disabled = is_open
	snapshot_label.text = "Snapshot %d" % snapshot_id if is_open else "No snapshot"
	key_line_edit.editable = is_open
	value_line_edit.editable = is_open
	add_btn.disabled = not is_open or key_line_edit.text.strip_edges() == ""
	submit_btn.disabled = not is_open or progression.is_empty()
	end_btn.disabled = not is_open
	progression_label.text = "\n".join(progression) if not progression.is_empty() else "No progression added"
