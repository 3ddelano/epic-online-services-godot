extends "../../scenario.gd"

const TITLE := "A game writes and reads a cloud file through the low-level transfer requests, with progress, chunks and a cancel"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file", "EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file", "EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file", "EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_by_filename", "EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file", "HStorage.exists_async"]
const SIZE := 300000
const CHUNK := 20000

var _events := {"progress": [], "chunks": 0, "received": PackedByteArray(), "cancel_result": -1}
var _cancel_on_progress: EOSGFileTransferRequest = null


func player() -> void:
	var file_name: String = tag + "-transfer.bin"
	var cancelled_name: String = tag + "-cancelled.bin"
	cleanup("the player deletes the files", func() -> bool: return await _delete([file_name, cancelled_name]))
	var data := PackedByteArray()
	data.resize(SIZE)
	for index: int in range(0, SIZE, 13):
		data[index] = index % 256

	when("the game writes 300000 bytes in chunks of 20000 with write_file")
	var write_opts := EOS.PlayerDataStorage.WriteFileOptions.new()
	write_opts.filename = file_name
	write_opts.chunk_length_bytes = CHUNK
	write_opts.data = data
	var write: EOSGFileTransferRequest = EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(write_opts)
	write.file_transfer_progress.connect(_on_progress)
	write.write_file_data.connect(_on_write_chunk)
	then("the request is not done yet", not write.is_done())
	var write_ret: Dictionary = await write.completed
	if not then_equal("the request completes with Success", EOS.result_str(write_ret), "Success"):
		return
	then("is_done is true and get_result returns the same result", write.is_done() and write.get_result().get("result_code") == EOS.Result.Success)
	then_equal("write_file_data was emitted once per chunk", _events.chunks, SIZE / CHUNK)
	then("file_transfer_progress reported growing byte counts up to the total", _progress_grew(), str(_events.progress.size()))

	when("the game reads it back in chunks of 20000 with read_file")
	_events.progress.clear()
	_events.chunks = 0
	var read_opts := EOS.PlayerDataStorage.ReadFileOptions.new()
	read_opts.filename = file_name
	read_opts.read_chunk_length_bytes = CHUNK
	var read: EOSGFileTransferRequest = EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(read_opts)
	read.file_transfer_progress.connect(_on_progress)
	read.read_file_data.connect(_on_read_chunk)
	var read_ret: Dictionary = await read.completed
	then_equal("the request completes with Success", EOS.result_str(read_ret), "Success")
	then("read_file_data delivered the same bytes over several chunks", _events.received == data and _events.chunks >= SIZE / CHUNK, "%d chunks, %d bytes" % [_events.chunks, _events.received.size()])
	then("file_transfer_progress ended at the total", not _events.progress.is_empty() and _events.progress.back()[0] == _events.progress.back()[1], str(_events.progress.size()))

	when("the game reads the file's metadata from the cache")
	var copy_opts := EOS.PlayerDataStorage.CopyFileMetadataByFilenameOptions.new()
	copy_opts.filename = file_name
	var copy_ret: Dictionary = EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_by_filename(copy_opts)
	then("copy_file_metadata_by_filename returns the size written", EOS.is_success(copy_ret) and copy_ret.metadata.unencrypted_data_size_bytes == SIZE, EOS.result_str(copy_ret))

	when("the game starts another write and cancels it at the first progress report")
	_events.progress.clear()
	write_opts.filename = cancelled_name
	write_opts.chunk_length_bytes = 4096
	var cancelled: EOSGFileTransferRequest = EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(write_opts)
	_cancel_on_progress = cancelled
	cancelled.file_transfer_progress.connect(_on_progress)
	var cancelled_ret: Dictionary = await cancelled.completed
	_cancel_on_progress = null
	then_equal("cancel_request returned Success", _events.cancel_result, EOS.Result.Success)
	then_equal("the request completes with Canceled", EOS.result_str(cancelled_ret), "Canceled")
	then("a failed result has only what the request sent besides the result code", not cancelled_ret.has("metadata"))
	then_quiet("the cancelled file was not stored", not await HStorage.exists_async(cancelled_name), HStorage, EOS.Result.Success)
	then_equal("cancelling a finished request returns an error, not Success", cancelled.cancel_request() != EOS.Result.Success, true)

	when("the game reads a file that does not exist with read_file")
	read_opts.filename = tag + "-missing.bin"
	var missing_ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(read_opts).completed
	then_equal("the request completes with NotFound", EOS.result_str(missing_ret), "NotFound")


func _on_progress(data: Dictionary) -> void:
	_events.progress.append([data.bytes_transferred, data.total_file_size_bytes])
	if _cancel_on_progress != null and _events.cancel_result == -1:
		_events.cancel_result = _cancel_on_progress.cancel_request()


func _on_write_chunk(_data: Dictionary) -> void:
	_events.chunks += 1


func _on_read_chunk(data: Dictionary) -> void:
	_events.chunks += 1
	_events.received.append_array(data.data_chunk)


func _progress_grew() -> bool:
	var last := -1
	for entry: Array in _events.progress:
		if entry[0] < last or entry[0] > entry[1]:
			return false
		last = entry[0]
	return _events.progress.size() > 1 and _events.progress.back()[0] == _events.progress.back()[1]


func _delete(file_names: Array[String]) -> bool:
	var ok := HAuth.is_logged_in()
	for file_name: String in file_names:
		var opts := EOS.PlayerDataStorage.DeleteFileOptions.new()
		opts.filename = file_name
		var ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file(opts).completed
		ok = ok and EOS.is_success(ret)
	return ok
