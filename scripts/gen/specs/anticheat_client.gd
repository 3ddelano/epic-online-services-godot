class AddExternalIntegrityCatalogOptions extends BaseClass:
	func _init():
		super._init("AddExternalIntegrityCatalogOptions")

	var path_to_bin_file: String

class GetModuleBuildIdOptions extends BaseClass:
	func _init():
		super._init("GetModuleBuildIdOptions")

class ProtectMessageOptions extends BaseClass:
	func _init():
		super._init("ProtectMessageOptions")

	var data: PackedByteArray
	var out_buffer_size_bytes: int

class UnprotectMessageOptions extends BaseClass:
	func _init():
		super._init("UnprotectMessageOptions")

	var data: PackedByteArray
	var out_buffer_size_bytes: int

class AntiCheatClientInterface:
	## False when the game was not started through the anti-cheat bootstrapper.
	static func is_available() -> bool:
		return IEOS.anticheat_client_interface_is_available()

	static func add_external_integrity_catalog(options: AddExternalIntegrityCatalogOptions) -> EOS.Result:
		return IEOS.anticheat_client_interface_add_external_integrity_catalog(options)

	static func get_module_build_id(options: GetModuleBuildIdOptions) -> int:
		return IEOS.anticheat_client_interface_get_module_build_id(options)

	static func protect_message(options: ProtectMessageOptions) -> Dictionary:
		return IEOS.anticheat_client_interface_protect_message(options)

	static func unprotect_message(options: UnprotectMessageOptions) -> Dictionary:
		return IEOS.anticheat_client_interface_unprotect_message(options)
