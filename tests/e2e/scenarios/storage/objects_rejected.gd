extends "../../scenario.gd"

const TITLE := "Saving a value that holds an Object or is nested too deep fails before anything is stored"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_async", "HStorage.exists_async", "HStorage.load_async"]


func player() -> void:
	var file_name: String = tag + "-object.dat"
	cleanup("the player deletes the file", func() -> bool: return not HAuth.is_logged_in() or await HStorage.delete_async(file_name))
	var item := RefCounted.new()

	when("the player saves an Object")
	then_failed("save_async fails", not await HStorage.save_async(file_name, item), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)

	when("the player saves a Dictionary with an Object as a nested value")
	then_failed("save_async fails", not await HStorage.save_async(file_name, {"player": {"items": [1, item]}}), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)
	await wait_until(func() -> bool: return own_log().contains("which can't be saved"), 5.0)
	then("the log says where the Object is", own_log().contains("data[\"player\"][\"items\"][1] is an Object"))

	when("the player saves a Dictionary with an Object as a key, and an Array with one")
	then_failed("the Dictionary fails", not await HStorage.save_async(file_name, {item: 1}), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)
	then_failed("the Array fails", not await HStorage.save_async(file_name, [item]), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)
	then_failed("a node fails", not await HStorage.save_async(file_name, {"node": self}), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)

	when("the player saves a value nested 70 levels deep")
	var deep: Array = []
	for level: int in 70:
		deep = [deep]
	then_failed("save_async fails", not await HStorage.save_async(file_name, deep), HStorage, "HStorage.save_async", EOS.Result.InvalidParameters)

	when("the player looks for the file")
	then_quiet("nothing was stored", not await HStorage.exists_async(file_name), HStorage, EOS.Result.Success)

	when("the player saves a value nested 60 levels deep")
	var allowed: Array = []
	for level: int in 60:
		allowed = [allowed]
	then_done("save_async returns true", await HStorage.save_async(file_name, allowed), HStorage)
	then("load_async returns it", var_to_bytes(await HStorage.load_async(file_name)) == var_to_bytes(allowed), result_of(HStorage))
