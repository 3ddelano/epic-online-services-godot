# Copyright (c) 2023-present Delano Lourenco
# https://github.com/3ddelano/epic-online-services-godot/
# MIT License
## Runtime controller for Epic Online Services. This is available as the EOSGRuntime autoload.
class_name EOSGRuntime_
extends Node


## The Product User ID of the most recent logged in user.
var local_product_user_id: String

## The Epic Account ID of the most recent logged in user.
var local_epic_account_id: String


func _ready() -> void:
	IEOS.auth_interface_login_callback.connect(_on_auth_user_logged_in)
	IEOS.auth_interface_link_account_callback.connect(_on_auth_user_logged_in)
	IEOS.auth_interface_logout_callback.connect(_on_auth_user_logged_out)

	IEOS.connect_interface_login_callback.connect(_on_connect_user_logged_in)
	IEOS.connect_interface_create_user_callback.connect(_on_connect_user_logged_in)
	IEOS.connect_interface_logout_callback.connect(_on_connect_user_logged_out)


func _on_auth_user_logged_in(data: Dictionary):
	if EOS.is_success(data) and data.local_user_id != "":
		local_epic_account_id = data.local_user_id


func _on_auth_user_logged_out(data: Dictionary):
	if EOS.is_success(data) and data.local_user_id == local_epic_account_id:
		local_epic_account_id = ""


func _on_connect_user_logged_in(data: Dictionary):
	if EOS.is_success(data) and data.local_user_id != "":
		local_product_user_id = data.local_user_id


func _on_connect_user_logged_out(data: Dictionary):
	if EOS.is_success(data) and data.local_user_id == local_product_user_id:
		local_product_user_id = ""


func _process(_delta: float):
	IEOS.tick()
