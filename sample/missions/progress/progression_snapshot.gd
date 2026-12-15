extends Mission

const PORTAL_HINT := "Progression snapshots must be enabled for this deployment in the Developer Portal before submits succeed."

var _snapshot_id := -1
var _submit_error := ""
var _key: LineEdit
var _value: LineEdit
var _added: DataTable


func lead() -> String:
	return "A progression snapshot is a set of key-value pairs that describes how far a player has got. Epic uses it for features like cross-progression support, so the snapshot belongs to the player, not to your save files."


func how_it_works() -> String:
	return "Snapshots are built locally and sent in one go. [b]begin_snapshot[/b] returns an id, [b]add_progression[/b] adds key-value pairs to it, and [b]submit_snapshot[/b] uploads the whole set. [b]end_snapshot[/b] frees the local copy whether you submitted or not.\n\nOnly the latest submitted snapshot is kept. [b]delete_snapshot[/b] removes this player's stored data, for example when they ask you to erase it.\n\nThe feature has to be enabled for the deployment in the Developer Portal. Until it is, begin and add work locally but the submit fails."


func docs() -> Array:
	return [["Progression Snapshot interface", "https://dev.epicgames.com/docs/game-services/progression-snapshot"]]


func build() -> void:
	var begin := add_step("begin", "Start a snapshot", "Create an empty snapshot on this machine.")
	begin.add_action("Begin", _begin, true)

	var add := add_step("add", "Add progression", "Add a few key-value pairs, such as level and gold.")
	_key = text_input("Key", "level")
	_value = text_input("Value", "12")
	add.add_body(row([field("Key", _key), field("Value", _value)]))
	_added = table(["Key", "Value"], "Nothing added yet.")
	add.add_body(_added)
	add.add_action("Add", _add, true)
	add.repeatable = true

	var submit := add_step("submit", "Submit it", "Upload the snapshot to Epic.")
	submit.add_action("Submit", _submit, true)
	submit.continue_on_failure = true

	var end := add_step("end", "Free the local snapshot", "Release the snapshot from memory now that it is sent.")
	end.add_action("End", _end, true)

	var delete := add_step("delete", "Delete stored progression", "Remove every snapshot stored for this player.")
	delete.add_action("Delete", _delete, true)


func cleanup() -> void:
	if _snapshot_id >= 0:
		var opts := EOS.ProgressionSnapshot.EndSnapshotOptions.new()
		opts.snapshot_id = _snapshot_id
		EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(opts)


func _begin() -> void:
	#region begin
	var ret := EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot(EOS.ProgressionSnapshot.BeginSnapshotOptions.new())
	var snapshot_id: int = ret.get("snapshot_id", -1)
	#endregion
	record("begin_snapshot", ret.result_code)
	if not ok(ret):
		failed("begin", ret)
		return
	_snapshot_id = snapshot_id
	done("begin", "Snapshot %d is open." % snapshot_id)


func _add() -> void:
	var key := _key.text.strip_edges()
	var value := _value.text.strip_edges()
	if key == "":
		failed("add", "Enter a key.")
		return
	var snapshot_id := _snapshot_id
	#region add
	var opts := EOS.ProgressionSnapshot.AddProgressionOptions.new()
	opts.snapshot_id = snapshot_id
	opts.key = key
	opts.value = value
	var result := EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(opts)
	#endregion
	record("add_progression", result, key)
	if not ok(result):
		failed("add", result)
		return
	_added.add_row([key, value])
	done("add", "%d pair%s in the snapshot. Add more or move on." % [_added.row_count(), "" if _added.row_count() == 1 else "s"])


func _submit() -> void:
	var snapshot_id := _snapshot_id
	#region submit
	var opts := EOS.ProgressionSnapshot.SubmitSnapshotOptions.new()
	opts.snapshot_id = snapshot_id
	var ret: Dictionary = await track(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot(opts), "submit_snapshot").completed
	#endregion
	if ok(ret):
		done("submit", "Snapshot uploaded.")
	else:
		_submit_error = result_text(ret)
		failed("submit", "Failed: %s. %s You can still free the local snapshot below." % [_submit_error, PORTAL_HINT])


func _end() -> void:
	var snapshot_id := _snapshot_id
	#region end
	var opts := EOS.ProgressionSnapshot.EndSnapshotOptions.new()
	opts.snapshot_id = snapshot_id
	var result := EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(opts)
	#endregion
	record("end_snapshot", result)
	if ok(result):
		_snapshot_id = -1
		done("begin", "Snapshot %d was opened here. It is freed now." % snapshot_id)
		step("add").repeatable = false
		if step("submit").state == StepRow.State.FAILED:
			skip("submit", "Not uploaded: %s. %s" % [_submit_error, PORTAL_HINT])
		done("end", "Local snapshot freed. Use Start over to begin a new one.")
	else:
		failed("end", result)


func _delete() -> void:
	#region delete
	var ret: Dictionary = await track(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot(EOS.ProgressionSnapshot.DeleteSnapshotOptions.new()), "delete_snapshot").completed
	#endregion
	if ok(ret):
		done("delete", "Stored progression deleted.")
	else:
		failed("delete", "Failed: %s. %s" % [result_text(ret), PORTAL_HINT])
