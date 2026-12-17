extends "../../scenario.gd"

const TITLE := "A load after copying over a file the player already loaded returns the copied contents"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.copy_async", "HStorage.load_async", "HStorage.load_bytes_async", "HStorage.save_async", "HStorage.get_file_async"]


func player() -> void:
	var slot_a: String = tag + "-slot-a.dat"
	var slot_b: String = tag + "-slot-b.dat"
	cleanup("the player deletes both files", func() -> bool: return not HAuth.is_logged_in() or (await HStorage.delete_async(slot_a) and await HStorage.delete_async(slot_b)))

	given("two save slots with different contents, both loaded once")
	var first := {"slot": "a", "gold": 100, "log": "x".repeat(300)}
	var second := {"slot": "b", "gold": 5}
	if not then_done("the first slot is saved", await HStorage.save_async(slot_a, first), HStorage):
		return
	if not then_done("the second slot is saved", await HStorage.save_async(slot_b, second), HStorage):
		return
	then_equal("the second slot loads its own contents", await HStorage.load_async(slot_b), second)
	then_equal("the first slot loads its own contents", await HStorage.load_async(slot_a), first)

	when("the player copies the first slot over the second")
	then_done("copy_async returns true", await HStorage.copy_async(slot_a, slot_b), HStorage)
	then_equal("load_async of the second slot returns the first slot's contents", await HStorage.load_async(slot_b), first)
	then_equal("load_bytes_async returns the same bytes for both", await HStorage.load_bytes_async(slot_b), await HStorage.load_bytes_async(slot_a))
	var file_a: HStorageFile = await HStorage.get_file_async(slot_a)
	var file_b: HStorageFile = await HStorage.get_file_async(slot_b)
	then("both files report the same size", file_a != null and file_b != null and file_a.size_bytes == file_b.size_bytes)

	when("the player saves new contents to the first slot")
	then_done("save_async returns true", await HStorage.save_async(slot_a, second), HStorage)
	then_equal("the first slot loads the new contents", await HStorage.load_async(slot_a), second)
	then_equal("the copy keeps the old ones", await HStorage.load_async(slot_b), first)

	when("the player copies a file onto itself")
	forget_failures()
	then_failed("copy_async fails with NoChange", not await HStorage.copy_async(slot_a, slot_a), HStorage, "HStorage.copy_async", EOS.Result.NoChange)
