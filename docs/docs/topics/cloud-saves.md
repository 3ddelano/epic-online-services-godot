# Cloud saves

Cloud saves keep each player's save files online, so they follow the player to another device. The `HStorage` autoload stores files per player in Player Data Storage and reads the files you publish for every player in Title Storage. It works with any login, also an anonymous one (see [Which login a feature needs](../getting-started.md#which-login-a-feature-needs)). Cloud saves need an encryption key: set `encryption_key` in `HCredentials` (or `eosg/credentials/encryption_key`). EOS encrypts every file with it, so keep the key the same for every release. Without a key EOS provides no storage, and every `HStorage` call fails with `EOS.Result.NotConfigured`.

## Quick start

```gdscript
var progress := {"level": 3, "gold": 120, "position": Vector3(4, 0, 2)}
if not await HStorage.save_async("save.dat", progress):
	print("Save failed: ", EOS.result_str(HStorage.last_result))

var loaded = await HStorage.load_async("save.dat")
if loaded == null and HStorage.last_result == EOS.Result.NotFound:
	print("No save yet")
```

## Save, load and list files

- `save_async(file_name, data)` stores any built-in value (numbers, strings, vectors, arrays, dictionaries) with `var_to_bytes()`, and `load_async(file_name)` reads it back. Objects are not saved: a value with an `Object` anywhere in it, like a node in a Dictionary or an Array of resources, fails with `InvalidParameters` before anything is stored, and the log says where the object is (`data["player"] is an Object`). Save its values instead, like a Dictionary of its properties. `load_async()` never decodes an object, so a save file cannot run code.
- `save_bytes_async()` and `load_bytes_async()` store and read raw bytes, for your own format.
- `list_async()` returns the player's files as `HStorageFile` (name, size, MD5 hash, last modified time). `get_file_async()`, `exists_async()`, `copy_async()` and `delete_async()` work on one file.
- `list_title_files_async(tags)` and `load_title_file_async(file_name)` read Title Storage files, which you upload in the Developer Portal. `tags` needs at least one tag, as EOS has no call that lists every file: an empty list fails with `EOS.Result.InvalidParameters`. Give every file a common tag in the portal to list them all.
- Load a file once at a time: a second `load_async()` of the same file while the first is still running fails with `EOS.Result.AlreadyPending`. Await the first call and share its value.
- Large files are sent in chunks of `HStorage.chunk_length_bytes`. `HStorage.transfer_progressed` reports the progress.
- A file holds at most `HStorage.MAX_FILE_SIZE_BYTES` (200 MiB minus the 44 bytes EOS adds). A bigger one fails at once with `EOS.Result.PlayerDataStorageFileSizeTooLarge`; without this check, EOS took about 30 seconds to refuse it.
- File names are at most 64 characters (`EOS.Result.PlayerDataStorageFilenameLengthInvalid` above that). ASCII letters, digits and `-`, `_`, `.`, `(`, `)`, `!`, `'` work, and `/` makes folders. A space and most other symbols, such as `+ @ # , [ ~ = & $ ;` and `\`, fail with `EOS.Result.PlayerDataStorageFilenameInvalidChars`, and non-ASCII characters fail too: some, such as `é` and `ü`, with `EOS.Result.UnexpectedError`, others, such as Cyrillic or CJK letters (`файл`, `文件`), with `EOS.Result.PlayerDataStorageFilenameInvalidChars`.
- Always spell a file name the same way, for example in lower case. EOS doesn't treat upper and lower case consistently: `load_async("save.dat")` returns the data of `Save.dat` when only that file exists, while `exists_async()` and `get_file_async()` find only the exact spelling. Saving under both spellings makes two files, of which `list_async()` returns one.

## When a call fails

A failed call returns `false`, `null`, an empty array or empty bytes, `HStorage.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HStorage.save_async"`).

A missing file is not a failure the game needs to hear about: the first time a player runs the game there is no save yet. `load_async()`, `load_bytes_async()` and `get_file_async()` on a missing file return `null` (empty bytes for `load_bytes_async()`) with `HStorage.last_result` set to `EOS.Result.NotFound`, but do not emit `HPlatform.operation_failed` and only log at debug level.

After a check or load of a missing file, EOS keeps an empty entry for that name in its file list (no MD5 hash, size 0, last modified time -1). `list_async()` leaves these out, so it returns only stored files. If you call `PlayerDataStorageInterface.query_file_list()` and `copy_all_file_metadata()` of the low-level API yourself, skip entries with an empty `md5_hash`.

## Reference

- [HStorage](../heos/hstorage.md) and [HStorageFile](../heos/hstoragefile.md)
- The [Player Data Storage](../api/playerdatastorage.md) and [Title Storage](../api/titlestorage.md) interfaces of the low-level API
