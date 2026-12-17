extends "../../scenario.gd"

const TITLE := "A player lists the Title Storage files with a tag and downloads one"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.list_title_files_async", "HStorage.load_title_file_async", "HStorageFile.from_metadata", "EOS.TitleStorage.TitleStorageInterface.read_file", "EOS.TitleStorage.TitleStorageInterface.query_file"]


func player() -> void:
	var title_tag: String = setting("title_tag", "e2e")

	when("the game lists Title Storage files without a tag")
	then_failed("list_title_files_async fails with InvalidParameters", (await HStorage.list_title_files_async(PackedStringArray())).is_empty(), HStorage, "HStorage.list_title_files_async", EOS.Result.InvalidParameters)

	when("the player lists the files of a tag no file has")
	then_quiet("list_title_files_async returns no files, which is a success", (await HStorage.list_title_files_async(PackedStringArray([tag + "-no-such-tag"]))).is_empty(), HStorage, EOS.Result.Success)

	when("the player downloads a file that does not exist")
	then_quiet("load_title_file_async returns no bytes with NotFound", (await HStorage.load_title_file_async(tag + "-missing.txt")).is_empty(), HStorage, EOS.Result.NotFound)
	var query_opts := EOS.TitleStorage.QueryFileOptions.new()
	query_opts.filename = tag + "-missing.txt"
	var query_ret: Dictionary = await EOS.TitleStorage.TitleStorageInterface.query_file(query_opts).completed
	then_equal("the low-level query_file returns NotFound for it", EOS.result_str(query_ret), "NotFound")
	await sleep(0.3)
	then("the missing file logged no error line", not own_log().contains("HStorage.load_title_file_async failed"))

	when("the player lists the files tagged %s" % title_tag)
	var files: Array[HStorageFile] = await HStorage.list_title_files_async(PackedStringArray([title_tag]))
	if not done(HStorage.last_result == EOS.Result.Success, HStorage):
		return
	if files.is_empty():
		skip(NEEDS_PORTAL_SETUP, "no Title Storage file has the tag %s; upload a small file with that tag under Title Storage in the Developer Portal, or pass --set title_tag=<tag>" % title_tag)
		return
	then("each file has a name, a size and a hash, and no time of the last change", files.all(func(file: HStorageFile) -> bool: return file.file_name != "" and file.size_bytes > 0 and file.md5_hash != "" and file.last_modified_time == -1))
	var smallest: HStorageFile = files[0]
	for file: HStorageFile in files:
		if file.size_bytes < smallest.size_bytes:
			smallest = file

	when("the player downloads the smallest one")
	var progress := {"count": 0}
	HStorage.transfer_progressed.connect(func(_file_name: String, _transferred: int, _total: int) -> void: progress.count += 1)
	var bytes: PackedByteArray = await HStorage.load_title_file_async(smallest.file_name)
	then_equal("load_title_file_async returns as many bytes as the list said", bytes.size(), smallest.size_bytes)
	then("transfer_progressed was emitted", progress.count > 0)

	when("the game reads the same file through the low-level request and cancels it")
	var read_opts := EOS.TitleStorage.ReadFileOptions.new()
	read_opts.filename = smallest.file_name
	read_opts.read_chunk_length_bytes = 16
	var request: EOSGFileTransferRequest = EOS.TitleStorage.TitleStorageInterface.read_file(read_opts)
	then_equal("cancel_request returns Success", request.cancel_request(), EOS.Result.Success)
	var ret: Dictionary = await request.completed
	then_equal("the request completes with Canceled", EOS.result_str(ret), "Canceled")
