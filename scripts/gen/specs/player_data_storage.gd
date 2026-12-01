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
	## Starts reading the file and returns its [EOSGFileTransferRequest]. The request emits [signal EOSGFileTransferRequest.read_file_data] for each chunk, [signal EOSGFileTransferRequest.file_transfer_progress], and [signal EOSGFileTransferRequest.completed] once with the result, each with the same Dictionary as the matching [IEOS] signal.
	## They are emitted after this call returns, so signals connected to the returned request see the whole transfer. A request the SDK rejects up front, such as one with an invalid filename, still emits [signal EOSGFileTransferRequest.completed] with the error.
	static func read_file(options: ReadFileOptions) -> Variant:
		return IEOS.playerdatastorage_interface_read_file(options)

	## Starts writing the file and returns its [EOSGFileTransferRequest]. The request emits [signal EOSGFileTransferRequest.write_file_data] for each chunk, [signal EOSGFileTransferRequest.file_transfer_progress], and [signal EOSGFileTransferRequest.completed] once with the result, each with the same Dictionary as the matching [IEOS] signal.
	## They are emitted after this call returns, so signals connected to the returned request see the whole transfer. A request the SDK rejects up front, such as one with an invalid filename, still emits [signal EOSGFileTransferRequest.completed] with the error.
	static func write_file(options: WriteFileOptions) -> Variant:
		return IEOS.playerdatastorage_interface_write_file(options)
