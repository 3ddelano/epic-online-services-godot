class_name Sfx
extends RefCounted

const SHOT := "res://game/audio/tank_shot.wav"
const HIT := "res://game/audio/tank_hit.wav"
const EXPLODE := "res://game/audio/tank_explode.wav"


static func play_at(parent: Node, stream_path: String, at: Vector2, volume_db := 0.0) -> void:
	var player := AudioStreamPlayer2D.new()
	player.stream = load(stream_path)
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.94, 1.06)
	player.finished.connect(player.queue_free)
	parent.add_child(player)
	player.global_position = at
	player.play()
