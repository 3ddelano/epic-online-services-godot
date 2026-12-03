class_name Palette
extends RefCounted

const LIGHT := {
	INK = "#15181c", INK_2 = "#4b535d", INK_3 = "#6b737e", INK_4 = "#9aa3ad",
	LINE = "#dfe3e8", LINE_STRONG = "#c3c9d1", RAIL = "#eceff2", RAIL_HOVER = "#e3e7eb", RAIL_PRESSED = "#dde2e7",
	PAPER = "#ffffff", SUBTLE = "#f7f9fb", ACTIVE = "#f3f6fa",
	PRIMARY_HOVER = "#2a2f36", PRIMARY_PRESSED = "#000000", PRIMARY_DISABLED = "#aab1ba", PRIMARY_DISABLED_TEXT = "#f3f5f7",
	SELECTION = "#cfe0ff", FOCUS = "#2f6fdf", SCROLL = "#cdd3da", SCROLL_HOVER = "#b5bcc5",
	SUCCESS = "#12a37f", SUCCESS_TEXT = "#0b6e55", SUCCESS_BG = "#e3f5ee",
	EVENT_TEXT = "#2456b8", EVENT_BG = "#e8effc", EVENT_BORDER = "#c9d8f5",
	WARN = "#c98a12", WARN_TEXT = "#8a5a00", WARN_BG = "#fdf2dc", WARN_BORDER = "#f1d9a3",
	ERROR = "#d64040", ERROR_TEXT = "#a12828", ERROR_BG = "#fde8e8", ERROR_BORDER = "#f3c4c4",
	NEUTRAL_BG = "#eef1f4",
	CODE_KEYWORD = "#8a3ffc", CODE_FUNCTION = "#2f6fdf", CODE_STRING = "#0f7b5f", CODE_NUMBER = "#c2410c",
	CODE_MEMBER = "#2a2f36", CODE_SYMBOL = "#6b737e", CODE_TYPE = "#0e7490", CODE_COMMENT = "#9aa3ad",
	SHADOW = "#15181c1f", SCRIM = "#15181c66",
}

const DARK := {
	INK = "#eceef1", INK_2 = "#b8bfc8", INK_3 = "#8f98a3", INK_4 = "#626a75",
	LINE = "#2a3037", LINE_STRONG = "#3b424b", RAIL = "#111317", RAIL_HOVER = "#1b1f25", RAIL_PRESSED = "#22272e",
	PAPER = "#171a1f", SUBTLE = "#1b1f25", ACTIVE = "#20252c",
	PRIMARY_HOVER = "#ffffff", PRIMARY_PRESSED = "#cfd4da", PRIMARY_DISABLED = "#3b424b", PRIMARY_DISABLED_TEXT = "#8f98a3",
	SELECTION = "#2b4a80", FOCUS = "#6b9bf2", SCROLL = "#353c45", SCROLL_HOVER = "#4a525c",
	SUCCESS = "#2fbf8f", SUCCESS_TEXT = "#6fdcb5", SUCCESS_BG = "#12362a",
	EVENT_TEXT = "#9cbcff", EVENT_BG = "#182a47", EVENT_BORDER = "#263f69",
	WARN = "#e0a83a", WARN_TEXT = "#f1c76f", WARN_BG = "#3a2d12", WARN_BORDER = "#5a4519",
	ERROR = "#f06464", ERROR_TEXT = "#ff9e9e", ERROR_BG = "#3e1b1d", ERROR_BORDER = "#5e2a2d",
	NEUTRAL_BG = "#262b32",
	CODE_KEYWORD = "#c4a5ff", CODE_FUNCTION = "#82b1ff", CODE_STRING = "#6fdcb0", CODE_NUMBER = "#ffad74",
	CODE_MEMBER = "#d6dbe1", CODE_SYMBOL = "#8f98a3", CODE_TYPE = "#67d4e6", CODE_COMMENT = "#626a75",
	SHADOW = "#00000066", SCRIM = "#0000008c",
}

static var dark := false
static var INK: Color
static var INK_2: Color
static var INK_3: Color
static var INK_4: Color
static var LINE: Color
static var LINE_STRONG: Color
static var RAIL: Color
static var RAIL_HOVER: Color
static var RAIL_PRESSED: Color
static var PAPER: Color
static var SUBTLE: Color
static var ACTIVE: Color
static var PRIMARY_HOVER: Color
static var PRIMARY_PRESSED: Color
static var PRIMARY_DISABLED: Color
static var PRIMARY_DISABLED_TEXT: Color
static var SELECTION: Color
static var FOCUS: Color
static var SCROLL: Color
static var SCROLL_HOVER: Color
static var SUCCESS: Color
static var SUCCESS_TEXT: Color
static var SUCCESS_BG: Color
static var EVENT_TEXT: Color
static var EVENT_BG: Color
static var EVENT_BORDER: Color
static var WARN: Color
static var WARN_TEXT: Color
static var WARN_BG: Color
static var WARN_BORDER: Color
static var ERROR: Color
static var ERROR_TEXT: Color
static var ERROR_BG: Color
static var ERROR_BORDER: Color
static var NEUTRAL_BG: Color
static var CODE_KEYWORD: Color
static var CODE_FUNCTION: Color
static var CODE_STRING: Color
static var CODE_NUMBER: Color
static var CODE_MEMBER: Color
static var CODE_SYMBOL: Color
static var CODE_TYPE: Color
static var CODE_COMMENT: Color
static var SHADOW: Color
static var SCRIM: Color

const ON_COLOR := Color("#ffffff")
const FONT_REGULAR := "res://ui/fonts/Geist-Regular.ttf"
const FONT_MEDIUM := "res://ui/fonts/Geist-Medium.ttf"
const FONT_SEMIBOLD := "res://ui/fonts/Geist-SemiBold.ttf"
const FONT_BOLD := "res://ui/fonts/Geist-Bold.ttf"
const FONT_MONO := "res://ui/fonts/GeistMono-Regular.ttf"
const FONT_MONO_MEDIUM := "res://ui/fonts/GeistMono-Medium.ttf"


static func _static_init() -> void:
	use(false)


static func use(dark_mode: bool) -> void:
	dark = dark_mode
	var values: Dictionary = DARK if dark_mode else LIGHT
	INK = Color(values.INK)
	INK_2 = Color(values.INK_2)
	INK_3 = Color(values.INK_3)
	INK_4 = Color(values.INK_4)
	LINE = Color(values.LINE)
	LINE_STRONG = Color(values.LINE_STRONG)
	RAIL = Color(values.RAIL)
	RAIL_HOVER = Color(values.RAIL_HOVER)
	RAIL_PRESSED = Color(values.RAIL_PRESSED)
	PAPER = Color(values.PAPER)
	SUBTLE = Color(values.SUBTLE)
	ACTIVE = Color(values.ACTIVE)
	PRIMARY_HOVER = Color(values.PRIMARY_HOVER)
	PRIMARY_PRESSED = Color(values.PRIMARY_PRESSED)
	PRIMARY_DISABLED = Color(values.PRIMARY_DISABLED)
	PRIMARY_DISABLED_TEXT = Color(values.PRIMARY_DISABLED_TEXT)
	SELECTION = Color(values.SELECTION)
	FOCUS = Color(values.FOCUS)
	SCROLL = Color(values.SCROLL)
	SCROLL_HOVER = Color(values.SCROLL_HOVER)
	SUCCESS = Color(values.SUCCESS)
	SUCCESS_TEXT = Color(values.SUCCESS_TEXT)
	SUCCESS_BG = Color(values.SUCCESS_BG)
	EVENT_TEXT = Color(values.EVENT_TEXT)
	EVENT_BG = Color(values.EVENT_BG)
	EVENT_BORDER = Color(values.EVENT_BORDER)
	WARN = Color(values.WARN)
	WARN_TEXT = Color(values.WARN_TEXT)
	WARN_BG = Color(values.WARN_BG)
	WARN_BORDER = Color(values.WARN_BORDER)
	ERROR = Color(values.ERROR)
	ERROR_TEXT = Color(values.ERROR_TEXT)
	ERROR_BG = Color(values.ERROR_BG)
	ERROR_BORDER = Color(values.ERROR_BORDER)
	NEUTRAL_BG = Color(values.NEUTRAL_BG)
	CODE_KEYWORD = Color(values.CODE_KEYWORD)
	CODE_FUNCTION = Color(values.CODE_FUNCTION)
	CODE_STRING = Color(values.CODE_STRING)
	CODE_NUMBER = Color(values.CODE_NUMBER)
	CODE_MEMBER = Color(values.CODE_MEMBER)
	CODE_SYMBOL = Color(values.CODE_SYMBOL)
	CODE_TYPE = Color(values.CODE_TYPE)
	CODE_COMMENT = Color(values.CODE_COMMENT)
	SHADOW = Color(values.SHADOW)
	SCRIM = Color(values.SCRIM)
