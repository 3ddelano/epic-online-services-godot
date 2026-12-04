extends Mission

const PORTAL_HINT := "Title Storage files are uploaded in the Developer Portal (Game Services › Title Storage), each with one or more tags."

var _tags: LineEdit
var _files: DataTable
var _pick: OptionButton


func lead() -> String:
	return "Title Storage holds files you publish for every player, such as balance tables, news or event configs. Players can read them but never change them, so you can tune the game without shipping a patch."


func how_it_works() -> String:
	return "You upload the files in the Developer Portal and give each one tags. The game asks for files by tag with [b]query_file_list[/b], copies the names and sizes from the cache, then downloads a file with [b]read_file[/b]. The download arrives in chunks through the request's [b]read_file_data[/b] signal.\n\nFiles can be encrypted with the deployment's encryption key, which is why the sample's platform is created with one. EOS keeps a local copy of what it downloaded; [b]delete_cache[/b] clears it.\n\nThis mission shows the SDK calls. In a game, [b]HStorage.list_title_files_async[/b] and [b]HStorage.load_title_file_async[/b] do the same in one call each."


func docs() -> Array:
	return [
		["Title Storage interface", "https://dev.epicgames.com/docs/game-services/title-storage"],
		["Upload Title Storage files", "https://dev.epicgames.com/docs/dev-portal/game-services/title-storage"],
	]


func build() -> void:
	var list := add_step("list", "List files by tag", "Ask for the files that carry these tags.")
	_tags = text_input("Tags, comma separated", "")
	list.add_body(field("Tags", _tags))
	_files = table(["File", "Size"], "No files with these tags.")
	list.add_body(_files)
	list.add_action("List files", _list, true)
	list.repeatable = true

	var read := add_step("read", "Download a file", "Read one of the listed files.")
	_pick = option_input([])
	read.add_body(field("File", _pick))
	read.add_action("Read", _read, true)
	read.repeatable = true


func _tag_list() -> Array:
	var tags := []
	for tag in _tags.text.split(",", false):
		if tag.strip_edges() != "":
			tags.append(tag.strip_edges())
	return tags


func _list() -> void:
	var tags := _tag_list()
	if tags.is_empty():
		failed("list", "Enter at least one tag. %s" % PORTAL_HINT)
		return
	#region list
	var opts := EOS.TitleStorage.QueryFileListOptions.new()
	opts.list_of_tags = tags
	var ret: Dictionary = await track(EOS.TitleStorage.TitleStorageInterface.query_file_list(opts), "query_file_list").completed
	var count := EOS.TitleStorage.TitleStorageInterface.get_file_metadata_count(EOS.TitleStorage.GetFileMetadataCountOptions.new())
	var files := []
	for i in count:
		var copy_opts := EOS.TitleStorage.CopyFileMetadataAtIndexOptions.new()
		copy_opts.index = i
		var copy_ret := EOS.TitleStorage.TitleStorageInterface.copy_file_metadata_at_index(copy_opts)
		if EOS.is_success(copy_ret):
			files.append(copy_ret.metadata)
	#endregion
	if not ok(ret):
		failed("list", "Failed: %s. %s" % [result_text(ret), PORTAL_HINT])
		return
	_files.clear()
	_pick.clear()
	for f in files:
		_files.add_row([f.filename, "%d B" % f.unencrypted_data_size_bytes])
		_pick.add_item(f.filename)
	if files.is_empty():
		failed("list", "No files have the tags %s. %s" % [", ".join(tags), PORTAL_HINT])
		return
	_pick.select(0)
	done("list", "%d file%s tagged %s." % [files.size(), "" if files.size() == 1 else "s", ", ".join(tags)])


func _read() -> void:
	if _pick.selected < 0:
		failed("read", "List the files first.")
		return
	var filename := _pick.get_item_text(_pick.selected)
	var received := PackedByteArray()
	#region read
	var opts := EOS.TitleStorage.ReadFileOptions.new()
	opts.filename = filename
	var request := EOS.TitleStorage.TitleStorageInterface.read_file(opts)
	request.read_file_data.connect(func(data: Dictionary): received.append_array(data.data_chunk))
	var ret: Dictionary = await track(request, "read_file").completed
	#endregion
	if not ok(ret):
		failed("read", ret)
		return
	var text := received.get_string_from_utf8()
	if text.length() > 160:
		text = text.substr(0, 160) + "…"
	done("read", "Downloaded %s, %d bytes: %s" % [filename, received.size(), text])
