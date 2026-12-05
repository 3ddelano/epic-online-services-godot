## A file in Player Data Storage or Title Storage, returned by [method HStorage.get_file_async], [method HStorage.list_async] and [method HStorage.list_title_files_async].
class_name HStorageFile
extends RefCounted


## Name of the file
var file_name: String

## Size of the file's contents in bytes, before encryption
var size_bytes: int

## MD5 hash of the file as stored, including EOS's file header, in hex digits
var md5_hash: String

## Unix time in seconds when the file was last written, or [code]-1[/code] when unknown. Title Storage files always have [code]-1[/code]
var last_modified_time: int = -1


## Creates an [HStorageFile] from a Player Data Storage or Title Storage file metadata [Dictionary]
static func from_metadata(metadata: Dictionary) -> HStorageFile:
	var file := HStorageFile.new()
	file.file_name = metadata.get("filename", "")
	file.size_bytes = metadata.get("unencrypted_data_size_bytes", 0)
	file.md5_hash = metadata.get("md5_hash", "")
	file.last_modified_time = metadata.get("last_modified_time", -1)
	return file


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HStorageFile")
