extends SceneTree

const VERIFY_DIR_ARG := "--eosg-verify-dir="


func _initialize() -> void:
	var dir := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(VERIFY_DIR_ARG):
			dir = arg.substr(VERIFY_DIR_ARG.length())
	if dir.is_empty():
		printerr("[eosg-verify] missing %s<dir> user arg" % VERIFY_DIR_ARG)
		quit(2)
		return

	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	change_scene_to_file(main_scene)

	var driver := Driver.new()
	driver.name = "EOSGVerifyDriver"
	driver.dir = dir
	root.add_child.call_deferred(driver)


class Driver extends Node:
	var dir: String
	var _busy := false
	var _next_ref := 1
	var _ref_by_instance_id := {}
	var _instance_id_by_ref := {}
	var _auth_events: Array[String] = []
	var _last_login_error := ""

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		DirAccess.make_dir_recursive_absolute(dir.path_join("req"))
		DirAccess.make_dir_recursive_absolute(dir.path_join("res"))
		var hauth := get_node_or_null("/root/HAuth")
		if hauth:
			hauth.logged_in.connect(func(): _auth_events.append("logged_in"))
			hauth.logged_out.connect(func(): _auth_events.append("logged_out"))
			hauth.login_error.connect(func(code): _on_login_error(code))
		_write_json(dir.path_join("harness.json"), {
			"pid": OS.get_process_id(),
			"godot": Engine.get_version_info().string,
		})
		print("[eosg-verify] harness ready dir=%s" % dir)

	func _on_login_error(code) -> void:
		var eos = load("res://addons/epic-online-services-godot/eos.gd")
		_last_login_error = str(eos.result_str(code)) if eos else str(code)
		_auth_events.append("login_error:" + _last_login_error)

	func _process(_delta: float) -> void:
		if _busy:
			return
		var req_dir := dir.path_join("req")
		var files := Array(DirAccess.get_files_at(req_dir)).filter(func(f): return f.ends_with(".json"))
		if files.is_empty():
			return
		files.sort()
		_busy = true
		_serve(req_dir.path_join(files[0]))

	func _serve(path: String) -> void:
		var id := path.get_file().get_basename()
		var text := FileAccess.get_file_as_string(path)
		DirAccess.remove_absolute(path)
		var req = JSON.parse_string(text)
		var reply: Dictionary
		if typeof(req) != TYPE_DICTIONARY or not req.has("cmd"):
			reply = _err("bad_request", "request is not a JSON object with a cmd field")
		else:
			reply = await _dispatch(str(req.cmd), req.get("args", {}))
		_write_json(dir.path_join("res").path_join(id + ".json"), reply)
		_busy = false

	func _dispatch(cmd: String, a: Dictionary) -> Dictionary:
		match cmd:
			"ping":
				return _ok(_state())
			"snapshot":
				return _snapshot(a)
			"get":
				return _get_cmd(a)
			"click":
				return await _click(a)
			"type":
				return await _type(a)
			"select":
				return await _select(a)
			"key":
				return await _key_cmd(a)
			"scroll":
				return await _scroll(a)
			"wait":
				return await _wait(a)
			"screenshot":
				return await _screenshot(a)
			"quit":
				_quit_via_close_request.call_deferred()
				return _ok({"quitting": true})
		return _err("unknown_command", "unknown harness command '%s'" % cmd)

	#region State

	func _state() -> Dictionary:
		var s := {
			"pid": OS.get_process_id(),
			"godot": Engine.get_version_info().string,
			"scene": str(get_tree().current_scene.name) if get_tree().current_scene else "",
			"fps": Engine.get_frames_per_second(),
			"product_user_id": "",
			"epic_account_id": "",
			"display_name": "",
			"auth_events": _auth_events.slice(-5),
			"last_login_error": _last_login_error,
		}
		var hauth := get_node_or_null("/root/HAuth")
		if hauth:
			s.product_user_id = str(hauth.product_user_id)
			s.epic_account_id = str(hauth.epic_account_id)
			s.display_name = str(hauth.display_name) if hauth.display_name != null else ""
		return s

	#endregion

	#region Targets

	func _ref_of(n: Node) -> String:
		var iid := n.get_instance_id()
		if not _ref_by_instance_id.has(iid):
			var r := "e%d" % _next_ref
			_next_ref += 1
			_ref_by_instance_id[iid] = r
			_instance_id_by_ref[r] = iid
		return "@" + _ref_by_instance_id[iid]

	func _resolve(target: String) -> Dictionary:
		if target.begins_with("@") and target.substr(1).trim_prefix("e").is_valid_int():
			var r := target.substr(1)
			if not _instance_id_by_ref.has(r):
				return {"error": _err("unknown_ref", "ref %s was never issued by this instance" % target, "run snapshot to get current refs")}
			var obj := instance_from_id(_instance_id_by_ref[r])
			if obj == null or not (obj is Node) or not (obj as Node).is_inside_tree():
				return {"error": _err("stale_ref", "ref %s points to a node that no longer exists" % target, "run snapshot to get current refs")}
			return {"node": obj}
		if target.begins_with("/root"):
			var n := get_node_or_null(NodePath(target))
			if n == null:
				return {"error": _err("not_found", "no node at %s" % target, "run snapshot to see available nodes")}
			return {"node": n}
		var matches: Array[Node] = []
		_find_suffix(get_tree().root, "/" + target.trim_prefix("/"), matches)
		if matches.is_empty():
			return {"error": _err("not_found", "no node path ends with '%s'" % target, "run snapshot --all to see node names")}
		if matches.size() > 1:
			var paths := matches.slice(0, 5).map(func(m): return str(m.get_path()))
			return {"error": _err("ambiguous_target", "'%s' matches %d nodes: %s" % [target, matches.size(), ", ".join(paths)], "use a longer path suffix or a ref")}
		return {"node": matches[0]}

	func _find_suffix(n: Node, suffix: String, out: Array[Node]) -> void:
		if n == self:
			return
		if str(n.get_path()).ends_with(suffix):
			out.append(n)
		for c in n.get_children(true):
			_find_suffix(c, suffix, out)

	func _resolve_control(target: String) -> Dictionary:
		var r := _resolve(str(target))
		if r.has("error"):
			return r
		if not (r.node is Control):
			return {"error": _err("not_a_control", "%s is a %s, not a Control" % [target, r.node.get_class()])}
		return r

	#endregion

	#region Describe

	func _short_type(n: Node) -> String:
		return n.get_class()

	func _text_of(n: Node) -> String:
		if n is LineEdit:
			var le := n as LineEdit
			if le.secret and not le.text.is_empty():
				return "<secret %d chars>" % le.text.length()
			return le.text
		if n is TextEdit:
			return (n as TextEdit).text
		if n is RichTextLabel:
			return (n as RichTextLabel).get_parsed_text()
		if n is Label:
			return (n as Label).text
		if n is Button:
			return (n as Button).text
		if n is TabContainer:
			var tc := n as TabContainer
			return tc.get_tab_title(tc.current_tab) if tc.current_tab >= 0 else ""
		if n is PopupMenu:
			var pm := n as PopupMenu
			var items: Array[String] = []
			for i in pm.item_count:
				var t := pm.get_item_text(i)
				if i == pm.get_focused_item():
					t = ">" + t
				items.append(t)
			return " | ".join(items)
		return ""

	func _flags_of(n: Node) -> Array[String]:
		var f: Array[String] = []
		if n is BaseButton:
			var b := n as BaseButton
			if b.disabled:
				f.append("disabled")
			if b.toggle_mode and b.button_pressed:
				f.append("pressed")
		if n is OptionButton:
			f.append("selected=%d" % (n as OptionButton).selected)
		if n is LineEdit:
			var le := n as LineEdit
			if not le.editable:
				f.append("readonly")
			if le.text.is_empty() and not le.placeholder_text.is_empty():
				f.append("placeholder=" + le.placeholder_text)
		if n is Range and not (n is ScrollBar):
			f.append("value=%s" % (n as Range).value)
		if n is TabContainer:
			f.append("tab=%d/%d" % [(n as TabContainer).current_tab, (n as TabContainer).get_tab_count()])
		if n is Control:
			var c := n as Control
			if c.has_focus():
				f.append("focused")
			if c.size.x <= 0 or c.size.y <= 0:
				f.append("zero_size")
			elif not _on_screen(c):
				f.append("offscreen")
		return f

	func _is_interesting(n: Node) -> bool:
		if n is BaseButton or n is LineEdit or n is TextEdit or n is Range or n is ItemList \
				or n is Tree or n is TabBar or n is TabContainer or n is PopupMenu:
			return not (n is ScrollBar)
		if n is Label or n is RichTextLabel:
			return not _text_of(n).strip_edges().is_empty()
		return false

	func _visible(n: Node) -> bool:
		if n is Window:
			return (n as Window).visible
		if n is CanvasItem:
			return (n as CanvasItem).is_visible_in_tree()
		return true

	func _on_screen(c: Control) -> bool:
		var vp_rect := c.get_viewport().get_visible_rect()
		var r := c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)
		return vp_rect.intersects(r) and r.size.x > 0 and r.size.y > 0

	func _row(n: Node, full: bool) -> Dictionary:
		var text := _text_of(n).replace("\n", " ").strip_edges()
		var row := {
			"ref": _ref_of(n),
			"type": _short_type(n),
			"name": str(n.name),
			"text": text,
			"state": " ".join(_flags_of(n)),
		}
		if full:
			row["path"] = str(n.get_path())
		return row

	#endregion

	#region Commands

	func _snapshot(a: Dictionary) -> Dictionary:
		var start: Node = get_tree().current_scene
		if a.get("root", ""):
			var r := _resolve(str(a.root))
			if r.has("error"):
				return r.error
			start = r.node
		if start == null:
			return _err("no_scene", "main scene is not loaded yet", "wait a moment and retry")
		var include_all: bool = a.get("all", false)
		var full: bool = a.get("full", false)
		var rows: Array = []
		var counts := {"hidden": 0, "skipped": 0}
		_walk(start, include_all, full, rows, counts)
		return _ok({
			"root": str(start.get_path()),
			"shown": rows.size(),
			"hidden": counts.hidden,
			"skipped": counts.skipped,
			"nodes": rows,
		})

	func _walk(n: Node, include_all: bool, full: bool, rows: Array, counts: Dictionary) -> void:
		if n == self:
			return
		if not _visible(n):
			counts.hidden += 1 + _count_descendants(n)
			return
		if include_all or _is_interesting(n):
			rows.append(_row(n, full))
		else:
			counts.skipped += 1
		# Internal children are engine-owned (scrollbars, popup menus); only descend into visible popups.
		var own := n.get_children(false)
		for c in n.get_children(true):
			if own.has(c) or (c is Window and (c as Window).visible):
				_walk(c, include_all, full, rows, counts)

	func _count_descendants(n: Node) -> int:
		var total := 0
		for c in n.get_children():
			total += 1 + _count_descendants(c)
		return total

	func _get_cmd(a: Dictionary) -> Dictionary:
		var r := _resolve(str(a.get("target", "")))
		if r.has("error"):
			return r.error
		var n: Node = r.node
		var d := _row(n, true)
		d["text"] = _text_of(n)
		d["visible"] = _visible(n)
		if n is Control:
			var c := n as Control
			var rect := c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)
			d["rect"] = "%d,%d %dx%d" % [rect.position.x, rect.position.y, rect.size.x, rect.size.y]
			d["tooltip"] = c.tooltip_text
		if n is OptionButton:
			var ob := n as OptionButton
			var items: Array = []
			for i in ob.item_count:
				items.append({"index": i, "text": ob.get_item_text(i), "disabled": ob.is_item_disabled(i), "selected": i == ob.selected})
			d["items"] = items
		if n is ItemList:
			var il := n as ItemList
			var items: Array = []
			for i in il.item_count:
				items.append({"index": i, "text": il.get_item_text(i), "disabled": il.is_item_disabled(i), "selected": il.is_selected(i)})
			d["items"] = items
		var kids: Array = []
		for c in n.get_children():
			kids.append(str(c.name))
		d["children"] = kids
		return _ok(d)

	func _center_in_window(c: Control) -> Vector2:
		var local_center := c.get_global_transform_with_canvas() * (c.size / 2.0)
		return c.get_viewport().get_screen_transform() * local_center

	func _hovered(c: Control) -> Control:
		return c.get_viewport().gui_get_hovered_control()

	func _scroll_container_of(c: Control) -> ScrollContainer:
		var n := c.get_parent()
		while n != null and not (n is Window):
			if n is ScrollContainer:
				return n as ScrollContainer
			n = n.get_parent()
		return null

	func _clipped_by(c: Control) -> ScrollContainer:
		var sc := _scroll_container_of(c)
		while sc != null:
			if not sc.get_global_rect().has_point(c.get_global_rect().get_center()):
				return sc
			sc = _scroll_container_of(sc)
		return null

	func _move_mouse(pos: Vector2) -> void:
		var ev := InputEventMouseMotion.new()
		ev.position = pos
		ev.global_position = pos
		Input.parse_input_event(ev)
		await _frames(2)

	func _mouse_button(pos: Vector2, pressed: bool, double := false) -> void:
		var ev := InputEventMouseButton.new()
		ev.position = pos
		ev.global_position = pos
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.pressed = pressed
		ev.double_click = double
		Input.parse_input_event(ev)
		await _frames(1)

	func _click_control(c: Control, point_override = null) -> Dictionary:
		if not c.is_visible_in_tree():
			return _err("not_visible", "%s is not visible" % c.name, "wait --visible first, or snapshot to see what is shown")
		if not _on_screen(c):
			return _err("offscreen", "%s is outside the visible viewport" % c.name)
		var clip := _clipped_by(c) if point_override == null else null
		if clip != null:
			return _err("clipped", "%s is scrolled out of view in %s" % [c.name, clip.name], "eosg scroll <instance> <target> --to <target>")
		var pos: Vector2 = point_override if point_override != null else _center_in_window(c)
		await _move_mouse(pos)
		var hit := _hovered(c)
		var note := ""
		if hit != c and not (hit != null and c.is_ancestor_of(hit)):
			if hit != null and hit.is_ancestor_of(c) and c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
				note = "target ignores mouse; click lands on %s" % hit.name
			else:
				var on_top := ("%s (%s)" % [hit.get_path(), hit.get_class()]) if hit else "nothing"
				return _err("occluded", "click point %s on %s hits %s instead" % [pos, c.name, on_top], "close the overlay or popup on top, then retry")
		var d := {"clicked": _ref_of(c), "name": str(c.name), "point": "%d,%d" % [pos.x, pos.y], "hit": str(hit.name) if hit else ""}
		var was_disabled := c is BaseButton and (c as BaseButton).disabled
		await _mouse_button(pos, true)
		await _mouse_button(pos, false)
		await _frames(2)
		if note:
			d["note"] = note
		if was_disabled:
			d["warning"] = "target is disabled; the click had no effect"
		elif not is_instance_valid(c) or not c.is_inside_tree():
			d["removed"] = true
		return _ok(d)

	func _wheel(pos: Vector2, button: MouseButton) -> void:
		for pressed in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.position = pos
			ev.global_position = pos
			ev.button_index = button
			ev.factor = 1.0
			ev.pressed = pressed
			Input.parse_input_event(ev)
		await _frames(2)

	func _scroll(a: Dictionary) -> Dictionary:
		var r := _resolve_control(str(a.get("target", "")))
		if r.has("error"):
			return r.error
		var c: Control = r.node
		var sc: ScrollContainer = c as ScrollContainer if c is ScrollContainer else _scroll_container_of(c)
		if sc == null:
			return _err("not_scrollable", "%s is not inside a ScrollContainer" % c.name)
		if not sc.is_visible_in_tree() or not _on_screen(sc):
			return _err("not_visible", "%s is not visible" % sc.name)
		var goal: Control = null
		if str(a.get("to", "")) != "":
			var g := _resolve_control(str(a.to))
			if g.has("error"):
				return g.error
			goal = g.node
			if not sc.is_ancestor_of(goal):
				return _err("not_in_container", "%s is not inside %s" % [goal.name, sc.name])
		var pos := _center_in_window(sc)
		await _move_mouse(pos)
		var hit := _hovered(sc)
		if hit != sc and not (hit != null and sc.is_ancestor_of(hit)):
			var on_top := ("%s (%s)" % [hit.get_path(), hit.get_class()]) if hit else "nothing"
			return _err("occluded", "wheel point %s on %s hits %s instead" % [pos, sc.name, on_top], "close the overlay or popup on top, then retry")
		var start := sc.scroll_vertical
		var steps := 0
		if goal == null:
			var amount := int(a.get("amount", 3))
			var button := MOUSE_BUTTON_WHEEL_UP if amount < 0 else MOUSE_BUTTON_WHEEL_DOWN
			for i in absi(amount):
				await _wheel(pos, button)
				steps += 1
		else:
			while steps < 100:
				var view := sc.get_global_rect()
				var target := goal.get_global_rect()
				if target.position.y < view.position.y:
					await _wheel(pos, MOUSE_BUTTON_WHEEL_UP)
				elif target.end.y > view.end.y:
					await _wheel(pos, MOUSE_BUTTON_WHEEL_DOWN)
				else:
					break
				steps += 1
			var final_view := sc.get_global_rect()
			var final_target := goal.get_global_rect()
			if final_target.position.y < final_view.position.y or final_target.end.y > final_view.end.y:
				return _err("not_reached", "%s is still not fully visible after %d wheel steps" % [goal.name, steps])
		return _ok({"scrolled": _ref_of(sc), "name": str(sc.name), "wheel_steps": steps, "scroll_vertical": "%d -> %d" % [start, sc.scroll_vertical]})

	func _click(a: Dictionary) -> Dictionary:
		var r := _resolve_control(str(a.get("target", "")))
		if r.has("error"):
			return r.error
		return await _click_control(r.node)

	func _key_event(keycode: Key, unicode: int, pressed: bool, mods: Dictionary = {}) -> void:
		var ev := InputEventKey.new()
		ev.keycode = keycode
		ev.physical_keycode = keycode
		ev.unicode = unicode
		ev.pressed = pressed
		ev.shift_pressed = mods.get("shift", false)
		ev.ctrl_pressed = mods.get("ctrl", false)
		ev.alt_pressed = mods.get("alt", false)
		ev.meta_pressed = mods.get("meta", false)
		Input.parse_input_event(ev)

	func _press(keycode: Key, mods: Dictionary = {}) -> void:
		_key_event(keycode, 0, true, mods)
		_key_event(keycode, 0, false, mods)
		await _frames(1)

	func _parse_combo(combo: String) -> Dictionary:
		var mods := {}
		var key_name := ""
		for part in combo.split("+"):
			var p := part.strip_edges()
			match p.to_lower():
				"shift": mods.shift = true
				"ctrl", "control": mods.ctrl = true
				"alt", "option": mods.alt = true
				"cmd", "meta", "command", "super": mods.meta = true
				_:
					if not key_name.is_empty():
						return {"error": _err("bad_key", "'%s' has more than one non-modifier key ('%s', '%s')" % [combo, key_name, p], "use one key plus modifiers, e.g. Ctrl+A or Cmd+A")}
					key_name = p
		var code := OS.find_keycode_from_string(key_name)
		if code == KEY_NONE:
			return {"error": _err("bad_key", "unknown key '%s' in '%s'" % [key_name, combo], "use names like Enter, Escape, Tab, Down, A, F5")}
		return {"code": code, "mods": mods}

	func _key_cmd(a: Dictionary) -> Dictionary:
		var p := _parse_combo(str(a.get("combo", "")))
		if p.has("error"):
			return p.error
		await _press(p.code, p.mods)
		await _frames(1)
		var focus := get_tree().root.gui_get_focus_owner()
		return _ok({"pressed": str(a.combo), "focus": _ref_of(focus) if focus else ""})

	func _type(a: Dictionary) -> Dictionary:
		var r := _resolve_control(str(a.get("target", "")))
		if r.has("error"):
			return r.error
		var c: Control = r.node
		if c is SpinBox:
			c = (c as SpinBox).get_line_edit()
		if not (c is LineEdit or c is TextEdit):
			return _err("not_editable", "%s is a %s; type needs a LineEdit, TextEdit or SpinBox" % [c.name, c.get_class()])
		if not c.has_focus():
			var clicked := await _click_control(c)
			if not clicked.ok:
				return clicked
		if not c.has_focus():
			return _err("not_focused", "%s did not take focus after clicking it" % c.name)
		if a.get("clear", false):
			var select_all_mods := {"meta": true} if OS.get_name() == "macOS" else {"ctrl": true}
			await _press(KEY_A, select_all_mods)
			await _press(KEY_BACKSPACE)
		var typed := _ref_of(c)
		var field_name := str(c.name)
		var text := str(a.get("text", ""))
		for i in text.length():
			var u := text.unicode_at(i)
			_key_event(KEY_NONE, u, true)
			_key_event(KEY_NONE, u, false)
		await _frames(2)
		if a.get("submit", false):
			await _press(KEY_ENTER)
			await _frames(2)
		var d := {"typed": typed, "name": field_name, "chars": text.length(), "submitted": a.get("submit", false)}
		if is_instance_valid(c) and c.is_inside_tree():
			d["text"] = _text_of(c)
		else:
			d["removed"] = true
		return _ok(d)

	func _select(a: Dictionary) -> Dictionary:
		var r := _resolve_control(str(a.get("target", "")))
		if r.has("error"):
			return r.error
		var c: Control = r.node
		var item := str(a.get("item", ""))
		if c is OptionButton:
			return await _select_option(c as OptionButton, item)
		if c is TabContainer:
			c = (c as TabContainer).get_tab_bar()
		if c is TabBar:
			var tb := c as TabBar
			var idx := _match_index(item, tb.tab_count, func(i): return tb.get_tab_title(i))
			if idx < 0:
				return _err("no_such_item", "no tab '%s' in %s" % [item, tb.name])
			var rect := tb.get_tab_rect(idx)
			var pos := tb.get_viewport().get_screen_transform() * (tb.get_global_transform_with_canvas() * rect.get_center())
			var clicked := await _click_control(tb, pos)
			if not clicked.ok:
				return clicked
			return _ok({"selected": idx, "text": tb.get_tab_title(idx), "current": tb.current_tab})
		if c is ItemList:
			var il := c as ItemList
			var idx := _match_index(item, il.item_count, func(i): return il.get_item_text(i))
			if idx < 0:
				return _err("no_such_item", "no item '%s' in %s" % [item, il.name])
			il.ensure_current_is_visible()
			var rect := il.get_item_rect(idx)
			var pos := il.get_viewport().get_screen_transform() * (il.get_global_transform_with_canvas() * rect.get_center())
			var clicked := await _click_control(il, pos)
			if not clicked.ok:
				return clicked
			return _ok({"selected": idx, "text": il.get_item_text(idx), "is_selected": il.is_selected(idx)})
		return _err("not_selectable", "%s is a %s; select supports OptionButton, TabBar, TabContainer, ItemList" % [c.name, c.get_class()])

	func _match_index(item: String, count: int, text_at: Callable) -> int:
		for i in count:
			if str(text_at.call(i)) == item:
				return i
		if item.is_valid_int() and int(item) >= 0 and int(item) < count:
			return int(item)
		return -1

	func _select_option(ob: OptionButton, item: String) -> Dictionary:
		var idx := _match_index(item, ob.item_count, func(i): return ob.get_item_text(i))
		if idx < 0:
			var names := range(ob.item_count).map(func(i): return ob.get_item_text(i))
			return _err("no_such_item", "no item '%s' in %s; items: %s" % [item, ob.name, ", ".join(names)])
		if ob.is_item_disabled(idx):
			return _err("item_disabled", "item '%s' in %s is disabled" % [ob.get_item_text(idx), ob.name])
		var before := ob.selected
		var popup := ob.get_popup()
		if not popup.visible:
			var clicked := await _click_control(ob)
			if not clicked.ok:
				return clicked
			await _frames(2)
		if not popup.visible:
			return _err("popup_not_open", "%s popup did not open after clicking it" % ob.name)
		var guard := ob.item_count * 2 + 2
		while popup.get_focused_item() != idx and guard > 0:
			await _press(KEY_DOWN if popup.get_focused_item() < idx else KEY_UP)
			guard -= 1
		if popup.get_focused_item() != idx:
			return _err("cannot_focus_item", "could not move popup focus to item %d (stuck at %d)" % [idx, popup.get_focused_item()])
		await _press(KEY_ENTER)
		await _frames(2)
		if ob.selected != idx:
			return _err("select_failed", "%s selected=%d after accepting item %d" % [ob.name, ob.selected, idx])
		return _ok({"selected": idx, "text": ob.get_item_text(idx), "before": before, "popup_closed": not popup.visible})

	func _wait(a: Dictionary) -> Dictionary:
		var timeout: float = float(a.get("timeout", 10.0))
		var mode := str(a.get("mode", ""))
		var target := str(a.get("target", ""))
		var expected := str(a.get("text", ""))
		var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
		var last := ""
		while true:
			var r := _resolve(target)
			var n: Node = r.get("node")
			match mode:
				"visible":
					if n and _visible(n):
						return _ok({"waited": mode, "target": _ref_of(n), "name": str(n.name)})
					last = "not found" if n == null else "hidden"
				"hidden":
					if n == null or not _visible(n):
						return _ok({"waited": mode, "target": target})
					last = "visible"
				"text":
					if n:
						last = _text_of(n)
						if expected in last:
							return _ok({"waited": mode, "target": _ref_of(n), "text": last})
					else:
						last = "not found"
				_:
					return _err("bad_wait", "unknown wait mode '%s'" % mode)
			if Time.get_ticks_msec() > deadline:
				return _err("timeout", "waited %.1fs for %s %s; last seen: %s" % [timeout, target, mode, last.left(120)], "snapshot to see the current UI")
			await _frames(1)
		return _err("unreachable", "")

	func _screenshot(a: Dictionary) -> Dictionary:
		var path := str(a.get("path", ""))
		if DisplayServer.get_name() == "headless":
			return _err("no_renderer", "headless instance cannot take screenshots")
		await RenderingServer.frame_post_draw
		var img := get_tree().root.get_texture().get_image()
		if img == null or img.is_empty():
			return _err("no_image", "viewport texture was empty")
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var e := img.save_png(path)
		if e != OK:
			return _err("save_failed", "could not save %s: %s" % [path, error_string(e)])
		return _ok({"path": path, "size": "%dx%d" % [img.get_width(), img.get_height()]})

	func _quit_via_close_request() -> void:
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		await _frames(2)
		if get_tree().auto_accept_quit:
			get_tree().quit()

	#endregion

	#region Util

	func _frames(n: int) -> void:
		for i in n:
			await get_tree().process_frame

	func _ok(data: Dictionary) -> Dictionary:
		return {"ok": true, "data": data}

	func _err(code: String, message: String, fix := "") -> Dictionary:
		return {"ok": false, "error": {"code": code, "message": message, "fix": fix}}

	func _write_json(path: String, data: Dictionary) -> void:
		var tmp := path + ".tmp"
		var f := FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			printerr("[eosg-verify] cannot write ", tmp)
			return
		f.store_string(JSON.stringify(data, "", false))
		f.close()
		DirAccess.rename_absolute(tmp, path)

	#endregion
