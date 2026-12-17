extends "../../walk.gd"

const TITLE: String = "Download game files: no tag is refused, then the files with a tag are listed and one is downloaded, or the page says where to upload them"
const MISSION: String = "title_storage"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.TitleStorage.TitleStorageInterface.query_file_list", "EOS.TitleStorage.TitleStorageInterface.read_file"]
const PORTAL_HINT: String = "Title Storage files are uploaded in the Developer Portal"


func player() -> void:
	var title_tag: String = setting("title_tag", "e2e")
	when("the player opens Download game files and presses List files without a tag")
	if not await open_mission(MISSION) or not await press("list", "List files"):
		return
	await then_step_failed("the step asks for a tag and says where the files come from", "list", "Enter at least one tag", 5.0)

	when("the player types a tag and presses List files")
	if not await fill("list", "Tags", title_tag) or not await press("list", "List files"):
		return
	var listed: int = await settled("list")
	if listed < 0:
		return
	if listed == STEP_FAILED:
		then_step_says("the step says no file has the tag, or that the call failed, and that files are uploaded in the Developer Portal", "list", PORTAL_HINT)
		then_equal("the table stays empty", table_rows("list"), 0)
		then_equal("the download step stays closed", step_state("read"), STEP_TODO)
		return
	then_step_says("the step counts the files with the tag", "list", "tagged %s." % title_tag)
	var picker: OptionButton = control("read", "File")
	then("the table and the picker list the same files", table_rows("list") > 0 and picker.item_count == table_rows("list"), "%d rows, %d items" % [table_rows("list"), picker.item_count])

	when("the player presses Read")
	if not await press("read", "Read"):
		return
	await then_step_done("the step shows the downloaded file", "read", 60.0)
	then_step_says("it names the file", "read", "Downloaded %s, " % picker.get_item_text(picker.selected))
	await then_complete()
