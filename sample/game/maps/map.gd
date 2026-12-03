class_name ArenaMap
extends Node2D

const FLOOR_TEXTURE := preload("res://game/art/floor_concrete.jpg")
const FLOOR_SCALE := 0.5

@export var display_name := ""

@onready var _walls: TileMapLayer = $TileMapLayer


#region Built-in methods

func _ready() -> void:
	_add_floor()
	if Store.network:
		Store.network.on_map_ready(self)

#endregion


#region Public methods

func arena_rect() -> Rect2:
	var used := _walls.get_used_rect()
	var tile := Vector2(_walls.tile_set.tile_size)
	return Rect2(Vector2(used.position) * tile, Vector2(used.size) * tile)

#endregion


#region Private methods

func _add_floor() -> void:
	var rect := arena_rect()
	var floor_sprite := Sprite2D.new()
	floor_sprite.name = "Floor"
	floor_sprite.texture = FLOOR_TEXTURE
	floor_sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_sprite.centered = false
	floor_sprite.region_enabled = true
	floor_sprite.region_rect = Rect2(Vector2.ZERO, rect.size / FLOOR_SCALE)
	floor_sprite.scale = Vector2.ONE * FLOOR_SCALE
	floor_sprite.position = rect.position
	add_child(floor_sprite)
	move_child(floor_sprite, 0)

#endregion
