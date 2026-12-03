extends RichTextLabel

const HOST_COLOR := "#6aa0ff"
const GUEST_COLOR := "#ff7a66"
const SEPARATOR := "[color=#6b7480]   —   [/color]"


func _ready() -> void:
	Store.player_score_changed.connect(_on_players_score_changed)


func _on_players_score_changed():
	text = ""
	if not Store.current_lobby:
		return

	var players: Array = get_tree().get_nodes_in_group(Store.GROUP_PLAYER)
	players.sort_custom(func(a: Player, b: Player): return a.peer_id < b.peer_id)
	var entries: PackedStringArray = []
	for player: Player in players:
		var mem = Store.current_lobby.get_member_by_product_user_id(player.puid)
		if not mem: continue
		var display_name_attr = mem.get_attribute(MyNetwork.USERNAME_ATTRIBUTE_KEY)
		var display_name = "User"
		if display_name_attr:
			display_name = display_name_attr.value
		var color := HOST_COLOR if player.is_host() else GUEST_COLOR
		entries.append("[color=%s]●[/color] %s  [b]%d[/b]" % [color, str(display_name).replace("[", "[lb]"), player.score])

	text = SEPARATOR.join(entries)
