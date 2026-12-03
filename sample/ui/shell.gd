class_name Shell
extends HBoxContainer

const PAGE := preload("res://ui/components/MissionPage.tscn")
const FEED_MIN_WIDTH := 1100.0

@onready var _sidebar: TransitSidebar = $Sidebar
@onready var _top_bar: TopBar = $Content/TopBar
@onready var _host: Control = $Content/Body/PageHost
@onready var _feed: ActivityFeed = $Content/Body/ActivityFeed

var _feed_wanted := true
var _page: MissionPage


func _ready() -> void:
	_sidebar.mission_selected.connect(Playground.open)
	Playground.mission_opened.connect(_show)
	_top_bar.activity_toggled.connect(_on_activity_toggled)
	PlayerLink.partner_mission_changed.connect(_on_partner_mission_changed)
	resized.connect(_fit)
	_fit()


func start() -> void:
	var first := PlayerLink.flag_value("--mission")
	if first == "" and not PlayerLink.is_host():
		first = PlayerLink.host().get("mission", "")
	if first == "":
		first = "boot" if Playground.done_count() == 0 else Playground.first_open_mission()
	Playground.open(first)


func _show(mission_id: String) -> void:
	if _page:
		_host.remove_child(_page)
		_page.queue_free()
	_page = PAGE.instantiate()
	_page.name = "MissionPage"
	_host.add_child(_page)
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.open(mission_id)


func _on_partner_mission_changed(mission_id: String) -> void:
	if PlayerLink.is_host() or mission_id == "" or mission_id == Playground.current_mission:
		return
	if PlayerLink.partner_slot() != 1:
		return
	if MissionCatalog.mission(mission_id).get("players", 1) > 1:
		Playground.open(mission_id)
		get_tree().call_group("toast_host", "show_toast", "Player 1 opened %s. Following along." % MissionCatalog.mission(mission_id).title)


func _on_activity_toggled(on: bool) -> void:
	_feed_wanted = on
	_fit()


func _fit() -> void:
	if not is_node_ready():
		return
	_feed.visible = _feed_wanted and size.x >= FEED_MIN_WIDTH
	_top_bar.set_activity_visible(_feed.visible)
