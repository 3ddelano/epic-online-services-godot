class_name PlayerCard
extends PanelContainer

const MENU := preload("res://ui/components/ProfileMenu.tscn")

@onready var _avatar: Avatar = %Avatar
@onready var _name: Label = %Name
@onready var _sub: Label = %Sub
@onready var _spinner: Spinner = %Spinner

var _menu: ProfileMenu


func _ready() -> void:
	add_to_group("themed")
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func(): theme_type_variation = &"PlayerCardHover")
	mouse_exited.connect(func(): theme_type_variation = &"PlayerCard")
	PlayerLink.slot_changed.connect(refresh)
	HAuth.logged_in.connect(refresh)
	HAuth.logged_out.connect(refresh)
	HAuth.display_name_changed.connect(refresh)
	Playground.sign_in_changed.connect(refresh)
	refresh()


func apply_palette() -> void:
	refresh()


func refresh() -> void:
	_avatar.fill = PlayerLink.color()
	_avatar.letter = PlayerLink.initial()
	_avatar.outlined = HAuth.product_user_id == ""
	_spinner.visible = Playground.signing_in != "" and HAuth.product_user_id == ""
	if _spinner.visible:
		_name.text = PlayerLink.player_title()
		_sub.text = "Signing in with %s…" % Playground.signing_in
		tooltip_text = "Open the Sign in mission"
	elif HAuth.product_user_id == "":
		_name.text = PlayerLink.player_title()
		_sub.text = "Sign-in failed · Click to retry" if Playground.sign_in_error != "" else "Not signed in · Click to sign in"
		tooltip_text = Playground.sign_in_error if Playground.sign_in_error != "" else "Open the Sign in mission"
	else:
		_name.text = PlayerLink.display_name()
		var how := "Epic account" if HAuth.epic_account_id != "" else "Product user only"
		_sub.text = how if PlayerLink.display_name() == PlayerLink.player_title() else "%s · %s" % [PlayerLink.player_title(), how]
		tooltip_text = "Account and sign out"


func _gui_input(event: InputEvent) -> void:
	var clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed
	if clicked or event.is_action_pressed("ui_accept"):
		accept_event()
		_activate()


func _activate() -> void:
	if HAuth.product_user_id == "":
		Playground.open("sign_in")
		return
	if _menu == null:
		_menu = MENU.instantiate()
		add_child(_menu)
	_menu.open_above(self)
