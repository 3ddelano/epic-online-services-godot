class_name TopBar
extends PanelContainer

signal activity_pressed
signal menu_pressed

const SETUP := preload("res://ui/components/SetupCheck.tscn")

@onready var _menu_btn: Button = %MenuBtn
@onready var _chapter: Label = %Chapter
@onready var _mission: Label = %Mission
@onready var _pill: PlayerPill = %PlayerPill
@onready var _setup_btn: Button = %SetupBtn
@onready var _activity_btn: Button = %ActivityBtn
@onready var _badge: Label = %Badge
@onready var _margin: MarginContainer = $Margin

var _setup: SetupCheck


func _ready() -> void:
	_setup_btn.pressed.connect(_open_setup)
	_activity_btn.pressed.connect(func(): activity_pressed.emit())
	_menu_btn.pressed.connect(func(): menu_pressed.emit())
	Playground.mission_opened.connect(_on_mission_opened)
	set_badge(0)


func set_layout(compact: bool, sidebar_visible: bool) -> void:
	_menu_btn.visible = not sidebar_visible
	_chapter.visible = not compact
	_pill.compact = compact
	_setup_btn.text = "" if compact else "Setup check"
	_activity_btn.text = "" if compact else "Activity"
	for b in [_setup_btn, _activity_btn]:
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
	_margin.add_theme_constant_override("margin_left", 12 if compact else (16 if not sidebar_visible else 28))
	_margin.add_theme_constant_override("margin_right", 12 if compact else 16)
	_mission.add_theme_font_size_override("font_size", 16 if compact else 13)
	_mission.add_theme_font_override("font", load(Palette.FONT_SEMIBOLD if compact else Palette.FONT_REGULAR))
	custom_minimum_size.y = 52 if compact else 56


func set_activity_pressed(on: bool) -> void:
	_activity_btn.set_pressed_no_signal(on)


func set_badge(count: int) -> void:
	_badge.visible = count > 0
	_badge.text = "99+" if count > 99 else str(count)


func _on_mission_opened(mission_id: String) -> void:
	_chapter.text = "%s  /" % MissionCatalog.chapter_of(mission_id).title
	_mission.text = MissionCatalog.mission(mission_id).title


func _open_setup() -> void:
	if _setup == null:
		_setup = SETUP.instantiate()
		add_child(_setup)
	_setup.open_below(_setup_btn)
