extends "../../walk.gd"

const TITLE: String = "Snapshot progress: a snapshot is begun, filled, submitted and freed, and the page says so when the deployment has no progression snapshots"
const MISSION: String = "progression_snapshot"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot", "EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot"]
const PORTAL_HINT: String = "must be enabled for this deployment in the Developer Portal"


func player() -> void:
	when("the player opens Snapshot progress")
	if not await open_mission(MISSION):
		return
	then("a banner says the feature needs portal setup", "must be set up for your deployment in the Epic Developer Portal" in banner_text(), banner_text())

	when("the player presses Begin")
	if not await press("begin", "Begin"):
		return
	await then_step_done("the step says a snapshot is open", "begin", 5.0)

	when("the player clears the key and presses Add")
	if not await fill("add", "Key", "") or not await press("add", "Add"):
		return
	await then_step_failed("the step asks for a key", "add", "Enter a key", 5.0)

	when("the player adds level 12 and gold 120")
	if not await fill("add", "Key", "level") or not await fill("add", "Value", "12") or not await press("add", "Add"):
		return
	await then_step_done("the step counts one pair", "add", 5.0)
	then_step_says("one pair", "add", "1 pair in the snapshot")
	if not await fill("add", "Key", "gold") or not await fill("add", "Value", "120") or not await press("add", "Add"):
		return
	await then_eventually("the step counts two pairs", func() -> bool: return "2 pairs in the snapshot" in step_detail("add"), 5.0, step_detail("add"))
	then("the table lists both", table_rows("add") == 2 and "level | 12" in table_text("add") and "gold | 120" in table_text("add"), table_text("add"))

	when("the player presses Submit")
	if not await press("submit", "Submit"):
		return
	var submitted: int = await settled("submit")
	if submitted < 0:
		return
	if submitted == STEP_DONE:
		then_step_says("the step says the snapshot was uploaded", "submit", "Snapshot uploaded")
	else:
		then_step_says("the step says the submit failed and that snapshots must be enabled in the Developer Portal", "submit", PORTAL_HINT)
		then_step_says("it says the local snapshot can still be freed", "submit", "You can still free the local snapshot below")

	when("the player presses End")
	if not await press("end", "End"):
		return
	await then_step_done("the step says the local snapshot is freed", "end", 5.0)
	then_step_says("the first step says the snapshot is freed now", "begin", "It is freed now")
	if submitted != STEP_DONE:
		then_equal("the submit step turns from failed to skipped", step_state("submit"), STEP_SKIPPED)
		then_step_says("it keeps the reason", "submit", "Not uploaded")

	when("the player presses Delete")
	if not await press("delete", "Delete"):
		return
	var deleted: int = await settled("delete")
	if deleted == STEP_DONE:
		then_step_says("the step says the stored progression is deleted", "delete", "Stored progression deleted")
		await then_complete()
	elif deleted == STEP_FAILED:
		then_step_says("the step says the delete failed and that snapshots must be enabled in the Developer Portal", "delete", PORTAL_HINT)
