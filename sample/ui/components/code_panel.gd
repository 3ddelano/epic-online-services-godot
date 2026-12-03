class_name CodePanel
extends PanelContainer

const KEYWORDS := ["var", "const", "func", "await", "if", "elif", "else", "for", "in", "while", "return", "and", "or", "not", "match", "true", "false", "null", "self", "extends", "class_name", "signal", "static", "break", "continue", "pass", "is", "as"]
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


func _ready() -> void:
	var group := ButtonGroup.new()
	_code_tab.button_group = group
	_how_tab.button_group = group
	_code_tab.toggled.connect(func(on): if on: _show_tab(true))
	_how_tab.toggled.connect(func(on): if on: _show_tab(false))
	_copy.pressed.connect(func(): DisplayServer.clipboard_set(_code.text))
	_how_text.meta_clicked.connect(func(meta): OS.shell_open(str(meta)))
	_code.syntax_highlighter = _highlighter()
	_show_tab(true)


func show_code(caption: String, code: String) -> void:
	_caption.text = caption
	_code.text = code
	_empty.visible = code == ""
	_code.visible = code != "" and _code_tab.button_pressed
	_copy.visible = code != "" and _code_tab.button_pressed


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


func _show_tab(code: bool) -> void:
	_code.visible = code and _code.text != ""
	_empty.visible = code and _code.text == ""
	_copy.visible = code and _code.text != ""
	_caption.visible = code
	_how.visible = not code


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
	h.add_color_region("#", "", Palette.INK_4, true)
	return h
