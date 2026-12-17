extends "../../scenario.gd"

const TITLE := "A player saves a cloud file, reads it back, copies it and deletes it"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_async", "HStorage.exists_async", "HStorage.load_async", "HStorage.get_file_async", "HStorage.list_async", "HStorage.copy_async", "HStorage.delete_async"]


func player() -> void:
	var file_name: String = tag + "-save.dat"
	var copy_name: String = tag + "-copy.dat"
	var data := {"level": 7, "name": tag, "items": ["sword", "shield"], "position": Vector2(3.5, -2.0)}

	given("the player has no cloud file with this run's name")
	then("exists_async returns false", not await HStorage.exists_async(file_name), result_of(HStorage))
	cleanup("the player deletes the save file", func() -> bool: return await _delete_if_there(file_name))
	cleanup("the player deletes the copy", func() -> bool: return await _delete_if_there(copy_name))

	when("the player saves a dictionary to the file")
	if not then_done("save_async returns true", await HStorage.save_async(file_name, data), HStorage):
		return
	then_done("the file exists", await HStorage.exists_async(file_name), HStorage)
	var file: HStorageFile = await HStorage.get_file_async(file_name)
	then("get_file_async returns it with a size", file != null and file.size_bytes > 0, result_of(HStorage))
	then("list_async includes it", _names(await HStorage.list_async()).has(file_name.to_lower()), result_of(HStorage))

	when("the player loads the file")
	then_equal("load_async returns the saved dictionary", await HStorage.load_async(file_name), data)

	when("the player copies the file")
	then_done("copy_async returns true", await HStorage.copy_async(file_name, copy_name), HStorage)
	then_equal("the copy holds the same dictionary", await HStorage.load_async(copy_name), data)

	when("the player deletes both files")
	then_done("delete_async returns true for the file", await HStorage.delete_async(file_name), HStorage)
	then_done("delete_async returns true for the copy", await HStorage.delete_async(copy_name), HStorage)
	then("neither file exists", not await HStorage.exists_async(file_name) and not await HStorage.exists_async(copy_name))
	then_equal("loading the deleted file reports NotFound", [await HStorage.load_async(file_name), HStorage.last_result], [null, EOS.Result.NotFound])


func _names(files: Array[HStorageFile]) -> PackedStringArray:
	var names := PackedStringArray()
	for file: HStorageFile in files:
		names.append(file.file_name.to_lower())
	return names


func _delete_if_there(file_name: String) -> bool:
	if not HAuth.is_logged_in() or not await HStorage.exists_async(file_name):
		return true
	return await HStorage.delete_async(file_name)
