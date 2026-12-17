extends "../../scenario.gd"

const TITLE := "On a platform created without an encryption key every cloud storage call fails with NotConfigured"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HStorage.save_async", "HStorage.save_bytes_async", "HStorage.load_async", "HStorage.load_bytes_async", "HStorage.get_file_async", "HStorage.exists_async", "HStorage.list_async", "HStorage.copy_async", "HStorage.delete_async", "HStorage.list_title_files_async", "HStorage.load_title_file_async", "HPlatform.is_interface_available"]


func player() -> void:
	given("the platform is set up without an encryption key and the player is signed in")
	var creds: HCredentials = credentials()
	creds.encryption_key = ""
	if not done(await HPlatform.setup_eos_async(creds), HPlatform):
		return
	if not await sign_in():
		return
	var file_name: String = tag + "-never.dat"

	when("the game asks whether the storage interfaces are there")
	then("PlayerDataStorage and TitleStorage are not available", not HPlatform.is_interface_available("PlayerDataStorage") and not HPlatform.is_interface_available("TitleStorage"))

	when("the player uses cloud saves")
	forget_failures()
	then_failed("save_async fails", not await HStorage.save_async(file_name, 1), HStorage, "HStorage.save_async", EOS.Result.NotConfigured)
	then_failed("save_bytes_async fails", not await HStorage.save_bytes_async(file_name, PackedByteArray([1])), HStorage, "HStorage.save_bytes_async", EOS.Result.NotConfigured)
	then_failed("load_async returns null", await HStorage.load_async(file_name) == null, HStorage, "HStorage.load_async", EOS.Result.NotConfigured)
	then_failed("load_bytes_async returns no bytes", (await HStorage.load_bytes_async(file_name)).is_empty(), HStorage, "HStorage.load_bytes_async", EOS.Result.NotConfigured)
	then_failed("get_file_async returns null", await HStorage.get_file_async(file_name) == null, HStorage, "HStorage.get_file_async", EOS.Result.NotConfigured)
	then_failed("exists_async returns false", not await HStorage.exists_async(file_name), HStorage, "HStorage.exists_async", EOS.Result.NotConfigured)
	then_failed("list_async returns no files", (await HStorage.list_async()).is_empty(), HStorage, "HStorage.list_async", EOS.Result.NotConfigured)
	then_failed("copy_async fails", not await HStorage.copy_async(file_name, file_name + "2"), HStorage, "HStorage.copy_async", EOS.Result.NotConfigured)
	then_failed("delete_async fails", not await HStorage.delete_async(file_name), HStorage, "HStorage.delete_async", EOS.Result.NotConfigured)

	when("the player reads Title Storage")
	then_failed("list_title_files_async returns no files", (await HStorage.list_title_files_async(PackedStringArray(["any"]))).is_empty(), HStorage, "HStorage.list_title_files_async", EOS.Result.NotConfigured)
	then_failed("load_title_file_async returns no bytes", (await HStorage.load_title_file_async("any.txt")).is_empty(), HStorage, "HStorage.load_title_file_async", EOS.Result.NotConfigured)
	await sleep(0.3)
	then("the log says to set an encryption key", own_log().contains("Set HCredentials.encryption_key"))
