class_name TransitSidebar
extends PanelContainer

signal mission_selected(mission_id: String)

const LINE := preload("res://ui/components/ChapterLine.tscn")

@onready var _chapters: VBoxContainer = %Chapters
@onready var _count: Label = %Count
@onready var _scroll: ScrollContainer = %Scroll
@onready var _theme_btn: Button = %ThemeBtn


func _ready() -> void:
	for chapter in MissionCatalog.CHAPTERS:
		var line: ChapterLine = LINE.instantiate()
		line.name = chapter.id
		_chapters.add_child(line)
		line.setup(chapter)
		line.mission_selected.connect(func(id): mission_selected.emit(id))
	Playground.progress_changed.connect(refresh)
	_theme_btn.pressed.connect(Appearance.cycle)
	Appearance.changed.connect(_refresh_theme_button)
	_refresh_theme_button()
	Playground.mission_opened.connect(_on_mission_opened)
	refresh()


func _refresh_theme_button() -> void:
	_theme_btn.icon = load("res://ui/icons/theme_%s.tres" % Appearance.mode_name().to_lower())
	_theme_btn.tooltip_text = "Appearance: %s. Click to change." % Appearance.mode_name()


func refresh() -> void:
	_count.text = "%d / %d" % [Playground.done_count(), Playground.total_count()]
	for line: ChapterLine in _chapters.get_children():
		line.refresh()


func _on_mission_opened(mission_id: String) -> void:
	var chapter := MissionCatalog.chapter_of(mission_id)
	for line: ChapterLine in _chapters.get_children():
		line.expanded = line.chapter.id == chapter.id
	refresh()
	await get_tree().process_frame
	var line: ChapterLine = _chapters.get_node_or_null(NodePath(chapter.id))
	if line:
		var stop := line.get_node_or_null("%Stops/" + mission_id) as Control
		if stop:
			_scroll.ensure_control_visible(stop)
