extends PanelContainer

const COLORS := {
	EOS.P2P.NATType.Open: Color("#3ecf8e"),
	EOS.P2P.NATType.Moderate: Color("#e8b818"),
	EOS.P2P.NATType.Strict: Color("#ff7a66"),
}
const UNKNOWN_COLOR := Color("#8a96a3")

@onready var _label: Label = $Label


#region built-in methods

func _ready() -> void:
	HAuth.logged_in.connect(_on_logged_in)
	HAuth.logged_out.connect(_on_logged_out)
	if HAuth.product_user_id != "":
		_on_logged_in()

#endregion


#region private methods

func _on_logged_in():
	var nat_type := await HP2P.get_nat_type_async()
	var known := COLORS.has(nat_type)
	var type_name: String = EOS.P2P.NATType.find_key(nat_type) if known else "Unknown"
	_label.text = "NAT %s" % type_name.to_upper()
	var style := get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.bg_color = COLORS.get(nat_type, UNKNOWN_COLOR)
	add_theme_stylebox_override("panel", style)
	show()


func _on_logged_out():
	hide()

#endregion
