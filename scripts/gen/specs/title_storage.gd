class ReadFileOptions extends BaseClass:
	func _init():
		super._init("ReadFileOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var filename: String
	var read_chunk_length_bytes = 4096

	var client_data = null

class TitleStorageInterface:
	static func read_file(options: ReadFileOptions) -> Variant:
		return IEOS.titlestorage_interface_read_file(options)
