class_name TopBar
extends PanelContainer

signal activity_toggled(on: bool)

const SETUP := preload("res://ui/components/SetupCheck.tscn")

@onready var _chapter: Label = %Chapter
@onready var _mission: Label = %Mission
@onready var _setup_btn: Button = %SetupBtn
@onready var _activity_btn: Button = %ActivityBtn

var _setup: SetupCheck


func _ready() -> void:
	_setup_btn.pressed.connect(_open_setup)
	_activity_btn.toggled.connect(func(on): activity_toggled.emit(on))
	Playground.mission_opened.connect(_on_mission_opened)


func set_activity_visible(on: bool) -> void:
	_activity_btn.set_pressed_no_signal(on)


func _on_mission_opened(mission_id: String) -> void:
	_chapter.text = "%s  /" % MissionCatalog.chapter_of(mission_id).title
	_mission.text = MissionCatalog.mission(mission_id).title


func _open_setup() -> void:
	if _setup == null:
		_setup = SETUP.instantiate()
		add_child(_setup)
	_setup.open_below(_setup_btn)
