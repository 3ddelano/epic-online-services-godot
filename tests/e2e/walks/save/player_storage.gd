extends "../../walk.gd"

const TITLE: String = "Save to the cloud: an empty file name is refused, then a file is written, listed, read back and deleted"
const MISSION: String = "player_storage"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file", "EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file_list", "EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file", "EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file"]


func player() -> void:
	var file_name: String = "%s-walk.txt" % tag
	var contents: String = "Checkpoint 4 of %s" % tag
	when("the player opens Save to the cloud, clears the file name and presses Write")
	if not await open_mission(MISSION) or not await fill("write", "File name", "") or not await press("write", "Write"):
		return
	await then_step_failed("the step asks for a file name", "write", "Enter a file name", 5.0)

	when("the player types a file name of this run and some text and presses Write")
	cleanup("the player deletes the file if it is still there", func() -> bool: return not HAuth.is_logged_in() or not await HStorage.exists_async(file_name) or await HStorage.delete_async(file_name))
	if not await fill("write", "File name", file_name) or not await fill("write", "Contents", contents) or not await press("write", "Write"):
		return
	await then_step_done("the step says the file was written", "write", 60.0)
	then_step_says("it names the file and its size", "write", "Wrote %s (%d bytes)." % [file_name, contents.to_utf8_buffer().size()])

	when("the player presses List files")
	if not await press("list", "List files"):
		return
	await then_step_done("the step counts the files", "list")
	then("the table lists the file with its size", ("%s | %d B" % [file_name, contents.to_utf8_buffer().size()]).to_lower() in table_text("list").to_lower(), table_text("list"))

	when("the player presses Read")
	if not await press("read", "Read"):
		return
	await then_step_done("the step shows what was read", "read", 60.0)
	then_step_says("the text is the one that was written", "read", contents)

	when("the player presses Delete")
	if not await press("delete", "Delete"):
		return
	await then_step_done("the step says the file is deleted", "delete")
	await then_eventually("the table no longer lists the file", func() -> bool: return not file_name.to_lower() in table_text("list").to_lower(), 20.0)
	await then_complete()
