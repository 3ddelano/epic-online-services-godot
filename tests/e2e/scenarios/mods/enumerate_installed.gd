extends "../../scenario.gd"

const TITLE := "A player with an Epic account lists the mods installed for the game"
const PLAYERS := {"player": "epic"}
const PLATFORMS := ["windows", "macos"]
const COVERS := ["HPlatform.is_interface_available", "EOS.Mods.ModsInterface.enumerate_mods", "EOS.Mods.ModsInterface.copy_mod_info"]


func player() -> void:
	given("the platform has the Mods interface")
	if not HPlatform.is_interface_available("Mods"):
		skip(NEEDS_PORTAL_SETUP, "the SDK gave no Mods interface; mods need the game to be started by the Epic Games Launcher")
		return

	when("the player lists the installed mods")
	var opts := EOS.Mods.EnumerateModsOptions.new()
	opts.type = EOS.Mods.ModEnumerationType.Installed
	var ret: Dictionary = await EOS.Mods.ModsInterface.enumerate_mods(opts).completed
	if not EOS.is_success(ret):
		skip(NEEDS_PORTAL_SETUP, "enumerate_mods returned %s; mods need a product with mods enabled, started by the Epic Games Launcher" % EOS.result_str(ret))
		return
	var copy_opts := EOS.Mods.CopyModInfoOptions.new()
	copy_opts.type = EOS.Mods.ModEnumerationType.Installed
	var info: Dictionary = EOS.Mods.ModsInterface.copy_mod_info(copy_opts)
	then_equal("copy_mod_info returns Success", EOS.result_str(info), "Success")
