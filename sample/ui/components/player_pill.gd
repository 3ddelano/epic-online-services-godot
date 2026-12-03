class_name PlayerPill
extends Button

const POPOVER := preload("res://ui/components/LaunchPlayerPopover.tscn")

@onready var _avatar: Avatar = %Avatar
@onready var _label: Label = %Label
@onready var _live: Dot = %Live
@onready var _spinner: Spinner = %Spinner

var _popover: LaunchPlayerPopover


func _ready() -> void:
	pressed.connect(_on_pressed)
	PlayerLink.players_changed.connect(refresh)
	var t := Timer.new()
	t.wait_time = 1.0
	t.autostart = true
	t.timeout.connect(refresh)
	add_child(t)
	refresh()


func refresh() -> void:
	_refresh_content()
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
		_live.visible = true
		_live.fill = Palette.SUCCESS if signed_in else Palette.WARN
		tooltip_text = "%s is open in another window%s" % [PlayerLink.player_title(other), "" if signed_in else " and still signing in"]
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
	_label.text = "Open %s" % PlayerLink.player_title(next)
	tooltip_text = "Start a second window that signs in as another player"


func _on_pressed() -> void:
	if PlayerLink.partner_slot() != 0:
		return
	if _popover == null:
		_popover = POPOVER.instantiate()
		add_child(_popover)
		_popover.launched.connect(refresh)
	_popover.open_below(self)
