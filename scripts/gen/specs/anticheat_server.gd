class ProtectMessageOptions extends BaseClass:
	func _init():
		super._init("ProtectMessageOptions")

	var client_handle: String
	var data: PackedByteArray
	var out_buffer_size_bytes: int

class UnprotectMessageOptions extends BaseClass:
	func _init():
		super._init("UnprotectMessageOptions")

	var client_handle: String
	var data: PackedByteArray
	var out_buffer_size_bytes: int

class LogEventOptions extends BaseClass:
	func _init():
		super._init("LogEventOptions")

	var client_handle: String
	var event_id: int
	## Array of int, String, Vector3, float or Quaternion values
	var params: Array

class AntiCheatServerInterface:
	static func protect_message(options: ProtectMessageOptions) -> Dictionary:
		return IEOS.anticheat_server_interface_protect_message(options)

	static func unprotect_message(options: UnprotectMessageOptions) -> Dictionary:
		return IEOS.anticheat_server_interface_unprotect_message(options)

	static func log_event(options: LogEventOptions) -> EOS.Result:
		return IEOS.anticheat_server_interface_log_event(options)
