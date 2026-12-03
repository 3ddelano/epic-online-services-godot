class_name PlayerPill
extends Button

const POPOVER := preload("res://ui/components/AddPlayerPopover.tscn")

@onready var _avatar: Avatar = %Avatar
@onready var _label: Label = %Label
@onready var _live: Dot = %Live
@onready var _spinner: Spinner = %Spinner

var _popover: AddPlayerPopover
var compact := false:
	set(value):
		compact = value
		if is_node_ready():
			refresh()


func _ready() -> void:
	add_to_group("themed")
	pressed.connect(_on_pressed)
	PlayerLink.players_changed.connect(refresh)
	PlayerLink.slot_changed.connect(refresh)
	var t := Timer.new()
	t.wait_time = 1.0
	t.autostart = true
	t.timeout.connect(refresh)
	add_child(t)
	refresh()


func apply_palette() -> void:
	refresh()


func refresh() -> void:
	_refresh_content()
	_label.visible = not compact or PlayerLink.partner_slot() == 0
	if compact and PlayerLink.partner_slot() == 0:
		_label.text = "Add"
	custom_minimum_size.x = $HB.get_combined_minimum_size().x + 17


func _refresh_content() -> void:
	var other := PlayerLink.partner_slot()
	_spinner.visible = false
	_live.visible = false
	if other != 0:
		var signed_in := PlayerLink.is_partner_signed_in()
		_avatar.outlined = false
		_avatar.fill = PlayerLink.color(other)
		_avatar.letter = PlayerLink.initial(other)
		var name := PlayerLink.display_name(other)
		_label.text = name if name == PlayerLink.player_title(other) else "%s · %s" % [PlayerLink.player_title(other), name]
		if not signed_in:
			_label.text = "%s · %s" % [PlayerLink.player_title(other), "Signing in…" if PlayerLink.is_partner_signing_in() else "Not signed in"]
			_spinner.visible = PlayerLink.is_partner_signing_in()
		_live.visible = not _spinner.visible
		_live.fill = Palette.SUCCESS if signed_in else Palette.WARN
		var where := "paired from another device" if PlayerLink.is_remote(other) else "open in another window"
		tooltip_text = "%s is %s%s" % [PlayerLink.player_title(other), where, "" if signed_in else " and still signing in"]
		return
	var next := PlayerLink.next_free_slot()
	if PlayerLink.is_starting(next):
		_avatar.outlined = true
		_avatar.letter = str(next)
		_label.text = "Starting %s…" % PlayerLink.player_title(next)
		_spinner.visible = true
		tooltip_text = "The window opens in a few seconds"
		return
	_avatar.outlined = true
	_avatar.letter = "+"
	_label.text = "Add %s" % PlayerLink.player_title(next)
	tooltip_text = "Add a second player: another window or another device"


func _on_pressed() -> void:
	if PlayerLink.partner_slot() != 0 and not PlayerLink.is_remote(PlayerLink.partner_slot()):
		return
	if _popover == null:
		_popover = POPOVER.instantiate()
		add_child(_popover)
		_popover.launched.connect(refresh)
	_popover.open_below(self)
