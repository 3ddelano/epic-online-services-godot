extends Node

signal mission_opened(mission_id: String)
signal progress_changed

const PROGRESS_PATH := "user://playground/progress.cfg"

var current_mission := ""
var platform_ready := false
var shutting_down := false
var sdk_version := ""
var live_progress := {}
var _done := {}


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PROGRESS_PATH) == OK:
		for id in cfg.get_value("progress", "done", []):
			_done[id] = true


func open(mission_id: String) -> void:
	if MissionCatalog.mission(mission_id).is_empty():
		return
	current_mission = mission_id
	PlayerLink.set_mission(mission_id)
	mission_opened.emit(mission_id)


func is_done(mission_id: String) -> bool:
	return _done.has(mission_id)


func set_live_progress(mission_id: String, done: int, total: int) -> void:
	live_progress[mission_id] = Vector2i(done, total)
	progress_changed.emit()


func mark_done(mission_id: String) -> void:
	if _done.has(mission_id):
		return
	_done[mission_id] = true
	if PlayerLink.is_host() and not PlayerLink.has_flag("--no-link"):
		var cfg := ConfigFile.new()
		cfg.set_value("progress", "done", _done.keys())
		cfg.save(PROGRESS_PATH)
	progress_changed.emit()


func reset_progress() -> void:
	_done.clear()
	live_progress.clear()
	DirAccess.remove_absolute(PROGRESS_PATH)
	progress_changed.emit()


func done_count() -> int:
	return _done.size()


func total_count() -> int:
	return MissionCatalog.all_ids().size()


func chapter_done_count(chapter: Dictionary) -> int:
	var n := 0
	for m in chapter.missions:
		if _done.has(m.id):
			n += 1
	return n


func next_mission(mission_id: String) -> String:
	var ids := MissionCatalog.all_ids()
	var i := ids.find(mission_id)
	return ids[(i + 1) % ids.size()] if i != -1 else ids[0]


func first_open_mission() -> String:
	for id in MissionCatalog.all_ids():
		if not _done.has(id):
			return id
	return MissionCatalog.all_ids()[0]


func is_available_here(mission: Dictionary) -> bool:
	match mission.get("needs", ""):
		"overlay":
			return OS.get_name() == "Windows"
		"egs", "anticheat":
			return false
	return true
