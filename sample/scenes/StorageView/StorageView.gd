class_name StorageView
extends VBoxContainer


#region Private vars
var _busy := false
var _read_buffer := PackedByteArray()
var _transfer_request: EOSGFileTransferRequest
#endregion


#region Onready vars
@onready var pds_refresh_btn = %PDSRefreshBtn
@onready var pds_files_status_label = %PDSFilesStatusLabel
@onready var pds_files_label = %PDSFilesRichTextLabel
@onready var pds_filename_line_edit = %PDSFilenameLineEdit
@onready var pds_contents_line_edit = %PDSContentsLineEdit
@onready var pds_write_btn = %PDSWriteBtn
@onready var pds_query_btn = %PDSQueryBtn
@onready var pds_read_btn = %PDSReadBtn
@onready var pds_delete_btn = %PDSDeleteBtn
@onready var pds_destination_line_edit = %PDSDestinationLineEdit
@onready var pds_duplicate_btn = %PDSDuplicateBtn
@onready var pds_delete_cache_btn = %PDSDeleteCacheBtn
@onready var pds_result_label = %PDSResultLabel
@onready var ts_tags_line_edit = %TSTagsLineEdit
@onready var ts_list_btn = %TSListBtn
@onready var ts_files_status_label = %TSFilesStatusLabel
@onready var ts_files_label = %TSFilesRichTextLabel
@onready var ts_filename_line_edit = %TSFilenameLineEdit
@onready var ts_query_btn = %TSQueryBtn
@onready var ts_read_btn = %TSReadBtn
@onready var ts_delete_cache_btn = %TSDeleteCacheBtn
@onready var ts_result_label = %TSResultLabel
#endregion


#region Built-in methods
func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	HAuth.logged_out.connect(_on_logged_out)

	pds_refresh_btn.pressed.connect(_on_pds_refresh_btn_pressed)
	pds_write_btn.pressed.connect(_on_pds_write_btn_pressed)
	pds_query_btn.pressed.connect(_on_pds_query_btn_pressed)
	pds_read_btn.pressed.connect(_on_pds_read_btn_pressed)
	pds_delete_btn.pressed.connect(_on_pds_delete_btn_pressed)
	pds_duplicate_btn.pressed.connect(_on_pds_duplicate_btn_pressed)
	pds_delete_cache_btn.pressed.connect(_on_pds_delete_cache_btn_pressed)
	ts_list_btn.pressed.connect(_on_ts_list_btn_pressed)
	ts_query_btn.pressed.connect(_on_ts_query_btn_pressed)
	ts_read_btn.pressed.connect(_on_ts_read_btn_pressed)
	ts_delete_cache_btn.pressed.connect(_on_ts_delete_cache_btn_pressed)

	for line_edit in [pds_filename_line_edit, pds_destination_line_edit, ts_tags_line_edit, ts_filename_line_edit]:
		line_edit.text_changed.connect(_on_input_text_changed)

	IEOS.playerdatastorage_interface_read_file_data_callback.connect(_on_read_file_data)
	IEOS.titlestorage_interface_read_file_data_callback.connect(_on_read_file_data)

	_show_files(pds_files_label, [])
	_show_files(ts_files_label, [])
	_update_buttons()
#endregion


#region Private methods
func _on_visibility_changed():
	if visible and not _busy:
		_on_pds_refresh_btn_pressed()


func _on_logged_out():
	pds_files_status_label.text = ""
	pds_result_label.text = ""
	ts_files_status_label.text = ""
	ts_result_label.text = ""
	_show_files(pds_files_label, [])
	_show_files(ts_files_label, [])


func _on_input_text_changed(_new_text: String):
	_update_buttons()


func _set_busy(busy: bool):
	_busy = busy
	_update_buttons()


func _update_buttons():
	var has_pds_filename = _pds_filename() != ""
	var has_destination = pds_destination_line_edit.text.strip_edges() != ""
	var has_tags = not _ts_tags().is_empty()
	var has_ts_filename = ts_filename_line_edit.text.strip_edges() != ""

	pds_refresh_btn.disabled = _busy
	pds_write_btn.disabled = _busy or not has_pds_filename
	pds_query_btn.disabled = _busy or not has_pds_filename
	pds_read_btn.disabled = _busy or not has_pds_filename
	pds_delete_btn.disabled = _busy or not has_pds_filename
	pds_duplicate_btn.disabled = _busy or not has_pds_filename or not has_destination
	pds_delete_cache_btn.disabled = _busy
	ts_list_btn.disabled = _busy or not has_tags
	ts_query_btn.disabled = _busy or not has_ts_filename
	ts_read_btn.disabled = _busy or not has_ts_filename
	ts_delete_cache_btn.disabled = _busy


func _pds_filename() -> String:
	return pds_filename_line_edit.text.strip_edges()


func _ts_tags() -> Array:
	var tags = []
	for tag in ts_tags_line_edit.text.split(",", false):
		if tag.strip_edges() != "":
			tags.append(tag.strip_edges())
	return tags


func _on_pds_refresh_btn_pressed():
	_set_busy(true)
	pds_files_status_label.text = "Querying files..."

	EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file_list(EOS.PlayerDataStorage.QueryFileListOptions.new())
	var ret: Dictionary = await IEOS.playerdatastorage_interface_query_file_list_callback
	_set_busy(false)
	if not EOS.is_success(ret):
		pds_files_status_label.text = "Query file list: " + EOS.result_str(ret)
		_show_files(pds_files_label, [])
		return

	var count_ret = EOS.PlayerDataStorage.PlayerDataStorageInterface.get_file_metadata_count(EOS.PlayerDataStorage.GetFileMetadataCountOptions.new())
	var files = []
	if EOS.is_success(count_ret):
		for i in count_ret.file_metadata_count:
			var copy_opts = EOS.PlayerDataStorage.CopyFileMetadataAtIndexOptions.new()
			copy_opts.index = i
			var copy_ret = EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_at_index(copy_opts)
			if EOS.is_success(copy_ret) and copy_ret.metadata.md5_hash != "":
				files.append(copy_ret.metadata)

	pds_files_status_label.text = "Query file list: Success, %d file(s)" % ret.file_count
	_show_files(pds_files_label, files)


func _on_pds_write_btn_pressed():
	var filename = _pds_filename()
	_set_busy(true)
	pds_result_label.text = "Writing %s..." % filename

	var opts = EOS.PlayerDataStorage.WriteFileOptions.new()
	opts.filename = filename
	opts.data = pds_contents_line_edit.text.to_utf8_buffer()
	_transfer_request = EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(opts)
	var ret: Dictionary = await IEOS.playerdatastorage_interface_write_file_callback
	_transfer_request = null
	_set_busy(false)
	pds_result_label.text = "Write %s: %s (%d bytes)" % [filename, EOS.result_str(ret), opts.data.size()]
	if EOS.is_success(ret):
		_on_pds_refresh_btn_pressed()


func _on_pds_query_btn_pressed():
	var filename = _pds_filename()
	_set_busy(true)
	pds_result_label.text = "Querying %s..." % filename

	var opts = EOS.PlayerDataStorage.QueryFileOptions.new()
	opts.filename = filename
	EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file(opts)
	var ret: Dictionary = await IEOS.playerdatastorage_interface_query_file_callback
	_set_busy(false)
	if not EOS.is_success(ret):
		pds_result_label.text = "Query %s: %s" % [filename, EOS.result_str(ret)]
		return

	var copy_opts = EOS.PlayerDataStorage.CopyFileMetadataByFilenameOptions.new()
	copy_opts.filename = filename
	var copy_ret = EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_by_filename(copy_opts)
	if not EOS.is_success(copy_ret):
		pds_result_label.text = "Query %s: Success, copy metadata: %s" % [filename, EOS.result_str(copy_ret)]
		return
	pds_result_label.text = "Query %s: Success, %s" % [filename, _describe_metadata(copy_ret.metadata)]


func _on_pds_read_btn_pressed():
	var filename = _pds_filename()
	_set_busy(true)
	pds_result_label.text = "Reading %s..." % filename
	_read_buffer = PackedByteArray()

	var opts = EOS.PlayerDataStorage.ReadFileOptions.new()
	opts.filename = filename
	_transfer_request = EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(opts)
	var ret: Dictionary = await IEOS.playerdatastorage_interface_read_file_callback
	_transfer_request = null
	_set_busy(false)
	pds_result_label.text = _describe_read(filename, ret)


func _on_pds_delete_btn_pressed():
	var filename = _pds_filename()
	_set_busy(true)
	pds_result_label.text = "Deleting %s..." % filename

	var opts = EOS.PlayerDataStorage.DeleteFileOptions.new()
	opts.filename = filename
	EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file(opts)
	var ret: Dictionary = await IEOS.playerdatastorage_interface_delete_file_callback
	_set_busy(false)
	pds_result_label.text = "Delete %s: %s" % [filename, EOS.result_str(ret)]
	if EOS.is_success(ret):
		_on_pds_refresh_btn_pressed()


func _on_pds_duplicate_btn_pressed():
	var source = _pds_filename()
	var destination = pds_destination_line_edit.text.strip_edges()
	_set_busy(true)
	pds_result_label.text = "Duplicating %s to %s..." % [source, destination]

	var opts = EOS.PlayerDataStorage.DuplicateFileOptions.new()
	opts.source_filename = source
	opts.destination_filename = destination
	EOS.PlayerDataStorage.PlayerDataStorageInterface.duplicate_file(opts)
	var ret: Dictionary = await IEOS.playerdatastorage_interface_duplicate_file_callback
	_set_busy(false)
	pds_result_label.text = "Duplicate %s to %s: %s" % [source, destination, EOS.result_str(ret)]
	if EOS.is_success(ret):
		_on_pds_refresh_btn_pressed()


func _on_pds_delete_cache_btn_pressed():
	_set_busy(true)
	pds_result_label.text = "Deleting cache..."

	var res = EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_cache(EOS.PlayerDataStorage.DeleteCacheOptions.new())
	if EOS.is_success(res):
		res = await IEOS.playerdatastorage_interface_delete_cache_callback
	_set_busy(false)
	pds_result_label.text = "Delete cache: " + EOS.result_str(res)


func _on_ts_list_btn_pressed():
	var tags = _ts_tags()
	_set_busy(true)
	ts_files_status_label.text = "Querying files..."

	var opts = EOS.TitleStorage.QueryFileListOptions.new()
	opts.list_of_tags = tags
	EOS.TitleStorage.TitleStorageInterface.query_file_list(opts)
	var ret: Dictionary = await IEOS.titlestorage_interface_query_file_list_callback
	_set_busy(false)
	if not EOS.is_success(ret):
		ts_files_status_label.text = "Query file list: " + EOS.result_str(ret)
		_show_files(ts_files_label, [])
		return

	var count = EOS.TitleStorage.TitleStorageInterface.get_file_metadata_count(EOS.TitleStorage.GetFileMetadataCountOptions.new())
	var files = []
	for i in count:
		var copy_opts = EOS.TitleStorage.CopyFileMetadataAtIndexOptions.new()
		copy_opts.index = i
		var copy_ret = EOS.TitleStorage.TitleStorageInterface.copy_file_metadata_at_index(copy_opts)
		if EOS.is_success(copy_ret) and copy_ret.metadata.md5_hash != "":
			files.append(copy_ret.metadata)

	ts_files_status_label.text = "Query file list: Success, %d file(s)" % ret.file_count
	_show_files(ts_files_label, files)


func _on_ts_query_btn_pressed():
	var filename = ts_filename_line_edit.text.strip_edges()
	_set_busy(true)
	ts_result_label.text = "Querying %s..." % filename

	var opts = EOS.TitleStorage.QueryFileOptions.new()
	opts.filename = filename
	EOS.TitleStorage.TitleStorageInterface.query_file(opts)
	var ret: Dictionary = await IEOS.titlestorage_interface_query_file_callback
	_set_busy(false)
	if not EOS.is_success(ret):
		ts_result_label.text = "Query %s: %s" % [filename, EOS.result_str(ret)]
		return

	var copy_opts = EOS.TitleStorage.CopyFileMetadataByFilenameOptions.new()
	copy_opts.filename = filename
	var copy_ret = EOS.TitleStorage.TitleStorageInterface.copy_file_metadata_by_filename(copy_opts)
	if not EOS.is_success(copy_ret):
		ts_result_label.text = "Query %s: Success, copy metadata: %s" % [filename, EOS.result_str(copy_ret)]
		return
	ts_result_label.text = "Query %s: Success, %s" % [filename, _describe_metadata(copy_ret.metadata)]


func _on_ts_read_btn_pressed():
	var filename = ts_filename_line_edit.text.strip_edges()
	_set_busy(true)
	ts_result_label.text = "Reading %s..." % filename
	_read_buffer = PackedByteArray()

	var opts = EOS.TitleStorage.ReadFileOptions.new()
	opts.filename = filename
	_transfer_request = EOS.TitleStorage.TitleStorageInterface.read_file(opts)
	var ret: Dictionary = await IEOS.titlestorage_interface_read_file_callback
	_transfer_request = null
	_set_busy(false)
	ts_result_label.text = _describe_read(filename, ret)


func _on_ts_delete_cache_btn_pressed():
	_set_busy(true)
	ts_result_label.text = "Deleting cache..."

	var res = EOS.TitleStorage.TitleStorageInterface.delete_cache(EOS.TitleStorage.DeleteCacheOptions.new())
	if EOS.is_success(res):
		res = await IEOS.titlestorage_interface_delete_cache_callback
	_set_busy(false)
	ts_result_label.text = "Delete cache: " + EOS.result_str(res)


func _on_read_file_data(data: Dictionary):
	_read_buffer.append_array(data.data_chunk)


func _describe_read(filename: String, ret: Dictionary) -> String:
	if not EOS.is_success(ret):
		return "Read %s: %s" % [filename, EOS.result_str(ret)]
	return "Read %s: Success, %d bytes: %s" % [filename, _read_buffer.size(), _read_buffer.get_string_from_utf8()]


func _describe_metadata(metadata: Dictionary) -> String:
	var text = "%d bytes (%d stored), md5 %s" % [metadata.unencrypted_data_size_bytes, metadata.file_size_bytes, metadata.md5_hash]
	if metadata.has("last_modified_time"):
		text += ", modified " + _format_time(metadata.last_modified_time)
	return text


func _format_time(unix_time: int) -> String:
	if unix_time < 0:
		return "unknown"
	return Time.get_datetime_string_from_unix_time(unix_time, true)


func _show_files(label: RichTextLabel, files: Array):
	if files.is_empty():
		label.text = "No files"
		return

	var rows_bbcode = ""
	for file in files:
		var modified = _format_time(file.last_modified_time) if file.has("last_modified_time") else "-"
		rows_bbcode += "[cell]%s[/cell][cell]%d bytes[/cell][cell]%s[/cell]" % [file.filename, file.unencrypted_data_size_bytes, modified]
	label.text = "[table=3][cell][b]File[/b][/cell][cell][b]Size[/b][/cell][cell][b]Modified[/b][/cell]%s[/table]" % rows_bbcode
#endregion
