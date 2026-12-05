extends Node

var lobby: HLobby
var session: HSession
var member: HLobbyMember
var product_user_id: String
var other_product_user_id: String
var room_name: String
var samples: PackedInt32Array
var init_opts: EOS.Platform.InitializeOptions
var modification: EOSGLobbyModification


func connect_to(_address: String) -> void:
	pass


func unlock_soundtrack() -> void:
	pass


func add_coins(_amount: int) -> void:
	pass


func show_invite(_invite_id: String, _player_count: int) -> void:
	pass
