---
title: HStorageFile
sidebar_position: 33
description: "A file in Player Data Storage or Title Storage, returned by HStorage.get_file_async(), HStorage.list_async() and HStorage.list_title_files_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstorage_file.gd
---

# HStorageFile

Class, defined in `heos/hstorage_file.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HStorageFile`. Generated from the script's `##` comments.

Guide: [Cloud saves](../topics/cloud-saves.md). Low-level API: [PlayerDataStorage](../api/playerdatastorage.md), [TitleStorage](../api/titlestorage.md).

A file in Player Data Storage or Title Storage, returned by [`HStorage.get_file_async()`](./hstorage.md#get_file_async), [`HStorage.list_async()`](./hstorage.md#list_async) and [`HStorage.list_title_files_async()`](./hstorage.md#list_title_files_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`file_name`](#file_name) |  |
| `int` | [`size_bytes`](#size_bytes) |  |
| `String` | [`md5_hash`](#md5_hash) |  |
| `int` | [`last_modified_time`](#last_modified_time) | `-1` |

## Methods

| Returns | Method |
| --- | --- |
| [`HStorageFile`](./hstoragefile.md) | [`from_metadata`](#from_metadata)`(metadata: Dictionary)` static |

## Property descriptions

### file_name {#file_name}

```gdscript
var file_name: String
```

C#: `HStorageFile.FileName`

Name of the file

### size_bytes {#size_bytes}

```gdscript
var size_bytes: int
```

C#: `HStorageFile.SizeBytes`

Size of the file's contents in bytes, before encryption

### md5_hash {#md5_hash}

```gdscript
var md5_hash: String
```

C#: `HStorageFile.Md5Hash`

MD5 hash of the file as stored, including EOS's file header, in hex digits

### last_modified_time {#last_modified_time}

```gdscript
var last_modified_time: int = -1
```

C#: `HStorageFile.LastModifiedTime`

Unix time in seconds when the file was last written, or `-1` when unknown. Title Storage files always have `-1`

## Method descriptions

### from_metadata {#from_metadata}

```gdscript
static func from_metadata(metadata: Dictionary) -> HStorageFile
```

C#: `HStorageFile.FromMetadata`

Creates an [`HStorageFile`](./hstoragefile.md) from a Player Data Storage or Title Storage file metadata `Dictionary`
