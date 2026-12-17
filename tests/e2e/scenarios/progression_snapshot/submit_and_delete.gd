extends "../../scenario.gd"

const TITLE := "A player with an Epic account builds a progression snapshot, submits it and deletes it"
const PLAYERS := {"player": "epic"}
const COVERS := ["EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot"]
const NOT_SET_UP: Array[EOS.Result] = [EOS.Result.NotFound, EOS.Result.NotConfigured, EOS.Result.AccessDenied, EOS.Result.MissingPermissions, EOS.Result.Disabled, EOS.Result.MissingFeature]


func player() -> void:
	when("the player begins a snapshot and adds two values")
	var begin: Dictionary = EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot(EOS.ProgressionSnapshot.BeginSnapshotOptions.new())
	if not then_equal("begin_snapshot returns Success", EOS.result_str(begin), "Success"):
		return
	var snapshot_id: int = begin.snapshot_id
	var end_opts := EOS.ProgressionSnapshot.EndSnapshotOptions.new()
	end_opts.snapshot_id = snapshot_id
	cleanup("the player ends the snapshot", func() -> bool:
		EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(end_opts)
		return true)
	then("it returns a snapshot id", snapshot_id > 0)
	var add := EOS.ProgressionSnapshot.AddProgressionOptions.new()
	add.snapshot_id = snapshot_id
	add.key = "level"
	add.value = "3"
	then_equal("add_progression returns Success for the first", EOS.result_str(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(add)), "Success")
	add.key = "run"
	add.value = run_id
	then_equal("add_progression returns Success for the second", EOS.result_str(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(add)), "Success")

	when("the game adds a value to a snapshot that does not exist")
	add.snapshot_id = snapshot_id + 1000
	then("add_progression fails", EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(add) != EOS.Result.Success)

	when("the player submits the snapshot")
	var submit_opts := EOS.ProgressionSnapshot.SubmitSnapshotOptions.new()
	submit_opts.snapshot_id = snapshot_id
	var submit: Dictionary = await EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot(submit_opts).completed
	var is_set_up: bool = not submit.result_code in NOT_SET_UP
	if is_set_up:
		then_equal("submit_snapshot completes with Success", EOS.result_str(submit), "Success")
		then_equal("the result names the snapshot", submit.get("snapshot_id"), snapshot_id)

	when("the player ends the snapshot")
	then_equal("end_snapshot returns Success", EOS.result_str(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(end_opts)), "Success")
	then_equal("ending it twice returns NotFound", EOS.result_str(EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(end_opts)), "NotFound")

	when("the player deletes its stored snapshot")
	var deleted: Dictionary = await EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot(EOS.ProgressionSnapshot.DeleteSnapshotOptions.new()).completed
	if is_set_up:
		then_equal("delete_snapshot completes with Success", EOS.result_str(deleted), "Success")
	else:
		skip(NEEDS_PORTAL_SETUP, "submit_snapshot returned %s; progression snapshots are for products that offer account merging, set up with Epic" % EOS.result_str(submit))
