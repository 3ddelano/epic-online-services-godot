extends Node


@warning_ignore("unused_signal")
signal player_score_changed


const GAME_SOCKET_NAME = "EOSGSAMPLE"
const GROUP_PLAYER = "GRP_PLAYER"
const GROUP_MAP = "GRP_MAP"

var display_name = ""

var _main_node: Control
var network: MyNetwork
var current_lobby: HLobby
var shoot_joystick: TouchScreenJoystick


@onready var is_mobile := OS.get_name() in ["iOS", "Android"]


func get_new_random(arr: Array, cur = null):
	if arr.size() == 1:
		return arr[0]
	
	var new_elm = arr.pick_random()
	while cur != null and cur == new_elm:
		new_elm = arr.pick_random()
	return new_elm
