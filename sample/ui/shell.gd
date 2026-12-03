class_name Shell
extends HBoxContainer

enum Layout { WIDE, MEDIUM, COMPACT }

const PAGE := preload("res://ui/components/MissionPage.tscn")
const WIDE_MIN := 1100.0
const COMPACT_MAX := 720.0

@onready var _sidebar: TransitSidebar = $Sidebar
@onready var _content: VBoxContainer = $Content
@onready var _top_bar: TopBar = $Content/TopBar
@onready var _body: HBoxContainer = $Content/Body
@onready var _host: Control = $Content/Body/PageHost
@onready var _feed: ActivityFeed = $Content/Body/ActivityFeed
@onready var _drawer: Drawer = $"../Overlays/Drawer"
@onready var _sheet: BottomSheet = $"../Overlays/BottomSheet"

var layout := -1
var _feed_wanted := true
var _unseen := 0
var _page: MissionPage


func _ready() -> void:
	_sidebar.mission_selected.connect(Playground.open)
	Playground.mission_opened.connect(_show)
	_top_bar.activity_pressed.connect(_on_activity_pressed)
	_top_bar.menu_pressed.connect(_drawer.open)
	_sheet.opened.connect(_on_sheet_opened)
	_sheet.closed.connect(func(): _top_bar.set_activity_pressed(false))
	Activity.entry_added.connect(_on_activity_entry)
	PlayerLink.partner_mission_changed.connect(_on_partner_mission_changed)
	PlayerLink.slot_changed.connect(_on_slot_changed)
	get_viewport().size_changed.connect(_fit)
	(get_parent() as Control).resized.connect(_fit)
	_fit()


func start() -> void:
	var first := PlayerLink.flag_value("--mission")
	if first == "" and not PlayerLink.is_host():
		first = PlayerLink.host().get("mission", "")
	if first == "":
		first = Playground.last_mission()
	if first == "":
		first = "boot" if Playground.done_count() == 0 else Playground.first_open_mission()
	Playground.open(first)


func _show(mission_id: String) -> void:
	_drawer.close()
	if _page:
		_host.remove_child(_page)
		_page.queue_free()
	_page = PAGE.instantiate()
	_page.name = "MissionPage"
	_host.add_child(_page)
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.set_compact(layout == Layout.COMPACT)
	_page.open(mission_id)


func _fit() -> void:
	if not is_node_ready():
		return
	var w := (get_parent() as Control).size.x - offset_left + offset_right
	var new_layout := Layout.WIDE if w >= WIDE_MIN else (Layout.MEDIUM if w >= COMPACT_MAX else Layout.COMPACT)
	if new_layout == layout:
		return
	layout = new_layout
	_arrange()


func _arrange() -> void:
	if layout == Layout.COMPACT:
		if _sidebar.get_parent() != _drawer.holder():
			_sidebar.reparent(_drawer.holder(), false)
	else:
		_drawer.close()
		if _sidebar.get_parent() != self:
			_sidebar.reparent(self, false)
			move_child(_sidebar, 0)
	if layout == Layout.WIDE:
		_sheet.close()
		if _feed.get_parent() != _body:
			_feed.reparent(_body, false)
		_feed.set_in_sheet(false)
		_feed.visible = _feed_wanted
	else:
		if _feed.get_parent() != _sheet.holder():
			_feed.reparent(_sheet.holder(), false)
		_feed.set_in_sheet(true)
		_feed.visible = true
	_top_bar.set_layout(layout == Layout.COMPACT, layout != Layout.COMPACT)
	_top_bar.set_activity_pressed(_feed_visible())
	if _page:
		_page.set_compact(layout == Layout.COMPACT)
	_refit.call_deferred()


func _refit() -> void:
	var right := offset_right
	offset_right = right - 1.0
	offset_right = right


func _feed_visible() -> bool:
	return _feed_wanted if layout == Layout.WIDE else _sheet.is_open


func _on_activity_pressed() -> void:
	if layout == Layout.WIDE:
		_feed_wanted = not _feed_wanted
		_feed.visible = _feed_wanted
		if _feed_wanted:
			_clear_unseen()
	else:
		_sheet.toggle()
	_top_bar.set_activity_pressed(_feed_visible())


func _on_sheet_opened() -> void:
	_clear_unseen()
	_top_bar.set_activity_pressed(true)


func _on_activity_entry(entry: Dictionary) -> void:
	if _feed_visible() or entry.get("kind", "") == "log":
		return
	_unseen += 1
	_top_bar.set_badge(_unseen)


func _clear_unseen() -> void:
	_unseen = 0
	_top_bar.set_badge(0)


func _shortcut_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_K and (key.ctrl_pressed or key.meta_pressed):
		get_viewport().set_input_as_handled()
		if layout == Layout.COMPACT:
			_drawer.open()
		_sidebar.focus_search()


func _on_slot_changed() -> void:
	var id := Playground.current_mission
	if id != "" and MissionCatalog.mission(id).get("players", 1) > 1:
		Playground.open(id)


func _on_partner_mission_changed(mission_id: String) -> void:
	if PlayerLink.is_host() or mission_id == "" or mission_id == Playground.current_mission:
		return
	if PlayerLink.partner_slot() != 1:
		return
	if MissionCatalog.mission(mission_id).get("players", 1) > 1:
		Playground.open(mission_id)
		get_tree().call_group("toast_host", "show_toast", "Player 1 opened %s. Following along." % MissionCatalog.mission(mission_id).title)
