## Autoload for cloud saves: saves, loads, lists, copies and deletes the local player's files in Player Data Storage, and downloads Title Storage files.[br]
## It needs a platform created with an encryption key ([member HCredentials.encryption_key]). Without one the SDK provides no storage, and every call fails with [code]EOS.Result.NotConfigured[/code].
extends Node

#region Signals

## Emitted while a file is uploaded or downloaded by [method save_async], [method save_bytes_async], [method load_async], [method load_bytes_async] or [method load_title_file_async].[br]
## [param total_bytes] is the size of the file as stored, which includes EOS's file header, so it is a little larger than the data
signal transfer_progressed(file_name: String, bytes_transferred: int, total_bytes: int)

#endregion


#region Public vars

## Read-only. Result of the last call that talked to EOS. [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## Largest file [method save_bytes_async] can store: 200 MiB minus the 44 bytes EOS adds to each file. [method save_async] stores the [code]var_to_bytes()[/code] form of the value, which is a little bigger than the value. A bigger file fails at once with [code]EOS.Result.PlayerDataStorageFileSizeTooLarge[/code].
const MAX_FILE_SIZE_BYTES := 209715156

## Largest number of bytes sent or received per chunk. Files bigger than this are transferred in several chunks
var chunk_length_bytes: int = 64 * 1024

#endregion


#region Private vars

const _MAX_DEPTH := 64
const _VarBytes := preload("res://addons/epic-online-services-godot/var_bytes.gd")

var _log := HLog.logger("HStorage")

#endregion


#region Public methods

## Saves [param data] to the local player's cloud file [param file_name], replacing it if it exists. Returns [code]true[/code] when it worked.[br]
## [param data] is stored with [method @GlobalScope.var_to_bytes], so it can hold any built-in type (numbers, strings, vectors, arrays, dictionaries, packed arrays) but not objects: an [Object] anywhere in it, such as a value or key of a [Dictionary] or an element of an [Array], fails with [code]EOS.Result.InvalidParameters[/code] before anything is saved, and the log says where the object is. So does a value nested more than 64 levels deep. [method load_async] reads it back without allowing objects, so a file can never run code.
func save_async(file_name: String, data: Variant) -> bool:
	var operation := "HStorage.save_async"
	if not _is_configured(operation):
		return false
	var problem := _unsavable_part(data, "data", 0)
	var bytes := PackedByteArray()
	if problem.is_empty():
		bytes = var_to_bytes(data)
		if not _can_decode(bytes) or var_to_bytes(bytes_to_var(bytes)) != bytes:
			problem = "data holds a value that load_async() could not read back"
	if not problem.is_empty():
		_log.error("%s failed: %s" % [operation, problem])
		return HUtil._report_result(self, operation, EOS.Result.InvalidParameters, false)
	return HUtil._report_result(self, operation, await _write_async(file_name, bytes))


## Saves [param bytes] to the local player's cloud file [param file_name] as they are, replacing it if it exists. Returns [code]true[/code] when it worked
func save_bytes_async(file_name: String, bytes: PackedByteArray) -> bool:
	if not _is_configured("HStorage.save_bytes_async"):
		return false
	return HUtil._report_result(self, "HStorage.save_bytes_async", await _write_async(file_name, bytes))


## Loads a value saved with [method save_async] from the local player's cloud file [param file_name].[br]
## Returns [code]null[/code] on failure: [member last_result] is [code]EOS.Result.NotFound[/code] when the file does not exist and [code]EOS.Result.PlayerDataStorageDataInvalid[/code] when it does not hold a value saved with [method save_async]. Such a file is checked before it is decoded, so it doesn't print an engine error. A saved [code]null[/code] also returns [code]null[/code], with [member last_result] [code]EOS.Result.Success[/code].[br]
## A missing file is expected (the first time a game runs), so it does not emit [signal HPlatform.operation_failed] and is not logged as an error.[br]
## Objects are never decoded.[br]
## A second call for the same file while the first is still running fails with [code]EOS.Result.AlreadyPending[/code].
func load_async(file_name: String) -> Variant:
	var operation := "HStorage.load_async"
	if not _is_configured(operation):
		return null
	var ret: Dictionary = await _read_async(file_name)
	if not _report_read(operation, file_name, ret.result_code):
		return null
	var bytes: PackedByteArray = ret.bytes
	var value: Variant = null
	if _can_decode(bytes):
		value = bytes_to_var(bytes)
	if var_to_bytes(value) != bytes:
		HUtil._report_result(self, operation, EOS.Result.PlayerDataStorageDataInvalid)
		return null
	return value


## Loads the local player's cloud file [param file_name] as raw bytes. Returns an empty [PackedByteArray] on failure: [member last_result] is [code]EOS.Result.NotFound[/code] when the file does not exist.[br]
## A missing file is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error
func load_bytes_async(file_name: String) -> PackedByteArray:
	if not _is_configured("HStorage.load_bytes_async"):
		return PackedByteArray()
	var ret: Dictionary = await _read_async(file_name)
	if not _report_read("HStorage.load_bytes_async", file_name, ret.result_code):
		return PackedByteArray()
	return ret.bytes


## Returns the local player's cloud file [param file_name], or [code]null[/code] on failure. [member last_result] is [code]EOS.Result.NotFound[/code] when the file does not exist.[br]
## A missing file is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error
func get_file_async(file_name: String) -> HStorageFile:
	var operation := "HStorage.get_file_async"
	if not _is_configured(operation):
		return null
	if not _report_read(operation, file_name, await _query_file_async(file_name)):
		return null
	var copy_opts := EOS.PlayerDataStorage.CopyFileMetadataByFilenameOptions.new()
	copy_opts.filename = file_name
	var copy_ret := EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_by_filename(copy_opts)
	if not HUtil._report_result(self, operation, copy_ret.result_code):
		return null
	return HStorageFile.from_metadata(copy_ret.metadata)


## Returns whether the local player has a cloud file named [param file_name]. [member last_result] is [code]EOS.Result.Success[/code] when the check worked, whether or not the file exists
func exists_async(file_name: String) -> bool:
	if not _is_configured("HStorage.exists_async"):
		return false
	var result: EOS.Result = await _query_file_async(file_name)
	if result == EOS.Result.NotFound:
		last_result = EOS.Result.Success
		return false
	return HUtil._report_result(self, "HStorage.exists_async", result)


## Returns the local player's cloud files. The array is empty on failure; [member last_result] tells a failure from no files. A file whose details can't be read is skipped and logged.[br]
## Only stored files are listed. EOS keeps an empty entry for each missing file that [method exists_async], [method get_file_async], [method load_async] or [method load_bytes_async] asked for, and those are left out
func list_async() -> Array[HStorageFile]:
	var operation := "HStorage.list_async"
	var files: Array[HStorageFile] = []
	if not _is_configured(operation):
		return files
	var ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file_list(EOS.PlayerDataStorage.QueryFileListOptions.new()).completed
	if not HUtil._report_result(self, operation, ret.result_code):
		return files
	return _stored_files(EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_all_file_metadata(EOS.PlayerDataStorage.CopyAllFileMetadataOptions.new()))


## Copies the local player's cloud file [param source_file_name] to [param destination_file_name], replacing it if it exists. Returns [code]true[/code] when it worked.[br]
## The copy happens on the server, so it then asks EOS for the destination's details: EOS keeps the contents of files it has loaded or saved and would otherwise return the destination's old contents to the next [method load_async] or [method load_bytes_async]
func copy_async(source_file_name: String, destination_file_name: String) -> bool:
	if not _is_configured("HStorage.copy_async"):
		return false
	var opts := EOS.PlayerDataStorage.DuplicateFileOptions.new()
	opts.source_filename = source_file_name
	opts.destination_filename = destination_file_name
	var ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.duplicate_file(opts).completed
	if ret.result_code == EOS.Result.Success:
		var refresh_result: EOS.Result = await _query_file_async(destination_file_name)
		if refresh_result != EOS.Result.Success:
			_log.warn("Copied %s to %s, but its details could not be refreshed (%s), so a load may return its old contents" % [source_file_name, destination_file_name, EOS.result_str(refresh_result)])
	return HUtil._report_result(self, "HStorage.copy_async", ret.result_code)


## Deletes the local player's cloud file [param file_name]. Returns [code]true[/code] when it worked, including when the file did not exist
func delete_async(file_name: String) -> bool:
	if not _is_configured("HStorage.delete_async"):
		return false
	var opts := EOS.PlayerDataStorage.DeleteFileOptions.new()
	opts.filename = file_name
	var ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file(opts).completed
	return HUtil._report_result(self, "HStorage.delete_async", ret.result_code)


## Returns the Title Storage files that have any of [param tags]. Title Storage files are uploaded in the Developer Portal and every player can read them. The array is empty on failure; [member last_result] tells a failure from no files. A file whose details can't be read is skipped and logged.[br]
## EOS lists Title Storage files by tag only, so an empty [param tags] fails with [code]EOS.Result.InvalidParameters[/code]
func list_title_files_async(tags: PackedStringArray) -> Array[HStorageFile]:
	var operation := "HStorage.list_title_files_async"
	var files: Array[HStorageFile] = []
	if not _is_configured(operation, HUtil._NEEDS_PLATFORM):
		return files
	if tags.is_empty():
		HUtil._report_problem(self, operation, EOS.Result.InvalidParameters, "tags is empty. EOS lists Title Storage files by tag, so pass at least one")
		return files
	var opts := EOS.TitleStorage.QueryFileListOptions.new()
	opts.list_of_tags = tags
	var ret: Dictionary = await EOS.TitleStorage.TitleStorageInterface.query_file_list(opts).completed
	if not HUtil._report_result(self, operation, ret.result_code):
		return files
	for metadata: Dictionary in EOS.TitleStorage.TitleStorageInterface.copy_all_file_metadata(EOS.TitleStorage.CopyAllFileMetadataOptions.new()):
		files.append(HStorageFile.from_metadata(metadata))
	return files


## Downloads the Title Storage file [param file_name] as raw bytes. Returns an empty [PackedByteArray] on failure: [member last_result] is [code]EOS.Result.NotFound[/code] when the file does not exist.[br]
## A missing file is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error.[br]
## Use [method PackedByteArray.get_string_from_utf8] for a text file
func load_title_file_async(file_name: String) -> PackedByteArray:
	if not _is_configured("HStorage.load_title_file_async", HUtil._NEEDS_PLATFORM):
		return PackedByteArray()
	var opts := EOS.TitleStorage.ReadFileOptions.new()
	opts.filename = file_name
	opts.read_chunk_length_bytes = chunk_length_bytes
	var ret: Dictionary = await _receive_async(EOS.TitleStorage.TitleStorageInterface.read_file(opts))
	if not _report_read("HStorage.load_title_file_async", file_name, ret.result_code):
		return PackedByteArray()
	return ret.bytes

#endregion


#region Private methods

func _unsavable_part(value: Variant, path: String, depth: int) -> String:
	if depth > _MAX_DEPTH:
		return "data is nested more than %d levels deep" % _MAX_DEPTH
	match typeof(value):
		TYPE_OBJECT:
			return "%s is an Object, which can't be saved. Save its values instead, like a Dictionary of its properties" % path
		TYPE_ARRAY:
			var values: Array = value
			for index: int in values.size():
				var problem := _unsavable_part(values[index], "%s[%d]" % [path, index], depth + 1)
				if not problem.is_empty():
					return problem
		TYPE_DICTIONARY:
			var entries: Dictionary = value
			for key: Variant in entries:
				var problem := _unsavable_part(key, "a key of %s" % path, depth + 1)
				if problem.is_empty():
					problem = _unsavable_part(entries[key], "%s[%s]" % [path, var_to_str(key)], depth + 1)
				if not problem.is_empty():
					return problem
	return ""


func _can_decode(bytes: PackedByteArray) -> bool:
	if _VarBytes.is_value(bytes, _MAX_DEPTH):
		return true
	return bytes.size() >= 4 and (bytes.decode_u32(0) & 0xFF) < TYPE_MAX and not _VarBytes.knows_format()


func _write_async(file_name: String, bytes: PackedByteArray) -> EOS.Result:
	if bytes.size() > MAX_FILE_SIZE_BYTES:
		_log.error("Failed to save %s: %d bytes is more than the %d bytes a file can hold" % [file_name, bytes.size(), MAX_FILE_SIZE_BYTES])
		return EOS.Result.PlayerDataStorageFileSizeTooLarge
	var opts := EOS.PlayerDataStorage.WriteFileOptions.new()
	opts.filename = file_name
	opts.chunk_length_bytes = chunk_length_bytes
	opts.data = bytes
	var request := EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(opts)
	request.file_transfer_progress.connect(_on_file_transfer_progress)
	var ret: Dictionary = await request.completed
	return ret.result_code


func _read_async(file_name: String) -> Dictionary:
	var opts := EOS.PlayerDataStorage.ReadFileOptions.new()
	opts.filename = file_name
	opts.read_chunk_length_bytes = chunk_length_bytes
	return await _receive_async(EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(opts))


func _receive_async(request: EOSGFileTransferRequest) -> Dictionary:
	var chunks: Array[PackedByteArray] = []
	request.read_file_data.connect(func(data: Dictionary) -> void: chunks.append(data.data_chunk))
	request.file_transfer_progress.connect(_on_file_transfer_progress)
	var ret: Dictionary = await request.completed
	var bytes := PackedByteArray()
	if ret.result_code == EOS.Result.Success:
		for chunk: PackedByteArray in chunks:
			bytes.append_array(chunk)
	return {result_code = ret.result_code, bytes = bytes}


func _stored_files(all_metadata: Array[Dictionary]) -> Array[HStorageFile]:
	var files: Array[HStorageFile] = []
	for metadata: Dictionary in all_metadata:
		if metadata.get("md5_hash", "") == "":
			_log.verbose("Skipping %s: EOS has no stored file by that name" % metadata.get("filename", ""))
			continue
		files.append(HStorageFile.from_metadata(metadata))
	return files


func _query_file_async(file_name: String) -> EOS.Result:
	var opts := EOS.PlayerDataStorage.QueryFileOptions.new()
	opts.filename = file_name
	var ret: Dictionary = await EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file(opts).completed
	return ret.result_code


func _is_configured(operation: String, needs: int = HUtil._NEEDS_LOGIN) -> bool:
	if not HUtil._check_ready(self, operation, needs):
		return false
	if HUtil._autoload(^"/root/HPlatform")._has_encryption_key:
		return true
	_log.error("%s failed: the platform was created without an encryption key, so EOS provides no cloud storage. Set HCredentials.encryption_key" % operation)
	HUtil._report_result(self, operation, EOS.Result.NotConfigured, false)
	return false


func _report_read(operation: String, file_name: String, result_code: EOS.Result) -> bool:
	if result_code == EOS.Result.NotFound:
		_log.debug("%s: no file named %s" % [operation, file_name])
		last_result = result_code
		return false
	return HUtil._report_result(self, operation, result_code)


func _on_file_transfer_progress(data: Dictionary) -> void:
	transfer_progressed.emit(data.filename, data.bytes_transferred, data.total_file_size_bytes)

#endregion
