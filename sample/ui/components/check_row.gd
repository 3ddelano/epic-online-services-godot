class_name CheckRow
extends HBoxContainer

@onready var _mark: Label = %Mark
@onready var _title: Label = %Title
@onready var _detail: Label = %Detail


func setup(status: String, title: String, detail: String) -> void:
	_title.text = title
	_detail.text = detail
	match status:
		"ok":
			_mark.theme_type_variation = &"TagSuccess"
			_mark.text = "Ready"
		"warn":
			_mark.theme_type_variation = &"TagWarn"
			_mark.text = "Check"
		"info":
			_mark.theme_type_variation = &"TagNeutral"
			_mark.text = "Info"
		_:
			_mark.theme_type_variation = &"TagError"
			_mark.text = "Missing"
