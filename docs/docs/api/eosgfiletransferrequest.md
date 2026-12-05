---
title: EOSGFileTransferRequest
sidebar_position: 0
description: "A file read or write in progress, an EOSGRequest with the progress of the transfer."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGFileTransferRequest

Class, defined in `src/eosg_file_transfer_request.h`, extends [`EOSGRequest`](./eosgrequest.md). C#: `EOSG.FileTransferRequest<T>`. Generated from `scripts/gen/classes.toml`.

Guide: [Cloud saves](../topics/cloud-saves.md). High-level API: [HStorage](../heos/hstorage.md).

A file read or write in progress, an [`EOSGRequest`](./eosgrequest.md) with the progress of the transfer.

[`EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file()`](./playerdatastorage.md#read_file) and [`EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file()`](./playerdatastorage.md#write_file) return it as an `EOSGPlayerDataStorageFileTransferRequest`, and [`EOS.TitleStorage.TitleStorageInterface.read_file()`](./titlestorage.md#read_file) as an `EOSGTitleStorageFileTransferRequest`. Both have the members on this page. Await [`EOSGRequest.completed`](./eosgrequest.md#completed) for the result; each binding lists the keys of its signals. [`HStorage`](../heos/hstorage.md) does all of this for you.

## Methods

| Returns | Method |
| --- | --- |
| `int` | [`cancel_request`](#cancel_request)`()` |
| `int` | [`get_file_request_state`](#get_file_request_state)`()` |
| `Dictionary` | [`get_filename`](#get_filename)`()` |

## Signals

### file_transfer_progress {#file_transfer_progress}

```gdscript
signal file_transfer_progress(data: Dictionary)
```

Emitted as the transfer goes on. `data` has `bytes_transferred` and `total_file_size_bytes`.

### read_file_data {#read_file_data}

```gdscript
signal read_file_data(data: Dictionary)
```

Emitted for each chunk of a file being read. `data` holds the chunk in `data_chunk` (PackedByteArray) and `is_last_chunk` (bool).

### write_file_data {#write_file_data}

```gdscript
signal write_file_data(data: Dictionary)
```

Emitted each time the SDK takes the next chunk of a file being written. The data itself comes from the write call's Options.

## Method descriptions

### cancel_request {#cancel_request}

```gdscript
func cancel_request() -> int
```

Cancels the transfer and returns an [`EOS.Result`](./enums.md#result). The request then completes with [`EOS.Result.Canceled`](./enums.md#result).

### get_file_request_state {#get_file_request_state}

```gdscript
func get_file_request_state() -> int
```

The transfer's state as an [`EOS.Result`](./enums.md#result): an in-progress code while it runs, such as [`EOS.Result.PlayerDataStorageRequestInProgress`](./enums.md#result) for Player Data Storage, then how it ended.

### get_filename {#get_filename}

```gdscript
func get_filename() -> Dictionary
```

Returns a Dictionary with `result_code` ([`EOS.Result`](./enums.md#result)) and `filename` (String), the name of the file being transferred.
