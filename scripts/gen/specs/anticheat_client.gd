class GetSystemRequirementStatusOptions extends BaseClass:
	func _init():
		super._init("GetSystemRequirementStatusOptions")

	var client_system_config: AntiCheatCommonClientSystemConfig

class GetPersistentSettingOptions extends BaseClass:
	func _init():
		super._init("GetPersistentSettingOptions")

	var setting: PersistentSetting

class AntiCheatClientInterface:
	## False when the game was not started through the anti-cheat bootstrapper.
	static func is_available() -> bool:
		return IEOS.anticheat_client_interface_is_available()

	## Returns [code]result_code[/code], [code]requirement_status[/code] ([enum SystemRequirementStatus]) and [code]reason[/code]. Ask for one [enum AntiCheatCommonClientSystemConfig] flag at a time.
	static func get_system_requirement_status(options: GetSystemRequirementStatusOptions) -> Dictionary:
		return IEOS.anticheat_client_interface_get_system_requirement_status(options)

	## Returns [code]result_code[/code], [code]value[/code] (bool, int or String) and [code]is_default_value[/code].
	static func get_persistent_setting(options: GetPersistentSettingOptions) -> Dictionary:
		return IEOS.anticheat_client_interface_get_persistent_setting(options)
