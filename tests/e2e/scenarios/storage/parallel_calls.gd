extends "../../scenario.gd"

const TITLE := "A player saves and loads several cloud files at the same time, and a second call on a busy file fails with AlreadyPending"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_async", "HStorage.load_async", "HStorage.exists_async", "HStorage.delete_async"]
const FILES := 5


func player() -> void:
	var names: Array[String] = []
	for index: int in FILES:
		names.append("%s-parallel-%d.dat" % [tag, index])
	cleanup("the player deletes the files", func() -> bool: return await _delete(names))
	var reports: Array[String] = []
	HPlatform.operation_failed.connect(func(operation: String, code: EOS.Result) -> void: reports.append("%s: %s" % [operation, EOS.result_str(code)]))

	when("the player saves five files at the same time")
	var saved := {}
	var save := func(index: int) -> void:
		saved[index] = await HStorage.save_async(names[index], {"slot": index, "data": "s".repeat(1000 * (index + 1))})
	for index: int in FILES:
		save.call(index)
	await then_eventually("every call returns", func() -> bool: return saved.size() == FILES, 60.0)
	then("save_async returned true for each", saved.values().all(func(ok: bool) -> bool: return ok), str(saved))

	when("the player loads the five files at the same time")
	forget_failures()
	var loaded := {}
	var load_slot := func(index: int) -> void:
		loaded[index] = await HStorage.load_async(names[index])
	for index: int in FILES:
		load_slot.call(index)
	await then_eventually("every call returns", func() -> bool: return loaded.size() == FILES, 60.0)
	var right := true
	for index: int in FILES:
		var value: Variant = loaded.get(index)
		right = right and value is Dictionary and value.get("slot") == index and str(value.get("data")).length() == 1000 * (index + 1)
	then_quiet("each call got the contents of its own file", right, HStorage, EOS.Result.Success)

	when("the player loads the same file twice at the same time")
	var twice: Array = []
	reports.clear()
	var load_first := func() -> void:
		var value: Variant = await HStorage.load_async(names[0])
		twice.append("loaded" if value is Dictionary else "null")
	load_first.call()
	load_first.call()
	await then_eventually("both calls return", func() -> bool: return twice.size() == 2, 30.0)
	twice.sort()
	then_equal("one loads the file and the other returns null", twice, ["loaded", "null"])
	then_equal("the failed one was reported once with AlreadyPending", reports, ["HStorage.load_async: AlreadyPending"])

	when("the player saves the same file twice at the same time")
	var both: Array = []
	reports.clear()
	var save_first := func(value: int) -> void:
		var ok: bool = await HStorage.save_async(names[0], value)
		both.append("saved %d" % value if ok else "failed %d" % value)
	save_first.call(1)
	save_first.call(2)
	await then_eventually("both calls return", func() -> bool: return both.size() == 2, 30.0)
	both.sort()
	then_equal("the first is saved and the second fails", both, ["failed 2", "saved 1"])
	then_equal("the failed one was reported once with AlreadyPending", reports, ["HStorage.save_async: AlreadyPending"])
	forget_failures()
	then_equal("the file holds the first value", await HStorage.load_async(names[0]), 1)


func _delete(file_names: Array[String]) -> bool:
	var ok := HAuth.is_logged_in()
	for file_name: String in file_names:
		ok = ok and await HStorage.delete_async(file_name)
	return ok
