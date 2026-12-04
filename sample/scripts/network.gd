class_name MyNetwork
extends Node2D

signal game_shown
signal game_hidden

enum Maps { Margao, Bellandur, NewYork }

const MAP_ATTRIBUTE_KEY = "LEVEL"


const PLAYER = preload("res://game/entities/player/player.tscn")
const MAP_BELLANDUR = preload("res://game/maps/map_bellandur.tscn")
const MAP_MARGAO = preload("res://game/maps/map_margao.tscn")
const MAP_NEW_YORK = preload("res://game/maps/map_new_york.tscn")
const HUD_BAR_HEIGHT = 52.0
const ARENA_MARGIN = 16.0
const ARENA_BACKGROUND = Color("#2a2d31")


@onready var _player_spawner: MultiplayerSpawner = $Game/PlayerSpawner
@onready var _network_spawn: Node2D = $Game/NetworkSpawn
@onready var _mc: Control = $"../Shell"
@onready var _canvas_layer: CanvasLayer = $Game/CanvasLayer
@onready var _map_name: Label = %MapName


var _map: ArenaMap

func _ready() -> void:
	Store.network = self
	_player_spawner.spawn_function = _spawn_player
	_mc.show()
	_canvas_layer.hide()
	for control in _canvas_layer.get_children():
		Appearance.follow_theme(control)
	get_viewport().size_changed.connect(_fit_arena)
	HMultiplayer.peer_joined.connect(_on_peer_joined)
	HMultiplayer.peer_left.connect(_on_peer_left)


func start_game(map: Maps):
	print("Starting game: map=%s" % Maps.find_key(map))
	_spawn_map(map)
	_spawn_player_for(1)
	for peer_id in HMultiplayer.get_peer_ids():
		_spawn_player_for(peer_id)


func on_map_ready(map: ArenaMap) -> void:
	_map = map
	_map_name.text = map.display_name.to_upper()
	_fit_arena()
	_show_map()


@rpc("any_peer", "call_local", "reliable")
func add_score(peer_id: int, amt: int):
	var player = _network_spawn.get_node(str(peer_id))
	if player:
		player.score += amt
	Store.player_score_changed.emit()



func _spawn_player_for(peer_id: int):
	_player_spawner.spawn({peer_id = peer_id, puid = HMultiplayer.get_peer_user_id(peer_id)})


func _on_peer_joined(peer_id: int):
	print("Peer joined: peer_id=%s" % peer_id)
	if HMultiplayer.is_host() and _map:
		_spawn_player_for(peer_id)


func _on_peer_left(peer_id: int):
	print("Peer left: peer_id=%s" % peer_id)
	if HMultiplayer.is_host():
		_remove_player_by_peer_id(peer_id)


func _spawn_map(map: Maps):
	var map_node = null
	match map:
		Maps.Margao:
			map_node = MAP_MARGAO.instantiate()
		Maps.Bellandur:
			map_node = MAP_BELLANDUR.instantiate()
		Maps.NewYork:
			map_node = MAP_NEW_YORK.instantiate()
	if map_node:
		_network_spawn.add_child(map_node, true)


func _spawn_player(data: Dictionary):
	var peer_id = data.peer_id
	var puid = data.puid
	
	var player: Player = PLAYER.instantiate()
	player.name = str(peer_id)
	player.peer_id = peer_id
	player.puid = puid
	
	player.position = _network_spawn.to_local(_get_player_spawn_point().global_position)
	player.died.connect(_on_player_died)
	
	return player


func _remove_player_by_peer_id(peer_id: int):
	var players = get_tree().get_nodes_in_group(Store.GROUP_PLAYER)
	for player: Player in players:
		if player.peer_id == peer_id:
			player.queue_free()


func _on_player_died(player: Player, _killing_peer_id: int):
	if player.is_multiplayer_authority():
		print("Respawning player: peer_id=%s, puid=%s" % [player.peer_id, player.puid])
		player.global_position = _get_random_spawn_point().global_position
		player.health = 100


func _show_map():
	if _canvas_layer.visible:
		return
	show()
	_mc.hide()
	$"../Background".color = ARENA_BACKGROUND
	_canvas_layer.show()
	_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
	game_shown.emit()


func leave_game():
	for child in _network_spawn.get_children():
		_network_spawn.remove_child(child)
		child.queue_free()
	_map = null
	hide()
	_canvas_layer.hide()
	_mc.show()
	_set_orientation(DisplayServer.SCREEN_SENSOR)
	game_hidden.emit()


func _set_orientation(orientation: DisplayServer.ScreenOrientation) -> void:
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(orientation)


func _fit_arena() -> void:
	if not is_instance_valid(_map):
		return
	var view := get_viewport_rect().size
	var top := HUD_BAR_HEIGHT + ARENA_MARGIN
	var available := Vector2(view.x - ARENA_MARGIN * 2.0, view.y - top - ARENA_MARGIN)
	var arena := _map.arena_rect()
	var fit := minf(available.x / arena.size.x, available.y / arena.size.y)
	_network_spawn.scale = Vector2.ONE * fit
	_network_spawn.position = Vector2(ARENA_MARGIN, top) + (available - arena.size * fit) / 2.0 - arena.position * fit


func _get_random_spawn_point() -> Node2D:
	var map = get_tree().get_nodes_in_group(Store.GROUP_MAP)[0]
	var total_spawn_points = map.get_node("SpawnPoints").get_child_count()
	return map.get_node("SpawnPoints").get_child(randi_range(0, total_spawn_points - 1))
	
	
func _get_player_spawn_point() -> Node2D:
	var map = get_tree().get_nodes_in_group(Store.GROUP_MAP)[0]
	var total_spawn_points = map.get_node("SpawnPoints").get_child_count()
	var idx = get_tree().get_nodes_in_group(Store.GROUP_PLAYER).size() % total_spawn_points
	return map.get_node("SpawnPoints").get_child(idx)
