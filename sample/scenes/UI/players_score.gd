extends RichTextLabel

const HOST_COLOR := "#6aa0ff"
const GUEST_COLOR := "#ff7a66"
const SEPARATOR := "[color=#6b7480]   —   [/color]"


func _ready() -> void:
	Store.player_score_changed.connect(_on_players_score_changed)
	HMultiplayer.peer_left.connect(_refresh)


func _on_players_score_changed():
	_refresh(0)


func _refresh(left_peer_id: int) -> void:
	text = ""
	if not HMultiplayer.is_active():
		return

	var players: Array = get_tree().get_nodes_in_group(Store.GROUP_PLAYER)
	players.sort_custom(func(a: Player, b: Player): return a.peer_id < b.peer_id)
	var entries: PackedStringArray = []
	for player: Player in players:
		if player.peer_id == left_peer_id or player.is_queued_for_deletion():
			continue
		var display_name := HMultiplayer.get_peer_display_name(player.peer_id)
		if display_name == "":
			display_name = "User"
		var color := HOST_COLOR if player.is_host() else GUEST_COLOR
		entries.append("[color=%s]●[/color] %s  [b]%d[/b]" % [color, str(display_name).replace("[", "[lb]"), player.score])

	text = SEPARATOR.join(entries)
