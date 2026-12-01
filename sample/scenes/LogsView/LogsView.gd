class_name LogsView
extends VBoxContainer

@onready var logs_label = %LogsLabel

var _print_to_stdout := "--eos-logs-stdout" in OS.get_cmdline_user_args()

func _ready() -> void:
	HPlatform.log_msg.connect(func(msg: EOS.Logging.LogMessage):
		log_msg(msg.level, msg.message, msg.category)
	)
	HPlatform.platform_initialized.connect(_on_platform_initialized)


func _on_platform_initialized() -> void:
	HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Info)


func log_msg(level: int, msg: String, category := ""):
	var color = "#ffffff"
	var level_str = "Info"
	match level:
		EOS.Logging.LogLevel.VeryVerbose:
			color = "#555555"
			level_str = "VeryVerbose"
		EOS.Logging.LogLevel.Verbose:
			color = "#aaaaaa"
			level_str = "Verbose"
		EOS.Logging.LogLevel.Warning:
			color = "#ffff00"
			level_str = "Warning"
		EOS.Logging.LogLevel.Error:
			color = "#bb0000"
			level_str = "Error"
		EOS.Logging.LogLevel.Fatal:
			color = "#ff0000"
			level_str = "Fatal"

	var _category = "LOG"
	if category != "":
		_category = category

	var darkened_color = Color(color).darkened(0.2).to_html(true)
	var to_print = "[color=#%s]%s\t%s\t[/color][color=%s]%s[/color]" % [darkened_color, _category, level_str, color, msg]
	logs_label.text += to_print + "\n"
	if _print_to_stdout:
		print_rich(to_print)
