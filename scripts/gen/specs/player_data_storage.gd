class ReadFileOptions extends BaseClass:
	func _init():
		super._init("ReadFileOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var filename: String
	var read_chunk_length_bytes = 4096

	var client_data = null

class WriteFileOptions extends BaseClass:
	func _init():
		super._init("WriteFileOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var filename: String

	var data: PackedByteArray
	var chunk_length_bytes = 4096

	var client_data = null
	var written_buffer_length_bytes = 0

class PlayerDataStorageInterface:
	static func read_file(options: ReadFileOptions) -> Variant:
		return IEOS.playerdatastorage_interface_read_file(options)

	static func write_file(options: WriteFileOptions) -> Variant:
		return IEOS.playerdatastorage_interface_write_file(options)
