extends "../../walk.gd"

const TITLE: String = "Install a mod: the page says the SDK has no Mods interface here, or that listing mods needs an Epic account and the Epic Games Store"
const MISSION: String = "mods"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HPlatform.is_interface_available", "EOS.Mods.ModsInterface.enumerate_mods"]


func player() -> void:
	when("the player opens Install a mod")
	if not await open_mission(MISSION):
		return
	then("a banner says mods come from the Epic Games Store", "Mods are installed through the Epic Games Store" in banner_text(), banner_text())
	if not HPlatform.is_interface_available("Mods"):
		then_equal("both steps are skipped, since the SDK has no Mods interface on this platform", [step_state("installed"), step_state("available")], [STEP_SKIPPED, STEP_SKIPPED])
		then_step_says("the step names the check and the platform", "installed", "HPlatform.is_interface_available(\"Mods\") is false. The SDK has no Mods interface on %s" % OS.get_name())
		_begin("then", "the page says nothing ran here instead of Mission complete")
		await wait_until(func() -> bool: return complete_title() != "", CONTROL_LIMIT_S)
		check(complete_title() == "Nothing ran here", complete_title())
		return

	when("the player presses List installed without an Epic account")
	if not await press("installed", "List installed"):
		return
	await then_step_failed("the step says the player has no Epic account and that mods need the Epic Games Store", "installed", "This player has no Epic account", 10.0)
	then_step_says("it names the store", "installed", "Mods are managed by the Epic Games Store")
