class_name Player
extends CharacterBody2D


signal health_changed
signal died(player, killing_peer_id: int)


const SPEED = 180.0
const SHOOT_COOLDOWN = 0.3
const BULLET = preload("res://game/entities/bullet/bullet.tscn")
const HULL_TURN_SPEED = 12.0
const TEAM_TEXTURES = {
	true: ["res://game/art/tank_hull_blue.png", "res://game/art/tank_turret_blue.png"],
	false: ["res://game/art/tank_hull_red.png", "res://game/art/tank_turret_red.png"],
}


var peer_id: int
var puid: String

var score = 0
var health = 100
var shoot_cooldown = SHOOT_COOLDOWN

@onready var _gun_container: Node2D = %GunContainer
@onready var _muzzle: Node2D = %Muzzle
@onready var _hull: Sprite2D = $Hull
@onready var _shadow: Sprite2D = $Shadow
@onready var _turret: Sprite2D = $GunContainer/Turret
@onready var _tag: Label = $Tag

#region Built-in methods

func _enter_tree() -> void:
	set_multiplayer_authority(peer_id)


func _ready() -> void:
	Store.player_score_changed.emit()
	var paths: Array = TEAM_TEXTURES[is_host()]
	var hull: Texture2D = load(paths[0])
	_hull.texture = hull
	_shadow.texture = hull
	_turret.texture = load(paths[1])
	_tag.text = "P1" if is_host() else "P2"


func _process(_delta: float) -> void:
	_shadow.rotation = _hull.rotation


func _physics_process(delta: float) -> void:
	if not multiplayer.has_multiplayer_peer() or not is_multiplayer_authority(): return
	
	_handle_move(delta)
	_handle_gun_rotation()
	
	if shoot_cooldown > -0.1:
		shoot_cooldown -= delta
	
	if not Store.is_mobile:
		if Input.is_action_pressed(&"shoot") && shoot_cooldown <= 0:
			_handle_shoot()
	else:
		if Store.shoot_joystick.get_deadzoned_vector().length_squared() > 0.1 && shoot_cooldown <= 0:
			_handle_shoot()

#endregion


#region Public methods

func is_host() -> bool:
	return peer_id == 1


@rpc("any_peer", "call_local", "reliable")
func take_damage(amt: int, owner_peer_id: int):
	health = max(0, health - amt)
	health_changed.emit()
	if health == 0:
		explode.rpc()
		died.emit(self, owner_peer_id)
		Store.network.add_score.rpc(owner_peer_id, 10)


@rpc("call_local", "reliable")
func shoot(owner_peer_id: int, owner_puid: String, bname: String):
	var bullet: Bullet = BULLET.instantiate()
	bullet.owner_peer_id = owner_peer_id
	bullet.owner_puid = owner_puid
	bullet.name = bname
	bullet.set_multiplayer_authority(owner_peer_id)
	get_parent().add_child(bullet)
	bullet.global_transform = _muzzle.global_transform
	Sfx.play_at(get_parent(), Sfx.SHOT, _muzzle.global_position, -6.0)


@rpc("any_peer", "call_local", "reliable")
func explode():
	Sfx.play_at(get_parent(), Sfx.EXPLODE, global_position)

#endregion


#region Private methods

func _handle_move(delta: float):
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		_hull.rotation = lerp_angle(_hull.rotation, direction.angle(), minf(1.0, HULL_TURN_SPEED * delta))


func _handle_gun_rotation():
	if not Store.is_mobile:
		if _is_mouse_in_window():
			_gun_container.look_at(get_global_mouse_position())
	else:
		var aim := Store.shoot_joystick.get_deadzoned_vector()
		if aim != Vector2.ZERO:
			_gun_container.look_at(global_position + aim)


func _is_mouse_in_window() -> bool:
	var window := get_window()
	return Rect2i(window.position, window.size).has_point(DisplayServer.mouse_get_position())


func _handle_shoot():
	shoot_cooldown = SHOOT_COOLDOWN
	var bname = str(peer_id) + "_" + str(randi_range(1000, 9999))
	shoot.rpc(peer_id, puid, bname)

#endregion
