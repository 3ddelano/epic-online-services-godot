extends Node

signal entry_added(entry: Dictionary)
signal entry_updated(entry: Dictionary)
signal cleared

const MAX_ENTRIES := 200
const DIR := "user://playground"
const IGNORED_SIGNALS := [
	"script_changed",
	"property_list_changed",
	"logging_interface_callback",
	"rtc_audio_audio_before_render",
	"rtc_audio_audio_before_send",
	"rtc_interface_room_statistics_updated",
	"ui_interface_memory_monitor_callback",
	"rtc_data_data_received",
]
const DETAIL_KEYS := ["lobby_id", "session_name", "current_status", "status", "room_name", "speaking", "invite_id", "custom_invite_id", "payload", "response", "achievement_id", "stat_name", "data_length"]

var show_sdk_log := false:
	set(value):
		show_sdk_log = value
		if value and not HPlatform.log_msg.is_connected(_on_sdk_log):
			HPlatform.log_msg.connect(_on_sdk_log)
		elif not value and HPlatform.log_msg.is_connected(_on_sdk_log):
			HPlatform.log_msg.disconnect(_on_sdk_log)
var entries: Array[Dictionary] = []
var _hex := RegEx.create_from_string("[0-9a-fA-F]{32}")
var _next_id := 0
var _own_file: FileAccess
var _remote_offsets := {}
var _poll_timer := 0.0


func _ready() -> void:
	if PlayerLink.file_link:
		DirAccess.make_dir_recursive_absolute(DIR)
		_own_file = FileAccess.open(_path_for(PlayerLink.slot), FileAccess.WRITE)
	PlayerLink.slot_changed.connect(_on_slot_changed)
	for s in IEOS.get_signal_list():
		var signal_name: String = s.name
		if signal_name in IGNORED_SIGNALS or s.args.size() != 1:
			continue
		IEOS.connect(signal_name, _on_notification.bind(signal_name))
	PlayerLink.players_changed.connect(_on_players_changed)


func _process(delta: float) -> void:
	_poll_timer += delta
	if _poll_timer < 0.25:
		return
	_poll_timer = 0.0
	for slot in PlayerLink.online_slots():
		if not PlayerLink.is_remote(slot):
			_read_remote(slot)


func track(request: EOSGRequest, call_name: String, detail := "") -> EOSGRequest:
	var entry := _add({kind = "request", name = call_name, status = "pending", detail = detail})
	var started := Time.get_ticks_msec()
	var finish := func(ret: Dictionary):
		var code: int = ret.get("result_code", EOS.Result.UnexpectedError)
		entry.status = "ok" if EOS.is_success(code) else "error"
		entry.result = EOS.result_str(code)
		entry.ms = Time.get_ticks_msec() - started
		_update(entry)
	if request.is_done():
		finish.call(request.get_result())
	else:
		request.completed.connect(finish, CONNECT_ONE_SHOT)
	return request


func note(title: String, detail := "", status := "info") -> void:
	_add({kind = "note", name = title, status = status, detail = detail})


func record_result(call_name: String, code: int, detail := "") -> void:
	_add({kind = "request", name = call_name, status = "ok" if EOS.is_success(code) else "error", result = EOS.result_str(code), detail = detail})


func clear() -> void:
	entries.clear()
	cleared.emit()


func event_name(signal_name: String) -> String:
	var name := signal_name.trim_suffix("_callback")
	var idx := name.find("_interface_")
	if idx != -1:
		return name.substr(idx + "_interface_".length())
	for prefix in ["rtc_audio_", "rtc_data_"]:
		if name.begins_with(prefix):
			return name.substr(prefix.length())
	return name


func summarize(data: Variant, signal_name := "") -> String:
	if not data is Dictionary:
		return ""
	var parts: PackedStringArray = []
	for key in data:
		var key_name := str(key)
		var value = data[key]
		if value == null:
			continue
		if (key_name.ends_with("user_id") or key_name.ends_with("account_id")) and value is String and value != "":
			parts.append("%s: {u:%s}" % [key_name.trim_suffix("_user_id").trim_suffix("_account_id"), value])
		elif key_name in ["current_status", "prev_status"] and value is int:
			var names: Dictionary = EOS.LoginStatus if "login_status" in signal_name else (EOS.Lobby.LobbyMemberStatus if "lobby_member_status" in signal_name else {})
			var label = names.find_key(value)
			parts.append("%s: %s" % [key_name.trim_suffix("_status"), label if label != null else str(value)])
		elif key_name in DETAIL_KEYS:
			parts.append("%s: %s" % [key_name, _short(value)])
		if parts.size() >= 3:
			break
	return " · ".join(parts)


func render(text: String) -> String:
	var re := RegEx.create_from_string("\\{u:([^}]*)\\}")
	var out := text
	for m in re.search_all(text):
		out = out.replace(m.get_string(0), PlayerLink.label_for_user(m.get_string(1)))
	return out


func _on_sdk_log(msg: EOS.Logging.LogMessage) -> void:
	var level: String = str(EOS.Logging.LogLevel.find_key(msg.level))
	var text := _hex.sub(msg.message, "…", true)
	if PlayerLink.anonymize:
		for s in [PlayerLink.slot] + PlayerLink.online_slots():
			var real: String = HAuth.display_name if s == PlayerLink.slot else str(PlayerLink.partner().get("name", ""))
			if real != "":
				text = text.replace(real, PlayerLink.player_title(s))
	_add({kind = "log", name = str(msg.category), status = "log", result = level, detail = text}, false)


func _on_notification(data: Variant, signal_name: String) -> void:
	_add({kind = "event", name = event_name(signal_name), status = "event", detail = summarize(data, signal_name)})


func _short(value: Variant) -> String:
	var text := str(value)
	if text.length() > 18:
		return text.substr(0, 8) + "…"
	return text


func _add(fields: Dictionary, shared := true) -> Dictionary:
	var entry := fields.duplicate()
	entry.id = "%d-%d" % [PlayerLink.slot, _next_id]
	entry.slot = PlayerLink.slot
	entry.time = Time.get_unix_time_from_system()
	entry.ms = entry.get("ms", -1)
	_next_id += 1
	_insert(entry)
	if shared:
		_write(entry)
	return entry


func _update(entry: Dictionary) -> void:
	entry_updated.emit(entry)
	_write(entry)


func _insert(entry: Dictionary) -> void:
	entries.append(entry)
	if entries.size() > MAX_ENTRIES:
		entries.pop_front()
	entry_added.emit(entry)


func _write(entry: Dictionary) -> void:
	if _own_file:
		_own_file.store_line(JSON.stringify(entry))
		_own_file.flush()


func _on_slot_changed() -> void:
	if PlayerLink.file_link:
		_own_file = FileAccess.open(_path_for(PlayerLink.slot), FileAccess.WRITE)


func _path_for(slot: int) -> String:
	return "%s/activity_%d.jsonl" % [DIR, slot]


func _on_players_changed() -> void:
	for slot in _remote_offsets.keys():
		if not slot in PlayerLink.online_slots():
			_remote_offsets.erase(slot)


func _read_remote(slot: int) -> void:
	var path := _path_for(slot)
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var chunk := PlayerLink.read_complete_lines(f, maxi(0, _remote_offsets.get(slot, 0)))
	_remote_offsets[slot] = chunk.offset
	for line in chunk.lines:
		var json := JSON.new()
		if json.parse(line) != OK or not json.data is Dictionary:
			continue
		var entry: Dictionary = json.data
		entry.slot = int(entry.get("slot", slot))
		var existing := _find(entry.id)
		if existing.is_empty():
			_insert(entry)
		else:
			existing.merge(entry, true)
			entry_updated.emit(existing)


func _find(id: String) -> Dictionary:
	for i in range(entries.size() - 1, -1, -1):
		if entries[i].id == id:
			return entries[i]
	return {}
