class_name ActivityItem
extends MarginContainer

var entry_id := ""

@onready var _dot: Dot = %Dot
@onready var _name: Label = %Name
@onready var _tag: Label = %Tag
@onready var _detail: Label = %Detail


func show_entry(entry: Dictionary) -> void:
	entry_id = entry.id
	var slot := int(entry.get("slot", 1))
	_dot.fill = PlayerLink.color(slot)
	_name.text = entry.name
	var parts: PackedStringArray = [PlayerLink.display_name(slot) if slot != PlayerLink.slot else "You"]
	if entry.get("ms", -1) >= 0:
		parts.append("%d ms" % entry.ms)
	if str(entry.get("detail", "")) != "":
		parts.append(Activity.render(str(entry.detail)))
	_detail.text = " · ".join(parts)
	match entry.status:
		"ok":
			_tag.theme_type_variation = &"TagSuccess"
			_tag.text = entry.get("result", "Success")
		"error":
			_tag.theme_type_variation = &"TagError"
			_tag.text = entry.get("result", "Error")
		"pending":
			_tag.theme_type_variation = &"TagNeutral"
			_tag.text = "Waiting"
		"event":
			_tag.theme_type_variation = &"TagEvent"
			_tag.text = "Event"
		"log":
			_tag.theme_type_variation = &"TagNeutral"
			_tag.text = entry.get("result", "Log")
		"warn":
			_tag.theme_type_variation = &"TagWarn"
			_tag.text = "Note"
		_:
			_tag.theme_type_variation = &"TagNeutral"
			_tag.text = "Note"
	_name.theme_type_variation = &"Strong" if entry.kind == "note" else &"Mono"
	if entry.kind == "log":
		_detail.text = str(entry.detail)


func _enter_tree() -> void:
	add_to_group("themed")


func apply_palette() -> void:
	queue_redraw()


func _draw() -> void:
	if get_index() > 0:
		draw_line(Vector2(0, 0), Vector2(size.x, 0), Palette.LINE, 1.0)
