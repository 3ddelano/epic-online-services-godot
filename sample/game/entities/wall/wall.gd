extends StaticBody2D

const BORDER_TEXTURE := preload("res://game/art/wall_steel.png")
const BLOCK_TEXTURE := preload("res://game/art/wall_crate.png")

@onready var _sprite: Sprite2D = $Sprite2D


#region Built-in methods

func _ready() -> void:
	_sprite.texture = BORDER_TEXTURE if _is_on_border() else BLOCK_TEXTURE

#endregion


#region Private methods

func _is_on_border() -> bool:
	var layer := get_parent() as TileMapLayer
	if layer == null:
		return true
	var cell := layer.local_to_map(position)
	var used := layer.get_used_rect()
	return cell.x == used.position.x or cell.y == used.position.y \
		or cell.x == used.end.x - 1 or cell.y == used.end.y - 1

#endregion
