# Copyright (c) 2023-present Delano Lourenco
# https://github.com/3ddelano/epic-online-services-godot/
# MIT License
## Runtime controller for Epic Online Services. This is available as the EOSGRuntime autoload. It ticks EOS every frame, also while the scene tree is paused.
class_name EOSGRuntime_
extends Node


## The Product User ID of the most recent logged in user.
var local_product_user_id: String

## The Epic Account ID of the most recent logged in user.
var local_epic_account_id: String


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	IEOS.auth_interface_login_status_changed.connect(_on_auth_login_status_changed)
	IEOS.connect_interface_login_status_changed.connect(_on_connect_login_status_changed)


func _on_auth_login_status_changed(data: Dictionary) -> void:
	if data.current_status == EOS.LoginStatus.LoggedIn:
		local_epic_account_id = data.local_user_id
	elif data.local_user_id == local_epic_account_id:
		local_epic_account_id = ""


func _on_connect_login_status_changed(data: Dictionary) -> void:
	if data.current_status == EOS.LoginStatus.LoggedIn:
		local_product_user_id = data.local_user_id
	elif data.local_user_id == local_product_user_id:
		local_product_user_id = ""


func _process(_delta: float) -> void:
	IEOS.tick()
