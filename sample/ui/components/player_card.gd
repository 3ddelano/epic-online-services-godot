class_name PlayerCard
extends PanelContainer

@onready var _avatar: Avatar = %Avatar
@onready var _name: Label = %Name
@onready var _sub: Label = %Sub


func _ready() -> void:
	add_to_group("themed")
	PlayerLink.slot_changed.connect(refresh)
	HAuth.logged_in.connect(refresh)
	HAuth.logged_out.connect(refresh)
	HAuth.display_name_changed.connect(refresh)
	refresh()


func apply_palette() -> void:
	refresh()


func refresh() -> void:
	_avatar.fill = PlayerLink.color()
	_avatar.letter = PlayerLink.initial()
	_avatar.outlined = HAuth.product_user_id == ""
	if HAuth.product_user_id == "":
		_name.text = PlayerLink.player_title()
		_sub.text = "Not signed in"
	else:
		_name.text = PlayerLink.display_name()
		var how := "Epic account" if HAuth.epic_account_id != "" else "Product user only"
		_sub.text = how if PlayerLink.display_name() == PlayerLink.player_title() else "%s · %s" % [PlayerLink.player_title(), how]
