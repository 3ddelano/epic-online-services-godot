extends "../../scenario.gd"

const TITLE := "Cloud file names can be up to 64 characters with folders, and empty, too long or special-character names fail"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_async", "HStorage.load_async", "HStorage.exists_async", "HStorage.list_async", "HStorage.delete_async"]


func player() -> void:
	var longest: String = (tag + "-").rpad(64, "n")
	var in_folder: String = tag + "/saves/slot-1.dat"
	var dotted: String = tag + ".profile.v2.json"
	var good: Array[String] = [longest, in_folder, dotted]
	cleanup("the player deletes the files", func() -> bool: return await _delete(good))

	when("the player saves files named with 64 characters, with folders and with dots")
	var unsaved := PackedStringArray()
	for file_name: String in good:
		if not await HStorage.save_async(file_name, file_name.length()) or await HStorage.load_async(file_name) != file_name.length():
			unsaved.append("%d characters: %s" % [file_name.length(), result_of(HStorage)])
	then("each is saved and loads back", unsaved.is_empty(), ", ".join(unsaved))
	var listed := PackedStringArray()
	for file: HStorageFile in await HStorage.list_async():
		listed.append(file.file_name.to_lower())
	then("list_async returns all three names", good.all(func(file_name: String) -> bool: return listed.has(file_name.to_lower())))

	when("the player saves a file with an empty name")
	forget_failures()
	then_failed("save_async fails with PlayerDataStorageFilenameInvalid", not await HStorage.save_async("", 1), HStorage, "HStorage.save_async", EOS.Result.PlayerDataStorageFilenameInvalid)

	when("the player saves a file with a name of 65 characters")
	then_failed("save_async fails with PlayerDataStorageFilenameLengthInvalid", not await HStorage.save_async(longest + "n", 1), HStorage, "HStorage.save_async", EOS.Result.PlayerDataStorageFilenameLengthInvalid)

	when("the player saves files with a space, a question mark, a star or a colon in the name")
	for character: String in [" ", "?", "*", ":"]:
		then_failed("a name with \"%s\" fails with PlayerDataStorageFilenameInvalidChars" % character, not await HStorage.save_async("%s-a%sb.dat" % [tag, character], 1), HStorage, "HStorage.save_async", EOS.Result.PlayerDataStorageFilenameInvalidChars)
	var stored: Array[HStorageFile] = (await HStorage.list_async()).filter(func(file: HStorageFile) -> bool: return file.file_name.to_lower().begins_with(tag))
	then_quiet("none of them was stored", stored.size() == good.size(), HStorage, EOS.Result.Success)


func _delete(file_names: Array[String]) -> bool:
	var ok := HAuth.is_logged_in()
	for file_name: String in file_names:
		ok = ok and await HStorage.delete_async(file_name)
	return ok
