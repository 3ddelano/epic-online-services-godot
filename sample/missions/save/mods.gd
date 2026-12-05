extends Mission

const EGS_HINT := "Mods are managed by the Epic Games Store, so this only works for a game published there and launched from the Epic Games Launcher."

var _installed: DataTable
var _available: DataTable


func lead() -> String:
	return "If your game is on the Epic Games Store, players can install mods from it. The Mods interface lets the game list, install, update and remove them. Outside the store these calls fail, and this mission shows what they return."


func how_it_works() -> String:
	return "Mods are store items that belong to your game. The game asks the Epic Games Launcher to work with them: [b]enumerate_mods[/b] loads either the installed mods or every mod available to this player, and [b]copy_mod_info[/b] reads the list from the cache. [b]install_mod[/b], [b]update_mod[/b] and [b]uninstall_mod[/b] take one entry from that list.\n\nEvery call acts for the player's Epic account, so a device ID sign-in cannot use them."


func docs() -> Array:
	return [["Mods interface", "https://dev.epicgames.com/docs/epic-games-store/services/mods"]]


func build() -> void:
	var installed := add_step("installed", "List installed mods", "Ask the launcher which mods this player has installed.", "list")
	_installed = table(["Mod", "Version"], "No installed mods.")
	installed.add_body(_installed)
	installed.add_action("List installed", _list_installed, true)
	installed.repeatable = true

	var available := add_step("available", "List available mods", "Ask which mods this player could install.", "list")
	_available = table(["Mod", "Version"], "No mods available.")
	available.add_body(_available)
	available.add_action("List available", _list_available, true)
	available.repeatable = true


func on_start() -> void:
	if HPlatform.is_ready() and not HPlatform.is_interface_available("Mods"):
		var reason := "Skipped: HPlatform.is_interface_available(\"Mods\") is false. The SDK has no Mods interface on %s, because mods come from the Epic Games Launcher, which runs on Windows and macOS. The code still shows how it works." % OS.get_name()
		for id in ["installed", "available"]:
			step(id).repeatable = false
			skip(id, reason)


func _list_installed() -> void:
	await _list("installed", EOS.Mods.ModEnumerationType.Installed, _installed)


func _list_available() -> void:
	await _list("available", EOS.Mods.ModEnumerationType.AllAvailable, _available)


func _list(step_id: String, type: EOS.Mods.ModEnumerationType, target: DataTable) -> void:
	if not HAuth.has_epic_account():
		failed(step_id, "This player has no Epic account. Sign in with Dev Auth, Account Portal or Persistent Auth. %s" % EGS_HINT)
		return
	#region list
	var opts := EOS.Mods.EnumerateModsOptions.new()
	opts.type = type
	var ret: Dictionary = await track(EOS.Mods.ModsInterface.enumerate_mods(opts), "enumerate_mods").completed
	#endregion
	if not ok(ret):
		failed(step_id, "Failed: %s. %s" % [result_text(ret), EGS_HINT])
		return
	#region list
	var copy_opts := EOS.Mods.CopyModInfoOptions.new()
	copy_opts.type = type
	var info := EOS.Mods.ModsInterface.copy_mod_info(copy_opts)
	#endregion
	target.clear()
	var mods: Array = info.get("enumerated_mods", {}).get("mods", []) if info.get("enumerated_mods") is Dictionary else []
	for m in mods:
		target.add_row([m.title, m.version])
	done(step_id, "%d mod%s." % [mods.size(), "" if mods.size() == 1 else "s"])
