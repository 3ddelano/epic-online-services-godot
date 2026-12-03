extends SceneTree

const OUT := "res://ui/theme/playground_%s.tres"
const THEMED_ICONS := ["checkbox_on", "checkbox_off", "checkbox_on_disabled", "checkbox_off_disabled", "radio_on", "radio_off", "chevron_down", "spin_updown", "grabber", "slider_tick"]
const P = preload("res://ui/theme/palette.gd")

var theme: Theme
var regular: Font
var medium: Font
var semibold: Font
var mono: Font


func _init() -> void:
	regular = load(P.FONT_REGULAR)
	medium = load(P.FONT_MEDIUM)
	semibold = load(P.FONT_SEMIBOLD)
	mono = load(P.FONT_MONO)
	var failed := _build_icons()
	for dark in [false, true]:
		P.use(dark)
		theme = Theme.new()
		theme.default_font = regular
		theme.default_font_size = 14
		_buttons()
		_labels()
		_panels()
		_inputs()
		_menus()
		_misc()
		var path := OUT % ("dark" if dark else "light")
		var err := ResourceSaver.save(theme, path)
		print("Saved %s: %s" % [path, error_string(err)])
		failed = failed or err != OK
	quit(1 if failed else 0)


func box(bg: Variant, border := Color(0, 0, 0, 0), radius := 0, margins := Vector4(0, 0, 0, 0), border_width := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if bg == null:
		s.draw_center = false
	else:
		s.bg_color = bg
	if border.a > 0.0:
		s.border_color = border
		s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.corner_detail = 6
	s.content_margin_left = margins.x
	s.content_margin_top = margins.y
	s.content_margin_right = margins.z
	s.content_margin_bottom = margins.w
	s.anti_aliasing = true
	return s


func empty(margins := Vector4(0, 0, 0, 0)) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = margins.x
	s.content_margin_top = margins.y
	s.content_margin_right = margins.z
	s.content_margin_bottom = margins.w
	return s


func icon(name: String) -> Texture2D:
	if P.dark and name in THEMED_ICONS:
		return load("res://ui/icons/dark/%s.tres" % name)
	return load("res://ui/icons/%s.tres" % name)


func _build_icons() -> bool:
	var failed := false
	for dir in ["res://ui/icons", "res://ui/icons/dark"]:
		for file in DirAccess.get_files_at(dir):
			if not file.ends_with(".svg"):
				continue
			var texture := DPITexture.create_from_string(FileAccess.get_file_as_string("%s/%s" % [dir, file]))
			var path := "%s/%s" % [dir, file.replace(".svg", ".tres")]
			var err := ResourceSaver.save(texture, path)
			failed = failed or err != OK
	print("Saved icons: %s" % ("failed" if failed else "OK"))
	return failed


func focus_ring(radius := 8) -> StyleBoxFlat:
	var s := box(null, P.FOCUS, radius, Vector4.ZERO, 2)
	s.set_expand_margin_all(2)
	return s


func button_colors(type: String, normal: Color, hover: Color, pressed: Color, disabled: Color) -> void:
	theme.set_color("font_color", type, normal)
	theme.set_color("font_hover_color", type, hover)
	theme.set_color("font_pressed_color", type, pressed)
	theme.set_color("font_hover_pressed_color", type, pressed)
	theme.set_color("font_focus_color", type, normal)
	theme.set_color("font_disabled_color", type, disabled)
	theme.set_color("icon_normal_color", type, normal)
	theme.set_color("icon_hover_color", type, hover)
	theme.set_color("icon_pressed_color", type, pressed)
	theme.set_color("icon_hover_pressed_color", type, pressed)
	theme.set_color("icon_focus_color", type, normal)
	theme.set_color("icon_disabled_color", type, disabled)


func button_styles(type: String, normal: StyleBox, hover: StyleBox, pressed: StyleBox, disabled: StyleBox, radius := 8) -> void:
	theme.set_stylebox("normal", type, normal)
	theme.set_stylebox("hover", type, hover)
	theme.set_stylebox("pressed", type, pressed)
	theme.set_stylebox("hover_pressed", type, pressed)
	theme.set_stylebox("disabled", type, disabled)
	theme.set_stylebox("focus", type, focus_ring(radius))


func variation(name: String, base: String) -> void:
	theme.set_type_variation(name, base)


func _buttons() -> void:
	var m := Vector4(14, 7, 14, 7)
	button_styles("Button", box(P.PAPER, P.LINE, 8, m), box(P.SUBTLE, P.LINE_STRONG, 8, m), box(P.ACTIVE, P.LINE_STRONG, 8, m), box(P.SUBTLE, P.LINE, 8, m))
	button_colors("Button", P.INK, P.INK, P.INK, P.INK_4)
	theme.set_font("font", "Button", medium)
	theme.set_font_size("font_size", "Button", 14)
	theme.set_constant("h_separation", "Button", 8)

	variation("PrimaryButton", "Button")
	button_styles("PrimaryButton", box(P.INK, P.INK, 8, m), box(P.PRIMARY_HOVER, P.PRIMARY_HOVER, 8, m), box(P.PRIMARY_PRESSED, P.PRIMARY_PRESSED, 8, m), box(P.PRIMARY_DISABLED, P.PRIMARY_DISABLED, 8, m))
	button_colors("PrimaryButton", P.PAPER, P.PAPER, P.PAPER, P.PRIMARY_DISABLED_TEXT)

	variation("SmallButton", "Button")
	var sm := Vector4(10, 4, 10, 4)
	button_styles("SmallButton", box(P.PAPER, P.LINE, 7, sm), box(P.SUBTLE, P.LINE_STRONG, 7, sm), box(P.ACTIVE, P.LINE_STRONG, 7, sm), box(P.SUBTLE, P.LINE, 7, sm), 7)
	theme.set_font_size("font_size", "SmallButton", 13)

	variation("SmallPrimaryButton", "PrimaryButton")
	button_styles("SmallPrimaryButton", box(P.INK, P.INK, 7, sm), box(P.PRIMARY_HOVER, P.PRIMARY_HOVER, 7, sm), box(P.PRIMARY_PRESSED, P.PRIMARY_PRESSED, 7, sm), box(P.PRIMARY_DISABLED, P.PRIMARY_DISABLED, 7, sm), 7)
	theme.set_font_size("font_size", "SmallPrimaryButton", 13)

	variation("GhostButton", "Button")
	var gm := Vector4(8, 5, 8, 5)
	button_styles("GhostButton", empty(gm), box(P.RAIL, Color(0, 0, 0, 0), 7, gm), box(P.LINE, Color(0, 0, 0, 0), 7, gm), empty(gm), 7)
	button_colors("GhostButton", P.INK_2, P.INK, P.INK, P.INK_4)
	theme.set_font_size("font_size", "GhostButton", 13)

	variation("IconButton", "Button")
	var im := Vector4(9, 9, 9, 9)
	button_styles("IconButton", box(P.PAPER, P.LINE, 10, im), box(P.SUBTLE, P.LINE_STRONG, 10, im), box(P.ACTIVE, P.LINE_STRONG, 10, im), box(P.SUBTLE, P.LINE, 10, im), 10)

	variation("DockButton", "PrimaryButton")
	var dm := Vector4(16, 12, 16, 12)
	button_styles("DockButton", box(P.INK, P.INK, 12, dm), box(P.PRIMARY_HOVER, P.PRIMARY_HOVER, 12, dm), box(P.PRIMARY_PRESSED, P.PRIMARY_PRESSED, 12, dm), box(P.RAIL, P.LINE, 12, dm), 12)
	button_colors("DockButton", P.PAPER, P.PAPER, P.PAPER, P.INK_2)
	theme.set_font_size("font_size", "DockButton", 15)
	theme.set_font("font", "DockButton", semibold)

	variation("MenuItem", "GhostButton")
	var mi := Vector4(10, 8, 10, 8)
	button_styles("MenuItem", empty(mi), box(P.RAIL, Color(0, 0, 0, 0), 7, mi), box(P.LINE, Color(0, 0, 0, 0), 7, mi), empty(mi), 7)
	theme.set_font_size("font_size", "MenuItem", 14)

	variation("PillButton", "Button")
	var pm := Vector4(6, 4, 12, 4)
	button_styles("PillButton", box(P.PAPER, P.LINE, 16, pm), box(P.SUBTLE, P.LINE_STRONG, 16, pm), box(P.ACTIVE, P.LINE_STRONG, 16, pm), box(P.SUBTLE, P.LINE, 16, pm), 16)
	button_colors("PillButton", P.INK_2, P.INK, P.INK, P.INK_4)
	theme.set_font_size("font_size", "PillButton", 13)

	variation("TabButton", "Button")
	var tm := Vector4(0, 9, 0, 9)
	var under := box(null, Color(0, 0, 0, 0), 0, tm)
	under.border_color = P.INK
	under.border_width_bottom = 2
	button_styles("TabButton", empty(tm), empty(tm), under, empty(tm), 4)
	button_colors("TabButton", P.INK_3, P.INK_2, P.INK, P.INK_4)
	theme.set_font_size("font_size", "TabButton", 13)

	variation("ChapterButton", "Button")
	var cm := Vector4(8, 7, 8, 7)
	button_styles("ChapterButton", empty(cm), box(P.RAIL_HOVER, Color(0, 0, 0, 0), 8, cm), box(P.RAIL_PRESSED, Color(0, 0, 0, 0), 8, cm), empty(cm))
	button_colors("ChapterButton", P.INK_2, P.INK, P.INK, P.INK_4)
	theme.set_font("font", "ChapterButton", semibold)
	theme.set_font_size("font_size", "ChapterButton", 13)

	variation("StopButton", "Button")
	var stm := Vector4(30, 5, 8, 5)
	var current := box(P.PAPER, Color(0, 0, 0, 0), 8, stm)
	current.shadow_color = Color(0.08, 0.09, 0.11, 0.08)
	current.shadow_size = 2
	current.shadow_offset = Vector2(0, 1)
	button_styles("StopButton", empty(stm), box(P.RAIL_HOVER, Color(0, 0, 0, 0), 8, stm), current, empty(stm))
	button_colors("StopButton", P.INK_2, P.INK, P.INK, P.INK_3)
	theme.set_font_size("font_size", "StopButton", 14)
	theme.set_font("font", "StopButton", regular)

	theme.set_color("font_color", "LinkButton", P.EVENT_TEXT)
	theme.set_color("font_hover_color", "LinkButton", P.INK)
	theme.set_color("font_pressed_color", "LinkButton", P.INK)
	theme.set_color("font_focus_color", "LinkButton", P.EVENT_TEXT)
	theme.set_font_size("font_size", "LinkButton", 13)
	theme.set_stylebox("focus", "LinkButton", focus_ring(4))

	m = Vector4(12, 7, 10, 7)
	button_styles("OptionButton", box(P.PAPER, P.LINE, 8, m), box(P.SUBTLE, P.LINE_STRONG, 8, m), box(P.ACTIVE, P.LINE_STRONG, 8, m), box(P.SUBTLE, P.LINE, 8, m))
	button_colors("OptionButton", P.INK, P.INK, P.INK, P.INK_4)
	theme.set_icon("arrow", "OptionButton", icon("chevron_down"))
	theme.set_constant("arrow_margin", "OptionButton", 10)
	theme.set_font("font", "OptionButton", regular)

	var cbm := Vector4(0, 4, 4, 4)
	button_styles("CheckBox", empty(cbm), empty(cbm), empty(cbm), empty(cbm), 4)
	button_colors("CheckBox", P.INK, P.INK, P.INK, P.INK_4)
	theme.set_font("font", "CheckBox", regular)
	theme.set_constant("h_separation", "CheckBox", 8)
	theme.set_icon("checked", "CheckBox", icon("checkbox_on"))
	theme.set_icon("unchecked", "CheckBox", icon("checkbox_off"))
	theme.set_icon("checked_disabled", "CheckBox", icon("checkbox_on_disabled"))
	theme.set_icon("unchecked_disabled", "CheckBox", icon("checkbox_off_disabled"))
	theme.set_icon("radio_checked", "CheckBox", icon("radio_on"))
	theme.set_icon("radio_unchecked", "CheckBox", icon("radio_off"))
	theme.set_icon("radio_checked_disabled", "CheckBox", icon("radio_on"))
	theme.set_icon("radio_unchecked_disabled", "CheckBox", icon("radio_off"))


func label(name: String, font: Font, size: int, color: Color, line_spacing := 0) -> void:
	variation(name, "Label")
	theme.set_font("font", name, font)
	theme.set_font_size("font_size", name, size)
	theme.set_color("font_color", name, color)
	if line_spacing:
		theme.set_constant("line_spacing", name, line_spacing)


func tag(name: String, bg: Color, fg: Color) -> void:
	label(name, medium, 12, fg)
	theme.set_stylebox("normal", name, box(bg, Color(0, 0, 0, 0), 5, Vector4(6, 1, 6, 1)))


func _labels() -> void:
	theme.set_color("font_color", "Label", P.INK)
	theme.set_constant("line_spacing", "Label", 3)
	label("H1", semibold, 30, P.INK)
	label("H2", semibold, 18, P.INK)
	label("H3", semibold, 15, P.INK)
	label("Lead", regular, 15, P.INK_2, 5)
	label("Body", regular, 14, P.INK_2, 4)
	label("Muted", regular, 13, P.INK_3, 3)
	label("Small", regular, 12, P.INK_3)
	label("Strong", semibold, 14, P.INK)
	label("Brand", semibold, 15, P.INK)
	label("PanelTitle", semibold, 13, P.INK)
	label("Mono", mono, 13, P.INK)
	label("MonoSmall", mono, 12, P.INK_2)
	label("Avatar", semibold, 12, P.ON_COLOR)
	label("Secondary", regular, 13, P.INK_2)
	label("ChapterTitle", semibold, 13, P.INK_2)
	label("Badge", semibold, 11, P.ON_COLOR)
	theme.set_stylebox("normal", "Badge", box(Color("#2f6fdf"), Color(0, 0, 0, 0), 9, Vector4(5, 0, 5, 1)))
	label("Code", semibold, 34, P.INK)
	tag("TagSuccess", P.SUCCESS_BG, P.SUCCESS_TEXT)
	tag("TagEvent", P.EVENT_BG, P.EVENT_TEXT)
	tag("TagWarn", P.WARN_BG, P.WARN_TEXT)
	tag("TagError", P.ERROR_BG, P.ERROR_TEXT)
	tag("TagNeutral", P.NEUTRAL_BG, P.INK_2)


func panel(name: String, style: StyleBox) -> void:
	variation(name, "PanelContainer")
	theme.set_stylebox("panel", name, style)


func _panels() -> void:
	theme.set_stylebox("panel", "PanelContainer", empty())
	theme.set_stylebox("panel", "Panel", empty())
	panel("Card", box(P.PAPER, P.LINE, 12))
	var rail := box(P.RAIL)
	rail.border_color = P.LINE
	rail.border_width_right = 1
	panel("Rail", rail)
	var top := box(P.PAPER)
	top.border_color = P.LINE
	top.border_width_bottom = 1
	panel("TopBar", top)
	var feed := box(P.SUBTLE)
	feed.border_color = P.LINE
	feed.border_width_left = 1
	panel("Feed", feed)
	panel("Page", box(P.PAPER))
	panel("StepActive", box(P.ACTIVE))
	panel("CodeBox", box(P.SUBTLE, P.LINE, 12))
	panel("Inset", box(P.SUBTLE, P.LINE, 10, Vector4(12, 10, 12, 10)))
	panel("BannerWarn", box(P.WARN_BG, P.WARN_BORDER, 10, Vector4(14, 12, 14, 12)))
	panel("BannerInfo", box(P.EVENT_BG, P.EVENT_BORDER, 10, Vector4(14, 12, 14, 12)))
	panel("BannerError", box(P.ERROR_BG, P.ERROR_BORDER, 10, Vector4(14, 12, 14, 12)))
	panel("PlayerCard", box(P.PAPER, P.LINE, 10, Vector4(12, 10, 12, 10)))
	panel("PlayerCardHover", box(P.SUBTLE, P.LINE_STRONG, 10, Vector4(12, 10, 12, 10)))
	panel("BannerSuccess", box(P.SUCCESS_BG, P.SUCCESS, 10, Vector4(16, 14, 16, 14)))
	var pop := box(P.PAPER, P.LINE, 12, Vector4(16, 16, 16, 16))
	pop.shadow_color = Color(0.08, 0.09, 0.11, 0.12)
	pop.shadow_size = 14
	pop.shadow_offset = Vector2(0, 6)
	panel("Popover", pop)
	theme.set_stylebox("panel", "PopupPanel", pop)
	var sheet := box(P.PAPER, Color(0, 0, 0, 0), 0, Vector4(0, 0, 0, 0))
	sheet.corner_radius_top_left = 18
	sheet.corner_radius_top_right = 18
	sheet.shadow_color = Color(0.08, 0.09, 0.11, 0.18)
	sheet.shadow_size = 18
	sheet.shadow_offset = Vector2(0, -4)
	panel("Sheet", sheet)
	var drawer := box(P.RAIL)
	drawer.shadow_color = Color(0.08, 0.09, 0.11, 0.18)
	drawer.shadow_size = 18
	drawer.shadow_offset = Vector2(6, 0)
	panel("Drawer", drawer)
	var dock := box(P.PAPER, Color(0, 0, 0, 0), 0, Vector4(16, 12, 16, 12))
	dock.border_color = P.LINE
	dock.border_width_top = 1
	panel("Dock", dock)
	panel("Plain", empty())
	var toast := box(P.INK, Color(0, 0, 0, 0), 10, Vector4(14, 10, 14, 10))
	toast.shadow_color = Color(0.08, 0.09, 0.11, 0.2)
	toast.shadow_size = 10
	toast.shadow_offset = Vector2(0, 4)
	panel("Toast", toast)


func _inputs() -> void:
	var m := Vector4(10, 7, 10, 7)
	for t in ["LineEdit", "TextEdit"]:
		theme.set_stylebox("normal", t, box(P.PAPER, P.LINE, 8, m))
		theme.set_stylebox("focus", t, focus_ring(8))
		theme.set_stylebox("read_only", t, box(P.SUBTLE, P.LINE, 8, m))
		theme.set_color("font_color", t, P.INK)
		theme.set_color("font_placeholder_color", t, P.INK_3)
		theme.set_color("font_readonly_color", t, P.INK_2)
		theme.set_color("caret_color", t, P.INK)
		theme.set_color("selection_color", t, P.SELECTION)
		theme.set_color("font_selected_color", t, P.INK)
	theme.set_color("background_color", "TextEdit", Color(0, 0, 0, 0))
	theme.set_icon("updown", "SpinBox", icon("spin_updown"))

	variation("CodeView", "TextEdit")
	theme.set_stylebox("normal", "CodeView", empty(Vector4(16, 12, 16, 12)))
	theme.set_stylebox("read_only", "CodeView", empty(Vector4(16, 12, 16, 12)))
	theme.set_stylebox("focus", "CodeView", empty())
	theme.set_font("font", "CodeView", mono)
	theme.set_font_size("font_size", "CodeView", 13)
	theme.set_color("font_readonly_color", "CodeView", P.CODE_MEMBER)
	theme.set_color("font_color", "CodeView", P.CODE_MEMBER)
	theme.set_constant("line_spacing", "CodeView", 6)
	theme.set_color("current_line_color", "CodeView", Color(0, 0, 0, 0))


func _menus() -> void:
	var pop := box(P.PAPER, P.LINE, 10, Vector4(6, 6, 6, 6))
	pop.shadow_color = Color(0.08, 0.09, 0.11, 0.12)
	pop.shadow_size = 12
	pop.shadow_offset = Vector2(0, 4)
	theme.set_stylebox("panel", "PopupMenu", pop)
	theme.set_stylebox("hover", "PopupMenu", box(P.RAIL, Color(0, 0, 0, 0), 6))
	theme.set_color("font_color", "PopupMenu", P.INK)
	theme.set_color("font_hover_color", "PopupMenu", P.INK)
	theme.set_color("font_disabled_color", "PopupMenu", P.INK_4)
	theme.set_constant("v_separation", "PopupMenu", 10)
	theme.set_constant("item_start_padding", "PopupMenu", 10)
	theme.set_constant("item_end_padding", "PopupMenu", 10)
	theme.set_icon("radio_checked", "PopupMenu", icon("radio_on"))
	theme.set_icon("radio_unchecked", "PopupMenu", icon("radio_off"))
	theme.set_icon("checked", "PopupMenu", icon("checkbox_on"))
	theme.set_icon("unchecked", "PopupMenu", icon("checkbox_off"))
	theme.set_stylebox("panel", "TooltipPanel", box(P.INK, Color(0, 0, 0, 0), 6, Vector4(8, 5, 8, 5)))
	theme.set_color("font_color", "TooltipLabel", P.PAPER)
	label("ToastLabel", regular, 14, P.PAPER)
	theme.set_font_size("font_size", "TooltipLabel", 12)


func _misc() -> void:
	for t in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", t, empty(Vector4(3, 3, 3, 3)))
		theme.set_stylebox("scroll_focus", t, empty(Vector4(3, 3, 3, 3)))
		theme.set_stylebox("grabber", t, box(P.SCROLL, Color(0, 0, 0, 0), 4, Vector4(3, 3, 3, 3)))
		theme.set_stylebox("grabber_highlight", t, box(P.SCROLL_HOVER, Color(0, 0, 0, 0), 4, Vector4(3, 3, 3, 3)))
		theme.set_stylebox("grabber_pressed", t, box(P.INK_4, Color(0, 0, 0, 0), 4, Vector4(3, 3, 3, 3)))
	var line := StyleBoxLine.new()
	line.color = P.LINE
	line.thickness = 1
	theme.set_stylebox("separator", "HSeparator", line)
	theme.set_constant("separation", "HSeparator", 1)
	var vline := StyleBoxLine.new()
	vline.color = P.LINE
	vline.thickness = 1
	vline.vertical = true
	theme.set_stylebox("separator", "VSeparator", vline)
	theme.set_constant("separation", "VSeparator", 1)
	theme.set_stylebox("background", "ProgressBar", box(P.RAIL, Color(0, 0, 0, 0), 3))
	theme.set_stylebox("fill", "ProgressBar", box(P.INK, Color(0, 0, 0, 0), 3))
	theme.set_color("default_color", "RichTextLabel", P.INK_2)
	theme.set_font("normal_font", "RichTextLabel", regular)
	theme.set_font("bold_font", "RichTextLabel", semibold)
	theme.set_font("mono_font", "RichTextLabel", mono)
	theme.set_font_size("normal_font_size", "RichTextLabel", 14)
	theme.set_font_size("bold_font_size", "RichTextLabel", 14)
	theme.set_font_size("mono_font_size", "RichTextLabel", 13)
	theme.set_constant("line_separation", "RichTextLabel", 5)
	theme.set_stylebox("normal", "RichTextLabel", empty())
	theme.set_stylebox("focus", "RichTextLabel", empty())
	theme.set_stylebox("panel", "ItemList", box(P.PAPER, P.LINE, 10, Vector4(6, 6, 6, 6)))
	theme.set_stylebox("hovered", "ItemList", box(P.SUBTLE, Color(0, 0, 0, 0), 6))
	theme.set_stylebox("selected", "ItemList", box(P.ACTIVE, Color(0, 0, 0, 0), 6))
	theme.set_stylebox("selected_focus", "ItemList", box(P.ACTIVE, Color(0, 0, 0, 0), 6))
	theme.set_stylebox("focus", "ItemList", empty())
	theme.set_color("font_color", "ItemList", P.INK)
	theme.set_color("font_hovered_color", "ItemList", P.INK)
	theme.set_color("font_selected_color", "ItemList", P.INK)
	theme.set_constant("v_separation", "ItemList", 8)
	theme.set_stylebox("slider", "HSlider", box(P.LINE, Color(0, 0, 0, 0), 2, Vector4(0, 2, 0, 2)))
	theme.set_stylebox("grabber_area", "HSlider", box(P.INK, Color(0, 0, 0, 0), 2, Vector4(0, 2, 0, 2)))
	theme.set_stylebox("grabber_area_highlight", "HSlider", box(P.INK, Color(0, 0, 0, 0), 2, Vector4(0, 2, 0, 2)))
	theme.set_icon("grabber", "HSlider", icon("grabber"))
	theme.set_icon("grabber_highlight", "HSlider", icon("grabber"))
	theme.set_icon("tick", "HSlider", icon("slider_tick"))
