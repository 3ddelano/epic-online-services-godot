---
title: HStorage
sidebar_position: 11
description: "Autoload for cloud saves: saves, loads, lists, copies and deletes the local player's files in Player Data Storage, and downloads Title Storage files. It needs a platform created with an encryption key (HCredentials.encryption_key). Without one the SDK provides no storage, and every call fails with EOS.Result.NotConfigured."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstorage.gd
---

# HStorage

Autoload, defined in `heos/hstorage.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HStorage`. Generated from the script's `##` comments.

Guide: [Cloud saves](../topics/cloud-saves.md). Low-level API: [PlayerDataStorage](../api/playerdatastorage.md), [TitleStorage](../api/titlestorage.md).

Autoload for cloud saves: saves, loads, lists, copies and deletes the local player's files in Player Data Storage, and downloads Title Storage files.<br /> It needs a platform created with an encryption key ([`HCredentials.encryption_key`](./hcredentials.md#encryption_key)). Without one the SDK provides no storage, and every call fails with `EOS.Result.NotConfigured`.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `int` | [`chunk_length_bytes`](#chunk_length_bytes) | `64 * 1024` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`save_async`](#save_async)`(file_name: String, data: Variant)` |
| `bool` | [`save_bytes_async`](#save_bytes_async)`(file_name: String, bytes: PackedByteArray)` |
| `Variant` | [`load_async`](#load_async)`(file_name: String)` |
| `PackedByteArray` | [`load_bytes_async`](#load_bytes_async)`(file_name: String)` |
| [`HStorageFile`](./hstoragefile.md) | [`get_file_async`](#get_file_async)`(file_name: String)` |
| `bool` | [`exists_async`](#exists_async)`(file_name: String)` |
| [`Array[HStorageFile]`](./hstoragefile.md) | [`list_async`](#list_async)`()` |
| `bool` | [`copy_async`](#copy_async)`(source_file_name: String, destination_file_name: String)` |
| `bool` | [`delete_async`](#delete_async)`(file_name: String)` |
| [`Array[HStorageFile]`](./hstoragefile.md) | [`list_title_files_async`](#list_title_files_async)`(tags: PackedStringArray)` |
| `PackedByteArray` | [`load_title_file_async`](#load_title_file_async)`(file_name: String)` |

## Signals

### transfer_progressed {#transfer_progressed}

```gdscript
signal transfer_progressed(file_name: String, bytes_transferred: int, total_bytes: int)
```

C#: `HStorage.TransferProgressed`

Emitted while a file is uploaded or downloaded by [`save_async()`](#save_async), [`save_bytes_async()`](#save_bytes_async), [`load_async()`](#load_async), [`load_bytes_async()`](#load_bytes_async) or [`load_title_file_async()`](#load_title_file_async).<br /> `total_bytes` is the size of the file as stored, which includes EOS's file header, so it is a little larger than the data

## Constants

### MAX_FILE_SIZE_BYTES {#MAX_FILE_SIZE_BYTES}

```gdscript
const MAX_FILE_SIZE_BYTES := 209715156
```

C#: `HStorage.MaxFileSizeBytes`

Largest file [`save_bytes_async()`](#save_bytes_async) can store: 200 MiB minus the 44 bytes EOS adds to each file. [`save_async()`](#save_async) stores the `var_to_bytes()` form of the value, which is a little bigger than the value. A bigger file fails at once with `EOS.Result.PlayerDataStorageFileSizeTooLarge`.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HStorage.LastResult`

Read-only. Result of the last call that talked to EOS. `EOS.Result.Success` when it worked

### chunk_length_bytes {#chunk_length_bytes}

```gdscript
var chunk_length_bytes: int = 64 * 1024
```

C#: `HStorage.ChunkLengthBytes`

Largest number of bytes sent or received per chunk. Files bigger than this are transferred in several chunks

## Method descriptions

### save_async {#save_async}

```gdscript
func save_async(file_name: String, data: Variant) -> bool
```

C#: `HStorage.SaveAsync`

Saves `data` to the local player's cloud file `file_name`, replacing it if it exists. Returns `true` when it worked.<br /> `data` is stored with `@GlobalScope.var_to_bytes()`, so it can hold any built-in type (numbers, strings, vectors, arrays, dictionaries, packed arrays) but not objects: an `Object` anywhere in it, such as a value or key of a `Dictionary` or an element of an `Array`, fails with `EOS.Result.InvalidParameters` before anything is saved, and the log says where the object is. So does a value nested more than 64 levels deep. [`load_async()`](#load_async) reads it back without allowing objects, so a file can never run code.

### save_bytes_async {#save_bytes_async}

```gdscript
func save_bytes_async(file_name: String, bytes: PackedByteArray) -> bool
```

C#: `HStorage.SaveBytesAsync`

Saves `bytes` to the local player's cloud file `file_name` as they are, replacing it if it exists. Returns `true` when it worked

### load_async {#load_async}

```gdscript
func load_async(file_name: String) -> Variant
```

C#: `HStorage.LoadAsync`

Loads a value saved with [`save_async()`](#save_async) from the local player's cloud file `file_name`.<br /> Returns `null` on failure: [`last_result`](#last_result) is `EOS.Result.NotFound` when the file does not exist and `EOS.Result.PlayerDataStorageDataInvalid` when it does not hold a value saved with [`save_async()`](#save_async). Such a file is checked before it is decoded, so it doesn't print an engine error. A saved `null` also returns `null`, with [`last_result`](#last_result) `EOS.Result.Success`.<br /> A missing file is expected (the first time a game runs), so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error.<br /> Objects are never decoded.<br /> A second call for the same file while the first is still running fails with `EOS.Result.AlreadyPending`.

### load_bytes_async {#load_bytes_async}

```gdscript
func load_bytes_async(file_name: String) -> PackedByteArray
```

C#: `HStorage.LoadBytesAsync`

Loads the local player's cloud file `file_name` as raw bytes. Returns an empty `PackedByteArray` on failure: [`last_result`](#last_result) is `EOS.Result.NotFound` when the file does not exist.<br /> A missing file is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error

### get_file_async {#get_file_async}

```gdscript
func get_file_async(file_name: String) -> HStorageFile
```

C#: `HStorage.GetFileAsync`

Returns the local player's cloud file `file_name`, or `null` on failure. [`last_result`](#last_result) is `EOS.Result.NotFound` when the file does not exist.<br /> A missing file is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error

### exists_async {#exists_async}

```gdscript
func exists_async(file_name: String) -> bool
```

C#: `HStorage.ExistsAsync`

Returns whether the local player has a cloud file named `file_name`. [`last_result`](#last_result) is `EOS.Result.Success` when the check worked, whether or not the file exists

### list_async {#list_async}

```gdscript
func list_async() -> Array[HStorageFile]
```

C#: `HStorage.ListAsync`

Returns the local player's cloud files. The array is empty on failure; [`last_result`](#last_result) tells a failure from no files. A file whose details can't be read is skipped and logged.<br /> Only stored files are listed. EOS keeps an empty entry for each missing file that [`exists_async()`](#exists_async), [`get_file_async()`](#get_file_async), [`load_async()`](#load_async) or [`load_bytes_async()`](#load_bytes_async) asked for, and those are left out

### copy_async {#copy_async}

```gdscript
func copy_async(source_file_name: String, destination_file_name: String) -> bool
```

C#: `HStorage.CopyAsync`

Copies the local player's cloud file `source_file_name` to `destination_file_name`, replacing it if it exists. Returns `true` when it worked.<br /> The copy happens on the server, so it then asks EOS for the destination's details: EOS keeps the contents of files it has loaded or saved and would otherwise return the destination's old contents to the next [`load_async()`](#load_async) or [`load_bytes_async()`](#load_bytes_async)

### delete_async {#delete_async}

```gdscript
func delete_async(file_name: String) -> bool
```

C#: `HStorage.DeleteAsync`

Deletes the local player's cloud file `file_name`. Returns `true` when it worked, including when the file did not exist

### list_title_files_async {#list_title_files_async}

```gdscript
func list_title_files_async(tags: PackedStringArray) -> Array[HStorageFile]
```

C#: `HStorage.ListTitleFilesAsync`

Returns the Title Storage files that have any of `tags`. Title Storage files are uploaded in the Developer Portal and every player can read them. The array is empty on failure; [`last_result`](#last_result) tells a failure from no files. A file whose details can't be read is skipped and logged.<br /> EOS lists Title Storage files by tag only, so an empty `tags` fails with `EOS.Result.InvalidParameters`

### load_title_file_async {#load_title_file_async}

```gdscript
func load_title_file_async(file_name: String) -> PackedByteArray
```

C#: `HStorage.LoadTitleFileAsync`

Downloads the Title Storage file `file_name` as raw bytes. Returns an empty `PackedByteArray` on failure: [`last_result`](#last_result) is `EOS.Result.NotFound` when the file does not exist.<br /> A missing file is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error.<br /> Use `PackedByteArray.get_string_from_utf8()` for a text file
