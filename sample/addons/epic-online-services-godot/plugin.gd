# Copyright (c) 2023-present Delano Lourenco
# https://github.com/3ddelano/epic-online-services-godot/
# MIT License
@tool
extends EditorPlugin

var _export_plugin: EditorExportPlugin = preload("res://addons/epic-online-services-godot/export_plugin.gd").new()
var _android_export_plugin: EditorExportPlugin = preload("res://addons/epic-online-services-godot/android_export_plugin.gd").new()

const _CREDENTIAL_SETTINGS: Array[String] = ["product_name", "product_version", "product_id", "sandbox_id", "deployment_id", "client_id", "client_secret", "encryption_key"]
const _SECRET_CREDENTIAL_SETTINGS: Array[String] = ["client_secret", "encryption_key"]


func _enter_tree() -> void:
	add_export_plugin(_export_plugin)
	add_export_plugin(_android_export_plugin)
	_add_credential_settings()
	_add_setting("eosg/multiplayer/transport", 0, TYPE_INT, PROPERTY_HINT_ENUM, "ENet,EOS")
	_add_setting("eosg/multiplayer/enet_port", 7777, TYPE_INT, PROPERTY_HINT_RANGE, "1,65535")
	_add_setting("eosg/multiplayer/eos_socket_name", "EOSGGame", TYPE_STRING, PROPERTY_HINT_NONE, "")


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
	add_autoload_singleton("EOSGRuntime", "res://addons/epic-online-services-godot/runtime.gd")
	add_autoload_singleton("HPlatform", "res://addons/epic-online-services-godot/heos/hplatform.gd")
	add_autoload_singleton("HAuth", "res://addons/epic-online-services-godot/heos/hauth.gd")
	add_autoload_singleton("HAchievements", "res://addons/epic-online-services-godot/heos/hachievements.gd")
	add_autoload_singleton("HFriends", "res://addons/epic-online-services-godot/heos/hfriends.gd")
	add_autoload_singleton("HStats", "res://addons/epic-online-services-godot/heos/hstats.gd")
	add_autoload_singleton("HLeaderboards", "res://addons/epic-online-services-godot/heos/hleaderboards.gd")
	add_autoload_singleton("HLobbies", "res://addons/epic-online-services-godot/heos/hlobbies.gd")
	add_autoload_singleton("HP2P", "res://addons/epic-online-services-godot/heos/hp2p.gd")
	add_autoload_singleton("HSessions", "res://addons/epic-online-services-godot/heos/hsessions.gd")
	add_autoload_singleton("HPresence", "res://addons/epic-online-services-godot/heos/hpresence.gd")
	add_autoload_singleton("HStorage", "res://addons/epic-online-services-godot/heos/hstorage.gd")
	add_autoload_singleton("HMultiplayer", "res://addons/epic-online-services-godot/heos/hmultiplayer.gd")
	add_autoload_singleton("HEcom", "res://addons/epic-online-services-godot/heos/hecom.gd")
	add_autoload_singleton("HUI", "res://addons/epic-online-services-godot/heos/hui.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton("EOSGRuntime")
	remove_autoload_singleton("HPlatform")
	remove_autoload_singleton("HAuth")
	remove_autoload_singleton("HAchievements")
	remove_autoload_singleton("HFriends")
	remove_autoload_singleton("HStats")
	remove_autoload_singleton("HLeaderboards")
	remove_autoload_singleton("HLobbies")
	remove_autoload_singleton("HP2P")
	remove_autoload_singleton("HSessions")
	remove_autoload_singleton("HPresence")
	remove_autoload_singleton("HStorage")
	remove_autoload_singleton("HMultiplayer")
	remove_autoload_singleton("HEcom")
	remove_autoload_singleton("HUI")


func _add_setting(setting_name: String, default_value: Variant, type: Variant.Type, hint: PropertyHint, hint_string: String) -> void:
	if not ProjectSettings.has_setting(setting_name):
		ProjectSettings.set_setting(setting_name, default_value)
	ProjectSettings.set_initial_value(setting_name, default_value)
	ProjectSettings.add_property_info({name = setting_name, type = type, hint = hint, hint_string = hint_string})
	ProjectSettings.set_as_basic(setting_name, true)
