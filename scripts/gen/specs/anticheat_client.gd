class AntiCheatClientInterface:
	## False when the game was not started through the anti-cheat bootstrapper.
	static func is_available() -> bool:
		return IEOS.anticheat_client_interface_is_available()
