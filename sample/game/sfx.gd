class_name Sfx
extends RefCounted

const SHOT := preload("res://game/audio/tank_shot.wav")
const HIT := preload("res://game/audio/tank_hit.wav")
const EXPLODE := preload("res://game/audio/tank_explode.wav")


static func play_at(parent: Node, stream: AudioStream, at: Vector2, volume_db := 0.0) -> void:
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.94, 1.06)
	player.finished.connect(player.queue_free)
	parent.add_child(player)
	player.global_position = at
	player.play()
