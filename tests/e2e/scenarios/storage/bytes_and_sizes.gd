extends "../../scenario.gd"

const TITLE := "A player saves raw bytes, an empty file and a file of several chunks, with transfer progress"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_bytes_async", "HStorage.load_bytes_async", "HStorage.load_async", "HStorage.get_file_async", "HStorage.list_async", "HStorage.exists_async", "HStorage.delete_async", "HStorageFile.from_metadata"]
const LARGE_BYTES := 1000000


func player() -> void:
	var small_name: String = tag + "-small.bin"
	var empty_name: String = tag + "-empty.bin"
	var large_name: String = tag + "-large.bin"
	cleanup("the player deletes the files", func() -> bool: return await _delete([small_name, empty_name, large_name]))
	var progress: Array[Dictionary] = []
	HStorage.transfer_progressed.connect(func(file_name: String, transferred: int, total: int) -> void: progress.append({"file": file_name, "transferred": transferred, "total": total}))

	when("the player saves seven raw bytes")
	var small := PackedByteArray([1, 2, 3, 4, 5, 6, 7])
	then_done("save_bytes_async returns true", await HStorage.save_bytes_async(small_name, small), HStorage)
	then_equal("load_bytes_async returns the same bytes", await HStorage.load_bytes_async(small_name), small)
	var file: HStorageFile = await HStorage.get_file_async(small_name)
	if then("get_file_async returns the file", file != null, result_of(HStorage)):
		then_equal("its size is the number of bytes saved", file.size_bytes, 7)
		then("it has its name, an MD5 hash and a time of the last change", file.file_name.to_lower() == small_name.to_lower() and file.md5_hash.length() == 32 and file.last_modified_time > 0)

	when("the player loads those bytes as a value")
	forget_failures()
	then_failed("load_async returns null with PlayerDataStorageDataInvalid", await HStorage.load_async(small_name) == null, HStorage, "HStorage.load_async", EOS.Result.PlayerDataStorageDataInvalid)

	when("the player saves a text file that starts with #, which is also the first byte of a value type, and loads it as a value")
	if not then_done("save_bytes_async returns true", await HStorage.save_bytes_async(small_name, "# Notes\nNot a saved value.\n".to_utf8_buffer()), HStorage):
		return
	then_failed("load_async returns null with PlayerDataStorageDataInvalid", await HStorage.load_async(small_name) == null, HStorage, "HStorage.load_async", EOS.Result.PlayerDataStorageDataInvalid)

	when("the player saves a saved String with one byte broken in its text, and loads it as a value")
	var broken := var_to_bytes("a saved string")
	broken[8] = 0xFF
	if not then_done("save_bytes_async returns true", await HStorage.save_bytes_async(small_name, broken), HStorage):
		return
	then_failed("load_async returns null with PlayerDataStorageDataInvalid", await HStorage.load_async(small_name) == null, HStorage, "HStorage.load_async", EOS.Result.PlayerDataStorageDataInvalid)
	await sleep(0.3)
	then("load_async printed no engine error for any of the three files", not own_log().contains("ERROR:"))

	when("the player saves an empty file")
	then_done("save_bytes_async returns true", await HStorage.save_bytes_async(empty_name, PackedByteArray()), HStorage)
	then_done("the file exists", await HStorage.exists_async(empty_name), HStorage)
	then_quiet("load_bytes_async returns no bytes with Success", (await HStorage.load_bytes_async(empty_name)).is_empty(), HStorage, EOS.Result.Success)
	var listed: Array[HStorageFile] = (await HStorage.list_async()).filter(func(entry: HStorageFile) -> bool: return entry.file_name.to_lower() == empty_name.to_lower())
	then("list_async includes it with a size of 0", listed.size() == 1 and listed[0].size_bytes == 0, result_of(HStorage))
	then_failed("load_async returns null with PlayerDataStorageDataInvalid", await HStorage.load_async(empty_name) == null, HStorage, "HStorage.load_async", EOS.Result.PlayerDataStorageDataInvalid)

	when("the player saves a file of a million bytes")
	var large := PackedByteArray()
	large.resize(LARGE_BYTES)
	for index: int in range(0, LARGE_BYTES, 997):
		large[index] = index % 251
	progress.clear()
	if not then_done("save_bytes_async returns true", await HStorage.save_bytes_async(large_name, large), HStorage):
		return
	then("transfer_progressed was emitted several times for the file", progress.size() > 2 and progress.all(func(entry: Dictionary) -> bool: return str(entry.file).to_lower() == large_name.to_lower()), str(progress.size()))
	then("the bytes transferred never go down and end at the total, which is a little more than the data", _is_monotonic(progress) and progress.back().transferred == progress.back().total and progress.back().total > LARGE_BYTES and progress.back().total < LARGE_BYTES + 4096, str(progress.back()) if not progress.is_empty() else "")

	when("the player loads it with a chunk length of 100000 bytes")
	HStorage.chunk_length_bytes = 100000
	progress.clear()
	var loaded: PackedByteArray = await HStorage.load_bytes_async(large_name)
	HStorage.chunk_length_bytes = 64 * 1024
	then("load_bytes_async returns the same bytes", loaded == large, "%d bytes, %s" % [loaded.size(), result_of(HStorage)])
	then("transfer_progressed was emitted for the download too, ending at the total", _is_monotonic(progress) and progress.back().transferred == progress.back().total, str(progress.size()))
	var large_file: HStorageFile = await HStorage.get_file_async(large_name)
	then("get_file_async reports a million bytes", large_file != null and large_file.size_bytes == LARGE_BYTES)

	when("the game saves more than a file can hold")
	forget_failures()
	var too_large := PackedByteArray()
	too_large.resize(HStorage.MAX_FILE_SIZE_BYTES + 1)
	then_failed("save_bytes_async fails at once with PlayerDataStorageFileSizeTooLarge", not await HStorage.save_bytes_async(tag + "-too-large.bin", too_large), HStorage, "HStorage.save_bytes_async", EOS.Result.PlayerDataStorageFileSizeTooLarge)


func _is_monotonic(progress: Array[Dictionary]) -> bool:
	var last := 0
	for entry: Dictionary in progress:
		if int(entry.transferred) < last or int(entry.transferred) > int(entry.total):
			return false
		last = entry.transferred
	return not progress.is_empty()


func _delete(file_names: Array[String]) -> bool:
	var ok := HAuth.is_logged_in()
	for file_name: String in file_names:
		ok = ok and await HStorage.delete_async(file_name)
	return ok
