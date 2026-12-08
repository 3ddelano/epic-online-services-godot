# Copyright (c) 2023-present Delano Lourenco
# https://github.com/3ddelano/epic-online-services-godot/
# MIT License
@tool
extends EditorPlugin

var _export_plugin: EditorExportPlugin = preload("res://addons/epic-online-services-godot/export_plugin.gd").new()
var _android_export_plugin: EditorExportPlugin = preload("res://addons/epic-online-services-godot/android_export_plugin.gd").new()

const _CREDENTIAL_SETTINGS: Array[String] = ["product_name", "product_version", "product_id", "sandbox_id", "deployment_id", "client_id", "client_secret", "encryption_key"]
const _SECRET_CREDENTIAL_SETTINGS: Array[String] = ["client_secret", "encryption_key"]
var _autoloads: Dictionary = {
	"EOSGRuntime": "res://addons/epic-online-services-godot/runtime.gd",
	"HPlatform": "res://addons/epic-online-services-godot/heos/hplatform.gd",
	"HAuth": "res://addons/epic-online-services-godot/heos/hauth.gd",
	"HAchievements": "res://addons/epic-online-services-godot/heos/hachievements.gd",
	"HFriends": "res://addons/epic-online-services-godot/heos/hfriends.gd",
	"HStats": "res://addons/epic-online-services-godot/heos/hstats.gd",
	"HLeaderboards": "res://addons/epic-online-services-godot/heos/hleaderboards.gd",
	"HLobbies": "res://addons/epic-online-services-godot/heos/hlobbies.gd",
	"HP2P": "res://addons/epic-online-services-godot/heos/hp2p.gd",
	"HSessions": "res://addons/epic-online-services-godot/heos/hsessions.gd",
	"HPresence": "res://addons/epic-online-services-godot/heos/hpresence.gd",
	"HStorage": "res://addons/epic-online-services-godot/heos/hstorage.gd",
	"HMultiplayer": "res://addons/epic-online-services-godot/heos/hmultiplayer.gd",
	"HEcom": "res://addons/epic-online-services-godot/heos/hecom.gd",
	"HUI": "res://addons/epic-online-services-godot/heos/hui.gd",
}
const _AUTOLOADS_BEFORE_3_1: Array[String] = ["EOSGRuntime", "HPlatform", "HAuth", "HAchievements", "HFriends", "HStats", "HLeaderboards", "HLobbies", "HP2P", "HSessions"]
const _REGISTERED_AUTOLOADS_SETTING := "eosg/editor/registered_autoloads"


func _enter_tree() -> void:
	add_export_plugin(_export_plugin)
	add_export_plugin(_android_export_plugin)
	_add_credential_settings()
	_add_setting("eosg/multiplayer/transport", 0, TYPE_INT, PROPERTY_HINT_ENUM, "ENet,EOS")
	_add_setting("eosg/multiplayer/enet_port", 7777, TYPE_INT, PROPERTY_HINT_RANGE, "1,65535")
	_add_setting("eosg/multiplayer/eos_socket_name", "EOSGGame", TYPE_STRING, PROPERTY_HINT_NONE, "")
	_add_new_autoloads()


func _add_credential_settings() -> void:
	for key: String in _CREDENTIAL_SETTINGS:
		var setting_name := "eosg/credentials/" + key
		if not ProjectSettings.has_setting(setting_name):
			ProjectSettings.set_setting(setting_name, "")
		ProjectSettings.set_initial_value(setting_name, "")
		ProjectSettings.set_as_basic(setting_name, true)
		ProjectSettings.add_property_info({
			name = setting_name,
			type = TYPE_STRING,
			hint = PROPERTY_HINT_PASSWORD if key in _SECRET_CREDENTIAL_SETTINGS else PROPERTY_HINT_NONE,
		})


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	remove_export_plugin(_android_export_plugin)


func _enable_plugin() -> void:
	_begin_autoload_action("Add Epic Online Services Godot autoloads")
	for autoload_name: String in _autoloads:
		_add_autoload(autoload_name)
	get_undo_redo().commit_action()
	_save_registered_autoloads()


func _disable_plugin() -> void:
	_begin_autoload_action("Remove Epic Online Services Godot autoloads")
	for autoload_name: String in _autoloads:
		remove_autoload_singleton(autoload_name)
	get_undo_redo().commit_action()
	ProjectSettings.set_setting(_REGISTERED_AUTOLOADS_SETTING, null)
	ProjectSettings.save()


func _add_new_autoloads() -> void:
	if not ProjectSettings.has_setting("autoload/EOSGRuntime"):
		return
	var registered: PackedStringArray = PackedStringArray(ProjectSettings.get_setting(_REGISTERED_AUTOLOADS_SETTING, _AUTOLOADS_BEFORE_3_1))
	var new_autoloads: Array = _autoloads.keys().filter(func(autoload_name: String) -> bool: return not autoload_name in registered)
	if new_autoloads.is_empty():
		return
	_begin_autoload_action("Add Epic Online Services Godot autoloads")
	for autoload_name: String in new_autoloads:
		_add_autoload(autoload_name)
	get_undo_redo().commit_action()
	_save_registered_autoloads()


func _begin_autoload_action(action_name: String) -> void:
	var args: Array = [action_name, UndoRedo.MERGE_DISABLE, ProjectSettings, false]
	if Engine.get_version_info().hex >= 0x040500:
		args.append(false)
	get_undo_redo().callv(&"create_action", args)


func _add_autoload(autoload_name: String) -> void:
	if not ProjectSettings.has_setting("autoload/" + autoload_name):
		add_autoload_singleton(autoload_name, _autoloads[autoload_name])


func _save_registered_autoloads() -> void:
	ProjectSettings.set_setting(_REGISTERED_AUTOLOADS_SETTING, PackedStringArray(_autoloads.keys()))
	ProjectSettings.save()


func _add_setting(setting_name: String, default_value: Variant, type: Variant.Type, hint: PropertyHint, hint_string: String) -> void:
	if not ProjectSettings.has_setting(setting_name):
		ProjectSettings.set_setting(setting_name, default_value)
	ProjectSettings.set_initial_value(setting_name, default_value)
	ProjectSettings.add_property_info({name = setting_name, type = type, hint = hint, hint_string = hint_string})
	ProjectSettings.set_as_basic(setting_name, true)
