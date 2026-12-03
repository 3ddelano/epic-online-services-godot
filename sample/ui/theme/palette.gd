class_name Palette
extends RefCounted

const INK := Color("#15181c")
const INK_2 := Color("#4b535d")
const INK_3 := Color("#6b737e")
const INK_4 := Color("#9aa3ad")
const LINE := Color("#dfe3e8")
const LINE_STRONG := Color("#c3c9d1")
const RAIL := Color("#eceff2")
const PAPER := Color("#ffffff")
const SUBTLE := Color("#f7f9fb")
const ACTIVE := Color("#f3f6fa")

const PLAYER_1 := Color("#2f6fdf")
const PLAYER_2 := Color("#d9467a")

const SUCCESS := Color("#12a37f")
const SUCCESS_TEXT := Color("#0b6e55")
const SUCCESS_BG := Color("#e3f5ee")
const EVENT_TEXT := Color("#2456b8")
const EVENT_BG := Color("#e8effc")
const WARN := Color("#c98a12")
const WARN_TEXT := Color("#8a5a00")
const WARN_BG := Color("#fdf2dc")
const ERROR := Color("#d64040")
const ERROR_TEXT := Color("#a12828")
const ERROR_BG := Color("#fde8e8")
const NEUTRAL_BG := Color("#eef1f4")

const CODE_KEYWORD := Color("#8a3ffc")
const CODE_FUNCTION := Color("#2f6fdf")
const CODE_STRING := Color("#0f7b5f")
const CODE_NUMBER := Color("#c2410c")
const CODE_MEMBER := Color("#2a2f36")
const CODE_SYMBOL := Color("#6b737e")
const CODE_TYPE := Color("#0e7490")

const FONT_REGULAR := "res://ui/fonts/Geist-Regular.ttf"
const FONT_MEDIUM := "res://ui/fonts/Geist-Medium.ttf"
const FONT_SEMIBOLD := "res://ui/fonts/Geist-SemiBold.ttf"
const FONT_BOLD := "res://ui/fonts/Geist-Bold.ttf"
const FONT_MONO := "res://ui/fonts/GeistMono-Regular.ttf"
const FONT_MONO_MEDIUM := "res://ui/fonts/GeistMono-Medium.ttf"


static func player_color(role: String) -> Color:
	return PLAYER_2 if role == "guest" else PLAYER_1
