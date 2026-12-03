class_name DataTable
extends PanelContainer

@onready var _grid: GridContainer = $VB/Grid
@onready var _empty: Label = $VB/Empty

var _columns := 1


func _bind() -> void:
	if _grid == null:
		_grid = $VB/Grid
		_empty = $VB/Empty


func set_columns(headers: Array) -> DataTable:
	_bind()
	_columns = headers.size()
	_grid.columns = _columns
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_empty.visible = true
	for h in headers:
		var l := Label.new()
		l.text = h
		l.theme_type_variation = &"Small"
		_grid.add_child(l)
	return self


func clear() -> void:
	_bind()
	for i in range(_grid.get_child_count() - 1, _columns - 1, -1):
		var c := _grid.get_child(i)
		_grid.remove_child(c)
		c.queue_free()
	_empty.visible = true


func add_row(cells: Array) -> void:
	_bind()
	for i in _columns:
		var cell = cells[i] if i < cells.size() else ""
		if cell is Control:
			_grid.add_child(cell)
		else:
			var l := Label.new()
			l.text = str(cell)
			l.theme_type_variation = &"Body"
			if i == 0:
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				l.custom_minimum_size.x = 80
				l.tooltip_text = l.text
				l.mouse_filter = Control.MOUSE_FILTER_PASS
			_grid.add_child(l)
	_empty.visible = false


func set_empty_text(text: String) -> DataTable:
	_bind()
	_empty.text = text
	return self


func row_count() -> int:
	return maxi(0, (_grid.get_child_count() - _columns) / maxi(1, _columns))
