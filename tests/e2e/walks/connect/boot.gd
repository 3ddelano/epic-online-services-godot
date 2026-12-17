extends "../../walk.gd"

const TITLE: String = "Boot the SDK: the platform is up, the SDK version is read and the log level changes"
const MISSION: String = "boot"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["EOS.Version.VersionInterface.get_version", "EOS.Logging.LoggingInterface.set_log_level"]
const SIGN_IN: bool = false


func player() -> void:
	when("the player opens Boot the SDK")
	if not await open_mission(MISSION):
		return
	await then_step_done("the first step says the platform was created at startup", "platform", 5.0)

	when("the player presses Get version")
	if not await press("version", "Get version"):
		return
	await then_step_done("the step shows the SDK version", "version", 5.0)
	then_step_says("the version starts with EOS SDK", "version", "EOS SDK ")

	when("the player picks the Verbose log level and presses Apply")
	if not await choose("logs", "Log level for all categories", "Verbose") or not await press("logs", "Apply"):
		return
	await then_step_done("the step says the SDK logs at Verbose", "logs", 5.0)
	then_step_says("the step names the level", "logs", "Logging at Verbose")
	await then_complete()

	when("the player presses Start over")
	if not await start_over():
		return
	then_equal("the version step is open again", step_state("version"), STEP_ACTIVE)
	then_equal("the platform step is still done", step_state("platform"), STEP_DONE)
