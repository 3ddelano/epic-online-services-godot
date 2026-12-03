class_name ChapterLine
extends VBoxContainer

signal mission_selected(mission_id: String)

const STOP := preload("res://ui/components/TransitStop.tscn")

var chapter: Dictionary
var expanded := false:
	set(value):
		expanded = value
		if is_node_ready():
			%Stops.visible = expanded

@onready var _header: Button = %Header
@onready var _swatch: Swatch = %Swatch
@onready var _title: Label = %Title
@onready var _count: Label = %Count
@onready var _stops: VBoxContainer = %Stops


func _ready() -> void:
	_header.pressed.connect(func(): expanded = not expanded)
	_stops.visible = expanded


func setup(p_chapter: Dictionary) -> void:
	chapter = p_chapter
	_swatch.fill = chapter.color
	_title.text = chapter.title
	_header.tooltip_text = "Show or hide the %s missions" % chapter.title
	for child in _stops.get_children():
		child.queue_free()
	var missions: Array = chapter.missions
	for i in missions.size():
		var stop: TransitStop = STOP.instantiate()
		stop.mission_id = missions[i].id
		stop.text = missions[i].title
		stop.line_color = chapter.color
		stop.first = i == 0
		stop.last = i == missions.size() - 1
		stop.name = missions[i].id
		stop.pressed.connect(func(): mission_selected.emit(stop.mission_id))
		_stops.add_child(stop)
	refresh()


func filter(query: String) -> Array:
	var matches: Array = []
	for stop: TransitStop in _stops.get_children():
		var m := MissionCatalog.mission(stop.mission_id)
		var hay := ("%s %s %s" % [m.title, " ".join(m.interfaces), chapter.title]).to_lower()
		var hit := query == "" or query.to_lower() in hay
		stop.visible = hit
		if hit and query != "":
			matches.append(stop.mission_id)
	visible = query == "" or matches.size() > 0
	if query != "":
		expanded = matches.size() > 0
	return matches


func refresh() -> void:
	var done := Playground.chapter_done_count(chapter)
	var total: int = chapter.missions.size()
	var needs := ""
	if chapter.id == "store":
		needs = MissionCatalog.NEEDS.store.short
	_count.text = needs if needs != "" and done == 0 else "%d / %d" % [done, total]
	for stop: TransitStop in _stops.get_children():
		var m := MissionCatalog.mission(stop.mission_id)
		var live: Vector2i = Playground.live_progress.get(stop.mission_id, Vector2i(-1, -1))
		if stop.mission_id == Playground.current_mission:
			stop.state = TransitStop.State.CURRENT
			stop.note = "%d of %d" % [live.x, live.y] if live.y > 0 and not Playground.is_done(stop.mission_id) else ""
		elif Playground.is_done(stop.mission_id):
			stop.state = TransitStop.State.DONE
			stop.note = ""
		elif not Playground.is_available_here(m) or m.get("needs", "") in ["portal", "store"]:
			stop.state = TransitStop.State.OFF
			stop.note = MissionCatalog.NEEDS[m.needs].short
		else:
			stop.state = TransitStop.State.TODO
			stop.note = "2P" if m.get("players", 1) > 1 else ""
