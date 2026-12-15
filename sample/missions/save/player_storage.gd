extends Mission

var _filename: LineEdit
var _contents: LineEdit
var _files: DataTable
var _progress: ProgressBar


func lead() -> String:
	return "Player Data Storage keeps small files per player in the cloud, so a save follows them to another machine. You write a file, list it, read it back and delete it."


func how_it_works() -> String:
	return "Each player gets a private folder. Files are written and read in chunks: the plugin's [b]write_file[/b] takes the whole buffer and returns a transfer request that reports progress, and [b]read_file[/b] hands you the data piece by piece through its [b]read_file_data[/b] signal. The request completes when the transfer is done.\n\nListing works like the rest of EOS: [b]query_file_list[/b] fetches the file names and sizes into a cache, then [b]copy_file_metadata_at_index[/b] reads each one. After a read or check of a missing file the cache keeps an empty entry for that name, with no [b]md5_hash[/b]; skip those. EOS also caches file contents locally; [b]delete_cache[/b] clears that copy, not the cloud file.\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HStorage[/b] autoload does each step in one call: [b]HStorage.save_async[/b] stores any value, [b]load_async[/b] reads it back, and [b]list_async[/b] and [b]delete_async[/b] manage the files."


func docs() -> Array:
	return [["Player Data Storage interface", "https://dev.epicgames.com/docs/game-services/player-data-storage"]]


func build() -> void:
	var write := add_step("write", "Save a file", "Write some text to a file in this player's cloud storage.")
	_filename = text_input("File name", "playground.txt")
	_contents = text_input("Contents", "Checkpoint 3, 120 gold")
	write.add_body(row([field("File name", _filename), field("Contents", _contents)]))
	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.custom_minimum_size.y = 6
	_progress.visible = false
	write.add_body(_progress)
	write.add_action("Write", _write, true)
	write.repeatable = true

	var list := add_step("list", "List your files", "See every file stored for this player.")
	_files = table(["File", "Size", "Modified"], "No files stored for this player.")
	list.add_body(_files)
	list.add_action("List files", _list, true)
	list.repeatable = true

	var read := add_step("read", "Read it back", "Download the file and check the contents match.")
	read.add_action("Read", _read, true)
	read.repeatable = true

	var delete := add_step("delete", "Delete it", "Remove the file from the cloud.")
	delete.add_action("Delete", _delete, true)


func _name() -> String:
	return _filename.text.strip_edges()


func _write() -> void:
	var filename := _name()
	if filename == "":
		failed("write", "Enter a file name.")
		return
	var text := _contents.text
	_progress.value = 0
	_progress.visible = true
	#region write
	var opts := EOS.PlayerDataStorage.WriteFileOptions.new()
	opts.filename = filename
	opts.data = text.to_utf8_buffer()
	var request := EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(opts)
	request.file_transfer_progress.connect(_on_progress)
	var ret: Dictionary = await track(request, "write_file").completed
	#endregion
	_progress.visible = false
	if ok(ret):
		done("write", "Wrote %s (%d bytes)." % [filename, opts.data.size()])
	else:
		failed("write", ret)


func _on_progress(data: Dictionary) -> void:
	var total := float(data.get("total_file_size_bytes", 0))
	if total > 0.0:
		_progress.value = 100.0 * float(data.get("bytes_transferred", 0)) / total


func _list() -> void:
	#region list
	var ret: Dictionary = await track(EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file_list(EOS.PlayerDataStorage.QueryFileListOptions.new()), "query_file_list").completed
	var count_ret := EOS.PlayerDataStorage.PlayerDataStorageInterface.get_file_metadata_count(EOS.PlayerDataStorage.GetFileMetadataCountOptions.new())
	var files := []
	for i in count_ret.get("file_metadata_count", 0):
		var copy_opts := EOS.PlayerDataStorage.CopyFileMetadataAtIndexOptions.new()
		copy_opts.index = i
		var copy_ret := EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_at_index(copy_opts)
		if EOS.is_success(copy_ret) and copy_ret.metadata.md5_hash != "":
			files.append(copy_ret.metadata)
	#endregion
	if not ok(ret):
		failed("list", ret)
		return
	_files.clear()
	for f in files:
		var modified := "Unknown"
		if int(f.get("last_modified_time", -1)) >= 0:
			modified = utc_time(f.last_modified_time)
		_files.add_row([f.filename, "%d B" % f.unencrypted_data_size_bytes, modified])
	done("list", "%d file%s stored." % [files.size(), "" if files.size() == 1 else "s"])


func _read() -> void:
	var filename := _name()
	var received := PackedByteArray()
	#region read
	var opts := EOS.PlayerDataStorage.ReadFileOptions.new()
	opts.filename = filename
	var request := EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(opts)
	request.read_file_data.connect(func(data: Dictionary): received.append_array(data.data_chunk))
	var ret: Dictionary = await track(request, "read_file").completed
	var text := received.get_string_from_utf8()
	#endregion
	if ok(ret):
		done("read", "Read %d bytes: “%s”" % [received.size(), text])
	elif ret.result_code == EOS.Result.NotFound:
		failed("read", "%s is not stored. Write it first." % filename)
	else:
		failed("read", ret)


func _delete() -> void:
	var filename := _name()
	#region delete
	var opts := EOS.PlayerDataStorage.DeleteFileOptions.new()
	opts.filename = filename
	var ret: Dictionary = await track(EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file(opts), "delete_file").completed
	#endregion
	if ok(ret):
		done("delete", "Deleted %s." % filename)
		_list()
	else:
		failed("delete", ret)
