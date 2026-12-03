class_name PopoverPlacement
extends RefCounted

const MARGIN := 8


static func place(popup: PopupPanel, anchor: Control) -> void:
	var view := anchor.get_viewport().get_visible_rect().size
	popup.max_size = Vector2i(int(view.x) - MARGIN * 2, int(view.y) - MARGIN * 2)
	popup.reset_size()
	var rect := anchor.get_global_rect()
	var x := clampi(int(rect.end.x - popup.size.x), MARGIN, maxi(MARGIN, int(view.x) - popup.size.x - MARGIN))
	var y := int(rect.end.y + 8)
	popup.popup(Rect2i(Vector2i(x, y), popup.size))
