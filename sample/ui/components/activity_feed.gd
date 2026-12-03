class_name ActivityFeed
extends PanelContainer

const ITEM := preload("res://ui/components/ActivityItem.tscn")
const MAX_ITEMS := 120

@onready var _list: VBoxContainer = %List
@onready var _empty: Label = %Empty
@onready var _clear: Button = %Clear
@onready var _sdk: Button = %SdkLog
@onready var _scroll: ScrollContainer = %Scroll

var _items := {}


func _ready() -> void:
	_clear.pressed.connect(Activity.clear)
	_sdk.toggled.connect(func(on): Activity.show_sdk_log = on)
	_sdk.button_pressed = Activity.show_sdk_log
	Activity.entry_added.connect(_on_added)
	Activity.entry_updated.connect(_on_updated)
	Activity.cleared.connect(_on_cleared)
	PlayerLink.players_changed.connect(_refresh_all)
	HAuth.logged_in.connect(_refresh_all)
	for entry in Activity.entries:
		_on_added(entry)
	_update_empty()


func set_in_sheet(on: bool) -> void:
	theme_type_variation = &"Plain" if on else &"Feed"
	custom_minimum_size.x = 0 if on else 340
	size_flags_horizontal = Control.SIZE_EXPAND_FILL if on else Control.SIZE_FILL
	var margin: MarginContainer = $Margin
	margin.add_theme_constant_override("margin_top", 0 if on else 20)
	margin.add_theme_constant_override("margin_left", 18 if on else 22)
	margin.add_theme_constant_override("margin_right", 18 if on else 14)


func _on_added(entry: Dictionary) -> void:
	var item: ActivityItem = ITEM.instantiate()
	_list.add_child(item)
	_list.move_child(item, 0)
	item.show_entry(entry)
	_items[entry.id] = item
	while _list.get_child_count() > MAX_ITEMS:
		var last: ActivityItem = _list.get_child(_list.get_child_count() - 1)
		_items.erase(last.entry_id)
		last.free()
	for child in _list.get_children():
		child.queue_redraw()
	_scroll.scroll_vertical = 0
	_update_empty()


func _on_updated(entry: Dictionary) -> void:
	var item: ActivityItem = _items.get(entry.id)
	if is_instance_valid(item):
		item.show_entry(entry)


func _on_cleared() -> void:
	for child in _list.get_children():
		child.queue_free()
	_items.clear()
	_update_empty()


func _refresh_all() -> void:
	for entry in Activity.entries:
		_on_updated(entry)


func _update_empty() -> void:
	_empty.visible = _items.is_empty()
