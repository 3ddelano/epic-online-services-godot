extends "../../scenario.gd"

const TITLE := "A game asks which EOS interfaces this platform provides, including mods and anti-cheat"
const PLAYERS := {"player": "device"}
const COVERS := ["HPlatform.is_interface_available", "HPlatform.is_anticheat_client_available", "EOS.Platform.PlatformInterface.get_interface_availability"]
const EVERYWHERE: Array[String] = ["Auth", "Connect", "Lobby", "Sessions", "P2P", "Stats", "Achievements", "Leaderboards", "PlayerDataStorage", "TitleStorage", "Friends", "Presence", "UserInfo", "Ecom", "Metrics", "Reports", "Sanctions"]


func player() -> void:
	when("the game asks for the interfaces every platform has")
	var missing := PackedStringArray()
	for interface_name: String in EVERYWHERE:
		if not HPlatform.is_interface_available(interface_name) or HPlatform.last_result != EOS.Result.Success:
			missing.append(interface_name)
	then("is_interface_available returns true for each", missing.is_empty(), ", ".join(missing))

	when("the game asks for Mods")
	var has_mods: bool = HPlatform.is_interface_available("Mods")
	then_quiet("it is available only on Windows and macOS, and a missing interface is not a failure", has_mods == (OS.get_name() in ["Windows", "macOS"]), HPlatform, EOS.Result.Success)

	when("the game asks for the anti-cheat client, without the Easy Anti-Cheat bootstrapper")
	then_quiet("is_interface_available returns false without a failure", not HPlatform.is_interface_available("AntiCheatClient"), HPlatform, EOS.Result.Success)
	then("is_anticheat_client_available returns false", not HPlatform.is_anticheat_client_available())

	when("the game asks for a name that is not an interface")
	then_failed("is_interface_available fails", not HPlatform.is_interface_available("Lobbies"), HPlatform, "HPlatform.is_interface_available", EOS.Result.InvalidParameters)

	when("the game reads the whole availability table")
	var availability: Dictionary = EOS.Platform.PlatformInterface.get_interface_availability()
	then("it has a bool for every interface asked above", EVERYWHERE.all(func(interface_name: String) -> bool: return availability.get(interface_name) is bool), str(availability.keys()))
	then_equal("it agrees with is_interface_available for Mods", availability.get("Mods"), has_mods)
