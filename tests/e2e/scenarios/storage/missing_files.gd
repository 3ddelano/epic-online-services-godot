extends "../../scenario.gd"

const TITLE := "Asking for a cloud file that does not exist is not a failure, and deleting it returns true"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.load_async", "HStorage.load_bytes_async", "HStorage.get_file_async", "HStorage.exists_async", "HStorage.delete_async", "HStorage.list_async", "HStorage.copy_async"]


func player() -> void:
	var missing: String = tag + "-missing.dat"

	when("the player asks for a file that does not exist")
	then_quiet("exists_async returns false with Success", not await HStorage.exists_async(missing), HStorage, EOS.Result.Success)
	then_quiet("load_async returns null with NotFound", await HStorage.load_async(missing) == null, HStorage, EOS.Result.NotFound)
	then_quiet("load_bytes_async returns no bytes with NotFound", (await HStorage.load_bytes_async(missing)).is_empty(), HStorage, EOS.Result.NotFound)
	then_quiet("get_file_async returns null with NotFound", await HStorage.get_file_async(missing) == null, HStorage, EOS.Result.NotFound)
	await sleep(0.3)
	then("none of them logged an error line", not own_log().contains("[ERROR] [HStorage]"))

	when("the player lists its files after asking")
	var listed: Array[HStorageFile] = await HStorage.list_async()
	then_quiet("list_async leaves the missing file out", listed.all(func(file: HStorageFile) -> bool: return file.file_name.to_lower() != missing.to_lower()), HStorage, EOS.Result.Success)
	then("every listed file has a name and a hash", listed.all(func(file: HStorageFile) -> bool: return file.file_name != "" and file.md5_hash != ""))

	when("the player deletes the missing file")
	then_quiet("delete_async returns true", await HStorage.delete_async(missing), HStorage, EOS.Result.Success)

	when("the player copies the missing file")
	then_failed("copy_async fails with NotFound, since the game named a file it should have", not await HStorage.copy_async(missing, tag + "-copy-of-missing.dat"), HStorage, "HStorage.copy_async", EOS.Result.NotFound)
	then_quiet("no copy was made", not await HStorage.exists_async(tag + "-copy-of-missing.dat"), HStorage, EOS.Result.Success)
