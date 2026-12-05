class_name CodePanel
extends PanelContainer

const KEYWORDS := ["var", "const", "func", "await", "if", "elif", "else", "for", "in", "while", "return", "and", "or", "not", "match", "true", "false", "null", "self", "extends", "class_name", "signal", "static", "break", "continue", "pass", "is", "as"]
const COPY_ICON := preload("res://ui/icons/copy.tres")
const COPIED_ICON := preload("res://ui/icons/check.tres")

const NO_SOURCE_TEXT := "The code for each step shows here when you run the sample from the Godot editor."
const NO_CODE_TEXT := "This step makes no SDK calls, so it has no code to show."
const TYPES := ["String", "int", "float", "bool", "Array", "Dictionary", "PackedByteArray", "PackedStringArray", "Vector2", "Callable", "EOSGRequest", "StringName"]

@onready var _code_tab: Button = %CodeTab
@onready var _how_tab: Button = %HowTab
@onready var _caption: Label = %Caption
@onready var _copy: Button = %Copy
@onready var _code: TextEdit = %Code
@onready var _how: MarginContainer = %How
@onready var _how_text: RichTextLabel = %HowText
@onready var _links: HFlowContainer = %Links
@onready var _empty: MarginContainer = %Empty
@onready var _empty_label: Label = $VB/Empty/Label
@onready var _toggle: Button = %Toggle
@onready var _tabs: MarginContainer = $VB/Tabs
@onready var _sep: HSeparator = $VB/Sep

var _collapsible := false
var _collapsed := false
var _code_tab_on := true
var _copy_timer: Timer


func _ready() -> void:
	add_to_group("themed")
	var group := ButtonGroup.new()
	_code_tab.button_group = group
	_how_tab.button_group = group
	_code_tab.toggled.connect(func(on): if on: _show_tab(true))
	_how_tab.toggled.connect(func(on): if on: _show_tab(false))
	_copy.pressed.connect(_on_copy)
	_how_text.meta_clicked.connect(func(meta): OS.shell_open(str(meta)))
	_code.syntax_highlighter = _highlighter()
	_toggle.pressed.connect(func(): _set_collapsed(not _collapsed))
	_copy_timer = Timer.new()
	_copy_timer.one_shot = true
	_copy_timer.wait_time = 1.6
	_copy_timer.timeout.connect(_reset_copy)
	add_child(_copy_timer)
	_show_tab(true)


func _on_copy() -> void:
	DisplayServer.clipboard_set(_code.text)
	_copy.text = "Copied"
	_copy.icon = COPIED_ICON
	_copy.add_theme_color_override("font_color", Palette.SUCCESS_TEXT)
	_copy.add_theme_color_override("icon_normal_color", Palette.SUCCESS_TEXT)
	_copy.add_theme_color_override("font_hover_color", Palette.SUCCESS_TEXT)
	_copy.add_theme_color_override("icon_hover_color", Palette.SUCCESS_TEXT)
	_copy_timer.start()


func _reset_copy() -> void:
	_copy.text = "Copy"
	_copy.icon = COPY_ICON
	for item in ["font_color", "icon_normal_color", "font_hover_color", "icon_hover_color"]:
		_copy.remove_theme_color_override(item)


func set_collapsible(on: bool) -> void:
	_collapsible = on
	_set_collapsed(on)


func _set_collapsed(on: bool) -> void:
	_collapsed = on and _collapsible
	_toggle.visible = _collapsible
	_toggle.text = "Show the code" if _collapsed else "Hide the code"
	_tabs.visible = not _collapsed
	_sep.visible = not _collapsed
	_show_tab(_code_tab_on)


func apply_palette() -> void:
	_code.syntax_highlighter = _highlighter()


func show_code(caption: String, code: String, empty_text := NO_SOURCE_TEXT) -> void:
	_reset_copy()
	_caption.text = caption
	_code.text = code
	_empty_label.text = empty_text
	_show_tab(_code_tab_on)


func set_how(text: String, docs: Array) -> void:
	_how_text.text = text
	for child in _links.get_children():
		child.queue_free()
	for doc in docs:
		var link := LinkButton.new()
		link.text = "%s ↗" % doc[0]
		link.uri = doc[1]
		link.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
		_links.add_child(link)


func select_code_tab() -> void:
	_code_tab.button_pressed = true
	if _collapsed:
		_set_collapsed(false)


func _show_tab(code: bool) -> void:
	_code_tab_on = code
	var open := not _collapsed
	_code.visible = open and code and _code.text != ""
	_empty.visible = open and code and _code.text == ""
	_copy.visible = code and _code.text != ""
	_caption.visible = code and not _collapsible
	_how.visible = open and not code


func _highlighter() -> CodeHighlighter:
	var h := CodeHighlighter.new()
	h.number_color = Palette.CODE_NUMBER
	h.symbol_color = Palette.CODE_SYMBOL
	h.function_color = Palette.CODE_FUNCTION
	h.member_variable_color = Palette.CODE_MEMBER
	for k in KEYWORDS:
		h.add_keyword_color(k, Palette.CODE_KEYWORD)
	for t in TYPES:
		h.add_keyword_color(t, Palette.CODE_TYPE)
	h.add_member_keyword_color("EOS", Palette.CODE_TYPE)
	h.add_color_region("\"", "\"", Palette.CODE_STRING, true)
	h.add_color_region("#", "", Palette.CODE_COMMENT, true)
	return h
