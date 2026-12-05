---
title: HStorageFile
sidebar_position: 33
description: "A file in Player Data Storage or Title Storage, returned by HStorage"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hstorage_file.gd
---

# HStorageFile

Class, defined in `heos/hstorage_file.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A file in Player Data Storage or Title Storage, returned by `HStorage`

## Properties

### file_name {#file_name}

```gdscript
var file_name: String
```

Name of the file

### size_bytes {#size_bytes}

```gdscript
var size_bytes: int
```

Size of the file's contents in bytes, before encryption

### md5_hash {#md5_hash}

```gdscript
var md5_hash: String
```

MD5 hash of the file as stored, including EOS's file header, in hex digits

### last_modified_time {#last_modified_time}

```gdscript
var last_modified_time: int = -1
```

Unix time in seconds when the file was last written, or `-1` when unknown. Title Storage files always have `-1`

## Methods

### from_metadata {#from_metadata}

```gdscript
static func from_metadata(metadata: Dictionary) -> HStorageFile
```

Creates an [`HStorageFile`](./hstoragefile.md) from a Player Data Storage or Title Storage file metadata `Dictionary`
