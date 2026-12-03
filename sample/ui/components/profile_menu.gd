class_name ProfileMenu
extends PopupPanel

@onready var _avatar: Avatar = %Avatar
@onready var _name: Label = %Name
@onready var _sub: Label = %Sub
@onready var _details: Button = %Details
@onready var _sign_out: Button = %SignOut


func _ready() -> void:
	_details.pressed.connect(func(): hide(); Playground.open("who_am_i"))
	_sign_out.pressed.connect(_on_sign_out)


func open_above(anchor: Control) -> void:
	_avatar.fill = PlayerLink.color()
	_avatar.letter = PlayerLink.initial()
	_name.text = PlayerLink.display_name()
	var how := "Epic account" if HAuth.epic_account_id != "" else "Device ID, no Epic account"
	_sub.text = how if PlayerLink.display_name() == PlayerLink.player_title() else "%s · %s" % [PlayerLink.player_title(), how]
	reset_size()
	var rect := anchor.get_global_rect()
	var view := anchor.get_viewport().get_visible_rect().size
	var x := clampi(int(rect.position.x), 8, maxi(8, int(view.x) - size.x - 8))
	popup(Rect2i(Vector2i(x, int(rect.position.y - size.y - 8)), size))


func _on_sign_out() -> void:
	hide()
	Activity.note("Signing out")
	await HAuth.logout_async()
	Playground.open("sign_in")
