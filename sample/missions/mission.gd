class_name Mission
extends Node

const FIELD := preload("res://ui/components/Field.tscn")
const TABLE := preload("res://ui/components/DataTable.tscn")

var info: Dictionary
var page
var guest := false
var steps: Array[StepRow] = []
var _started := false


func lead() -> String:
	return ""


func guest_lead() -> String:
	return lead()


func build() -> void:
	pass


func build_guest() -> void:
	build()


func how_it_works() -> String:
	return ""


func docs() -> Array:
	return []


func banners() -> Array:
	return []


func needs_login() -> bool:
	return info.get("login", true)


func on_start() -> void:
	pass


func cleanup() -> void:
	pass


func can_start() -> bool:
	return not needs_login() or HAuth.is_logged_in()


func started() -> void:
	if _started:
		return
	_started = true
	on_start()


func add_step(id: String, title: String, description := "", region := "") -> StepRow:
	var row: StepRow = page.add_step(id, title, description, region if region != "" else id)
	steps.append(row)
	return row


func step(id: String) -> StepRow:
	for row in steps:
		if row.id == id:
			return row
	push_error("Unknown step %s" % id)
	return null


func done(id: String, detail := "") -> void:
	step(id).set_state(StepRow.State.DONE, detail)
	page.update_flow()


func failed(id: String, detail: Variant) -> void:
	var text := str(detail)
	if detail is Dictionary:
		text = "Failed: %s" % EOS.result_str(detail.get("result_code", EOS.Result.UnexpectedError))
	elif detail is int:
		text = "Failed: %s" % EOS.result_str(detail)
	step(id).set_state(StepRow.State.FAILED, text)
	page.update_flow()


func waiting(id: String, text: String) -> void:
	step(id).set_state(StepRow.State.WAITING, text)
	page.update_flow()


func skip(id: String, text: String) -> void:
	step(id).set_state(StepRow.State.SKIPPED, text)
	page.update_flow()


func is_step_done(id: String) -> bool:
	return step(id).is_finished()


func track(request: EOSGRequest, call_name: String, detail := "") -> EOSGRequest:
	return Activity.track(request, call_name, detail)


func record(call_name: String, code: int, detail := "") -> int:
	Activity.record_result(call_name, code, detail)
	return code


func ok(ret: Variant) -> bool:
	if ret is Dictionary:
		return EOS.is_success(ret.get("result_code", EOS.Result.UnexpectedError))
	return EOS.is_success(ret)


func result_text(ret: Variant) -> String:
	if ret is Dictionary:
		return EOS.result_str(ret.get("result_code", EOS.Result.UnexpectedError))
	return EOS.result_str(ret)


func local_user_id() -> String:
	return HAuth.product_user_id


func epic_account_id() -> String:
	return HAuth.epic_account_id


func partner_user_id() -> String:
	return PlayerLink.partner_product_user_id()


func partner_name() -> String:
	return PlayerLink.display_name(PlayerLink.partner_slot()) if PlayerLink.is_partner_online() else "Player 2"


func who(user_id: String) -> String:
	return PlayerLink.label_for_user(user_id)


func field(label: String, control: Control) -> Field:
	var f: Field = FIELD.instantiate()
	f.name = label.validate_node_name()
	control.name = "Input"
	return f.setup(label, control)


func row(controls: Array) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	for c in controls:
		hb.add_child(c)
	return hb


func text_input(placeholder := "", text := "") -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.text = text
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return e


func number_input(min_value: float, max_value: float, value: float, step_size := 1.0) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = min_value
	s.max_value = max_value
	s.step = step_size
	s.value = value
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


func option_input(items: Array, selected := 0) -> OptionButton:
	var o := OptionButton.new()
	for item in items:
		o.add_item(str(item))
	if items.size() > 0:
		o.select(clampi(selected, 0, items.size() - 1))
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return o


func check_input(text: String, on := false) -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.set(&"autowrap_mode", TextServer.AUTOWRAP_WORD_SMART)
	c.button_pressed = on
	return c


func small_button(text: String, callback: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = text.validate_node_name()
	b.text = text
	b.theme_type_variation = &"SmallPrimaryButton" if primary else &"SmallButton"
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(callback)
	return b


func note_label(text: String, variation := &"Muted") -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func table(headers: Array, empty_text := "Nothing yet.") -> DataTable:
	var t: DataTable = TABLE.instantiate()
	return t.set_columns(headers).set_empty_text(empty_text)


func toast(text: String) -> void:
	get_tree().call_group("toast_host", "show_toast", text)


func utc_time(unix_time: int) -> String:
	return "%s UTC" % Time.get_datetime_string_from_unix_time(unix_time, true)


func short_id(id: String) -> String:
	return id.substr(0, 8) + "…" if id.length() > 10 else id
