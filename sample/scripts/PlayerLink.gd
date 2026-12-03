extends Node

signal players_changed
signal partner_mission_changed(mission_id: String)
signal message_received(from_slot: int, kind: String, data: Dictionary)

const DIR := "user://playground/link"
const MAX_SLOTS := 4
const STALE_SECONDS := 4.0
const COLORS := [Color("#2f6fdf"), Color("#d9467a"), Color("#0e9384"), Color("#c2410c")]

var slot := 1
var anonymize := false
var mission_id := ""
var _players := {}
var _timer := 0.0
var _inbox_offset := 0
var _starting := {}
var _disabled := false


func _enter_tree() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	anonymize = has_flag("--anonymize")
	_disabled = has_flag("--no-link")
	var forced := flag_value("--player-slot")
	slot = int(forced) if forced != "" else (MAX_SLOTS if _disabled else _claim_slot())
	FileAccess.open(_inbox_path(slot), FileAccess.WRITE)
	_publish()


func _process(delta: float) -> void:
	if _disabled:
		return
	_timer += delta
	if _timer < 0.5:
		return
	_timer = 0.0
	_publish()
	_scan()
	_read_inbox()


func _exit_tree() -> void:
	if not _disabled:
		DirAccess.remove_absolute(_file_path(slot))


func has_flag(flag: String) -> bool:
	return flag in OS.get_cmdline_user_args() or flag in OS.get_cmdline_args()


func flag_value(prefix: String) -> String:
	for arg in Array(OS.get_cmdline_user_args()) + Array(OS.get_cmdline_args()):
		if arg.begins_with(prefix + "="):
			return arg.substr(prefix.length() + 1)
	return ""


func is_host() -> bool:
	return slot == 1


func color(for_slot := slot) -> Color:
	return COLORS[(for_slot - 1) % COLORS.size()]


func player_title(for_slot := slot) -> String:
	return "Player %d" % for_slot


func display_name(for_slot := slot) -> String:
	if anonymize:
		return player_title(for_slot)
	if for_slot == slot:
		return HAuth.display_name if HAuth.display_name != "" else player_title(for_slot)
	var p: Dictionary = _players.get(for_slot, {})
	var name: String = p.get("name", "")
	return name if name != "" else player_title(for_slot)


func initial(for_slot := slot) -> String:
	var name := display_name(for_slot)
	if anonymize or name.begins_with("Player "):
		return str(for_slot)
	return name.substr(0, 1).to_upper()


func online_slots() -> Array:
	return _players.keys()


func partner_slot() -> int:
	var slots := online_slots()
	slots.sort()
	return slots[0] if slots.size() > 0 else 0


func partner() -> Dictionary:
	var s := partner_slot()
	return _players.get(s, {})


func is_partner_online() -> bool:
	return partner_slot() != 0


func is_partner_signed_in() -> bool:
	return partner().get("product_user_id", "") != ""


func partner_product_user_id() -> String:
	return partner().get("product_user_id", "")


func partner_epic_account_id() -> String:
	return partner().get("epic_account_id", "")


func host() -> Dictionary:
	return _players.get(1, {})


func label_for_user(user_id: String) -> String:
	if user_id == "":
		return "nobody"
	if user_id == HAuth.product_user_id or user_id == HAuth.epic_account_id:
		return "%s (you)" % display_name(slot)
	for s in _players:
		var p: Dictionary = _players[s]
		if user_id == p.get("product_user_id", "") or user_id == p.get("epic_account_id", ""):
			return display_name(s)
	return "another player"


func is_starting(for_slot: int) -> bool:
	return Time.get_ticks_msec() < _starting.get(for_slot, 0)


func next_free_slot() -> int:
	for s in range(1, MAX_SLOTS + 1):
		if s != slot and not _players.has(s):
			return s
	return 0


func launch_player(credential: String) -> int:
	var target := next_free_slot()
	if target == 0:
		return 0
	var args: PackedStringArray = []
	if not OS.has_feature("template"):
		args.append_array(["--path", ProjectSettings.globalize_path("res://")])
	var win := get_window()
	args.append_array(["--position", "%d,%d" % [win.position.x + 48, win.position.y + 48]])
	args.append_array(["--resolution", "%dx%d" % [win.size.x, win.size.y]])
	args.append("--")
	args.append("--player-slot=%d" % target)
	if credential.strip_edges() != "":
		args.append("--devuser=%s" % credential.strip_edges())
	else:
		args.append("--deviceid=%s" % player_title(target))
	if anonymize:
		args.append("--anonymize")
	var pid := OS.create_instance(args)
	if pid > 0:
		_starting[target] = Time.get_ticks_msec() + 20000
		players_changed.emit()
	return pid


func set_mission(id: String) -> void:
	mission_id = id
	_publish()


func send(to_slot: int, kind: String, data := {}) -> void:
	var path := _inbox_path(to_slot)
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify({from = slot, kind = kind, data = data}))


func send_partner(kind: String, data := {}) -> void:
	if is_partner_online():
		send(partner_slot(), kind, data)


func _claim_slot() -> int:
	for s in range(1, MAX_SLOTS + 1):
		if _read_player(s).is_empty():
			return s
	return MAX_SLOTS


func _publish() -> void:
	if _disabled:
		return
	var tmp := _file_path(slot) + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		slot = slot,
		pid = OS.get_process_id(),
		time = Time.get_unix_time_from_system(),
		name = HAuth.display_name,
		product_user_id = HAuth.product_user_id,
		epic_account_id = HAuth.epic_account_id,
		mission = mission_id,
	}))
	f.close()
	DirAccess.rename_absolute(tmp, _file_path(slot))


func _scan() -> void:
	var changed := false
	var old_partner_mission: String = partner().get("mission", "")
	for s in range(1, MAX_SLOTS + 1):
		if s == slot:
			continue
		var p := _read_player(s)
		if p.has("_unreadable"):
			continue
		if p.is_empty():
			if _players.has(s):
				_players.erase(s)
				changed = true
			continue
		if _players.get(s, {}).hash() != p.hash():
			changed = true
		_players[s] = p
		_starting.erase(s)
	if changed:
		players_changed.emit()
		var new_partner_mission: String = partner().get("mission", "")
		if new_partner_mission != old_partner_mission:
			partner_mission_changed.emit(new_partner_mission)


func _read_player(s: int) -> Dictionary:
	var path := _file_path(s)
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {"_unreadable": true}
	var data: Dictionary = json.data
	if Time.get_unix_time_from_system() - float(data.get("time", 0)) > STALE_SECONDS:
		return {}
	if int(data.get("pid", 0)) == OS.get_process_id():
		return {}
	data.erase("time")
	return data


func _read_inbox() -> void:
	var f := FileAccess.open(_inbox_path(slot), FileAccess.READ)
	if f == null:
		return
	if _inbox_offset > f.get_length():
		_inbox_offset = 0
	var lines := read_complete_lines(f, _inbox_offset)
	_inbox_offset = lines.offset
	for line in lines.lines:
		var json := JSON.new()
		if json.parse(line) == OK and json.data is Dictionary:
			var msg: Dictionary = json.data
			message_received.emit(int(msg.get("from", 0)), str(msg.get("kind", "")), msg.get("data", {}))


static func read_complete_lines(f: FileAccess, offset: int) -> Dictionary:
	if offset > f.get_length():
		offset = 0
	f.seek(offset)
	var text := f.get_buffer(f.get_length() - offset).get_string_from_utf8()
	var end := text.rfind("\n")
	if end == -1:
		return {lines = [], offset = offset}
	var consumed := text.substr(0, end + 1)
	return {lines = Array(consumed.split("\n", false)), offset = offset + consumed.to_utf8_buffer().size()}


func _file_path(s: int) -> String:
	return "%s/player_%d.json" % [DIR, s]


func _inbox_path(s: int) -> String:
	return "%s/inbox_%d.txt" % [DIR, s]
