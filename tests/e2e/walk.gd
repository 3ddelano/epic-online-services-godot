extends "scenario.gd"

const STEP_TODO: int = 0
const STEP_ACTIVE: int = 1
const STEP_WAITING: int = 2
const STEP_DONE: int = 3
const STEP_FAILED: int = 4
const STEP_SKIPPED: int = 5
const STEP_STATES: Array[String] = ["to do", "active", "waiting", "done", "failed", "skipped"]
const BUSY_TEXTS: Array[String] = ["TooManyRequests", "TimedOut", "UnrecognizedResponse", "ServiceFailure", "NoConnection"]
const SAMPLE_STATE: Array[String] = ["user://playground/progress.cfg", "user://playground/settings.cfg"]
const START_LIMIT_S: float = 60.0
const SIGN_IN_LIMIT_S: float = 180.0
const PARTNER_LIMIT_S: float = 120.0
const CONTROL_LIMIT_S: float = 10.0
const SETTLE_LIMIT_S: float = 8.0
const ANSWER_GRACE_MS: int = 500
const FRAMES_PER_SECOND: int = 60
const POPUP_ROOM: float = 260.0
const ATTEMPTS: int = 3
const MISSED_INPUT: Array[String] = ["not_focused", "popup_not_open", "occluded"]

var slot: int = 1

var _ui: Node
var _driver_path: String = ""
var _shot_path: String = ""
var _shot: String = ""
var _shot_withheld: String = ""
var _leaving_registered: bool = false
var _pressed: Dictionary = {}
var _id_text: RegEx = RegEx.create_from_string("[0-9a-fA-F]{8,}")
var _long_id_text: RegEx = RegEx.create_from_string("[0-9a-fA-F]{16,}")


#region Setup

func configure(spec: Dictionary) -> void:
	super(spec)
	_driver_path = spec.get("ui_driver", "")
	_shot_path = spec.get("screenshot", "")
	slot = int(spec.get("slot", 1))


func _run() -> void:
	for path: String in SAMPLE_STATE:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Engine.max_fps = FRAMES_PER_SECOND
	var driver: GDScript = load(_driver_path)
	_ui = driver.new()
	_ui.name = "E2EUiDriver"
	get_tree().root.add_child(_ui)
	given("Player %d has the sample open, with the platform created" % slot)
	if DisplayServer.get_name() == "headless":
		get_tree().root.size = Vector2i(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	get_tree().change_scene_to_file(main_scene)
	var opened: bool = await wait_until(func() -> bool: return page() != null, START_LIMIT_S)
	if not check(opened, "the sample did not show a mission page within %d s" % int(START_LIMIT_S)):
		return
	if not check(Playground.platform_ready, "the sample did not create the platform: %s" % result_of(HPlatform)):
		return
	await super()


func sign_in() -> bool:
	if not await open_mission("sign_in"):
		return false
	var filled: bool = false
	if kind == EPIC:
		filled = await choose("sign_in", "Method", "Dev Auth Tool") and await fill("sign_in", "Credential name", credential)
	else:
		filled = await choose("sign_in", "Method", "Device ID") and await fill("sign_in", "Display name", player_name())
	if not filled or not await press("sign_in", "Sign in"):
		return false
	var answered: bool = await wait_until(func() -> bool: return HAuth.is_logged_in() or step_state("sign_in") == STEP_FAILED, SIGN_IN_LIMIT_S)
	if not HAuth.is_logged_in():
		var shown: String = step_detail("sign_in")
		if not answered or _is_busy(shown) or HAuth.last_result in BUSY_RESULTS:
			_mark_open(TIMED_OUT, "the sign-in did not finish: %s" % shown)
		else:
			_mark_open(FAILED, shown)
		return false
	if kind == FRESH:
		cleanup("%s deletes its device id" % role, HAuth.delete_device_id_async)
	signed_in_through_the_page()
	return true

#endregion


#region The page

func page() -> MissionPage:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	var found: Node = scene.get_node_or_null(^"Shell/Content/Body/PageHost/MissionPage")
	return found as MissionPage


func step_row(step_id: String) -> StepRow:
	var current: MissionPage = page()
	if current == null or current.mission == null:
		return null
	for row: StepRow in current.mission.steps:
		if row.id == step_id:
			return row
	return null


func step_state(step_id: String) -> int:
	var row: StepRow = step_row(step_id)
	return -1 if row == null else int(row.state)


func step_detail(step_id: String) -> String:
	var row: StepRow = step_row(step_id)
	if row == null:
		return "the page has no step %s" % step_id
	var label: Label = row.get_node(^"%WaitLabel" if row.state == StepRow.State.WAITING else ^"%Detail")
	return public_text(label.text)


func step_summary(step_id: String) -> String:
	var state: int = step_state(step_id)
	if state < 0:
		return "the page has no step %s" % step_id
	var detail: String = step_detail(step_id)
	return STEP_STATES[state] + ("" if detail == "" else ": " + detail)


func table_rows(step_id: String) -> int:
	var holder: Node = step_row(step_id) if step_id != "" else page()
	if holder == null:
		return -1
	var tables: Array[Node] = holder.find_children("*", "DataTable", true, false)
	if tables.is_empty():
		return -1
	var table: DataTable = tables[0]
	return table.row_count()


func table_text(step_id: String) -> String:
	var holder: Node = step_row(step_id) if step_id != "" else page()
	if holder == null:
		return ""
	var cells: PackedStringArray = []
	for table: Node in holder.find_children("*", "DataTable", true, false):
		for cell: Node in table.find_children("*", "Label", true, false):
			var label: Label = cell
			if label.is_visible_in_tree():
				cells.append(label.text)
	return public_text(" | ".join(cells))


func extra_text() -> String:
	var current: MissionPage = page()
	if current == null:
		return ""
	var texts: PackedStringArray = []
	for found: Node in current.get_node(^"%Extra").find_children("*", "Label", true, false):
		var label: Label = found
		if label.is_visible_in_tree():
			texts.append(label.text)
	return public_text(" | ".join(texts))


func row_button(step_id: String, row_text: String, button: String) -> Control:
	var holder: Node = step_row(step_id)
	if holder == null:
		return null
	for table: Node in holder.find_children("*", "DataTable", true, false):
		var grid: GridContainer = table.get_node(^"VB/Grid")
		var cells: Array[Node] = grid.get_children()
		for start: int in range(grid.columns, cells.size(), grid.columns):
			var row: Array[Node] = cells.slice(start, start + grid.columns)
			var matches: bool = row.any(func(cell: Node) -> bool: return cell is Label and row_text in (cell as Label).text)
			for cell: Node in row:
				if matches and cell is BaseButton and cell.name == button.validate_node_name():
					return cell
	return null


func banner_text() -> String:
	var current: MissionPage = page()
	if current == null:
		return ""
	var texts: PackedStringArray = []
	for label: Node in current.get_node(^"%Banners").find_children("*", "Label", true, false):
		if not label.is_queued_for_deletion():
			texts.append((label as Label).text)
	return public_text(" ".join(texts))


func complete_title() -> String:
	var current: MissionPage = page()
	if current == null:
		return ""
	var banner: Control = current.get_node(^"%Complete")
	if not banner.is_visible_in_tree():
		return ""
	var title: Label = current.get_node(^"%CompleteTitle")
	return title.text


func public_text(text: String) -> String:
	return _id_text.sub(text, "<id>", true)


func control(step_id: String, control_name: String) -> Control:
	var holder: Node = step_row(step_id) if step_id != "" else page()
	if holder == null:
		return null
	var found: Node = holder.find_child(control_name.validate_node_name(), true, false)
	if found != null and found.get_class() == "VBoxContainer" and found.has_node(^"Input"):
		found = found.get_node(^"Input")
	return found as Control

#endregion


#region What the player does

func open_mission(mission_id: String) -> bool:
	var mission: Dictionary = MissionCatalog.mission(mission_id)
	if not check(not mission.is_empty(), "the catalog has no mission %s" % mission_id):
		return false
	var chapter: String = MissionCatalog.chapter_of(mission_id).id
	var sidebar: Node = get_tree().current_scene.find_child("Sidebar", true, false)
	var line: Node = sidebar.find_child(chapter, true, false) if sidebar != null else null
	if not check(line != null, "the sidebar has no chapter %s" % chapter):
		return false
	var stop: Control = line.get_node(^"%Stops").get_node(NodePath(mission_id))
	if not stop.is_visible_in_tree() and not await _click(line.get_node(^"%Header"), "the chapter %s" % chapter):
		return false
	if not await _click(stop, "the mission %s in the sidebar" % mission_id):
		return false
	var shown: bool = await wait_until(func() -> bool: return Playground.current_mission == mission_id and page() != null and page().info.get("id", "") == mission_id, CONTROL_LIMIT_S)
	if not check(shown, "the page did not change to %s" % mission_id):
		return false
	if not _leaving_registered:
		_leaving_registered = true
		cleanup("%s leaves the mission, which runs its cleanup" % role, _leave_mission)
	return true


func press(step_id: String, button: String) -> bool:
	var target: Control = await _wait_for_control(step_id, button)
	if target == null:
		return false
	var enabled: bool = await wait_until(func() -> bool: return is_instance_valid(target) and not (target as BaseButton).disabled, CONTROL_LIMIT_S)
	if not check(enabled, "the button %s stayed disabled (%s)" % [button, target.tooltip_text if is_instance_valid(target) else "it is gone"]):
		return false
	_pressed = {"step": step_id, "shown": step_summary(step_id), "ticks": Time.get_ticks_msec()}
	return await _click(target, "the button %s" % button)


func press_in_row(step_id: String, row_text: String, button: String) -> bool:
	var there: bool = await wait_until(func() -> bool: return row_button(step_id, row_text, button) != null, CONTROL_LIMIT_S)
	if not check(there, "the table of the step %s has no row with %s and a button %s: %s" % [step_id, row_text, button, table_text(step_id)]):
		return false
	_pressed = {"step": step_id, "shown": step_summary(step_id), "ticks": Time.get_ticks_msec()}
	return await _click(row_button(step_id, row_text, button), "the button %s in the row of %s" % [button, row_text])


func press_over_the_match(button: String) -> bool:
	var current: MissionPage = page()
	var target: Control = current.mission.find_child(button, true, false) if current != null and current.mission != null else null
	var shown: bool = await wait_until(func() -> bool: return target != null and target.is_visible_in_tree(), CONTROL_LIMIT_S)
	if not check(shown, "the match shows no button %s" % button):
		return false
	return await _click(target, "the button %s over the match" % button)


func fill(step_id: String, field: String, text: String) -> bool:
	var target: Control = await _wait_for_control(step_id, field)
	if target == null or not await _reach(target, field):
		return false
	var reply: Dictionary = await _ask("type", {"target": target, "text": text, "clear": true})
	return _accepted(reply, "typing into %s" % field)


func enter(step_id: String, field: String, text: String) -> bool:
	var target: Control = await _wait_for_control(step_id, field)
	if target == null or not await _reach(target, field):
		return false
	var reply: Dictionary = await _ask("type", {"target": target, "text": text, "clear": true, "submit": true})
	return _accepted(reply, "typing into %s" % field)


func choose(step_id: String, field: String, item: String) -> bool:
	var target: Control = await _wait_for_control(step_id, field)
	if target == null or not await _reach(target, field) or not await _make_room_below(target):
		return false
	var reply: Dictionary = await _ask("select", {"target": target, "item": item})
	return _accepted(reply, "choosing %s in %s" % [item, field])


func tick(step_id: String, box: String, on: bool) -> bool:
	var target: Control = await _wait_for_control(step_id, box)
	if target == null:
		return false
	if (target as BaseButton).button_pressed == on:
		return true
	return await _click(target, "the box %s" % box)


func start_over() -> bool:
	var before: int = page().get_instance_id()
	var button: Control = page().get_node(^"%Restart")
	if not await _click(button, "Start over"):
		return false
	var rebuilt: bool = await wait_until(func() -> bool: return page() != null and page().get_instance_id() != before, CONTROL_LIMIT_S)
	return check(rebuilt, "Start over did not rebuild the page")


func settled(step_id: String, timeout_s: float = 30.0) -> int:
	await _answered(step_id, timeout_s)
	var reached: bool = await wait_until(func() -> bool: return step_state(step_id) in [STEP_DONE, STEP_FAILED, STEP_SKIPPED], timeout_s)
	if not arrived(reached, "the step %s did not settle within %d s: %s" % [step_id, int(timeout_s), step_summary(step_id)]):
		return -1
	if step_state(step_id) == STEP_FAILED and _is_busy(step_detail(step_id)):
		arrived(false, "the backend did not answer in time or throttled the call: %s" % step_detail(step_id))
		return -1
	return step_state(step_id)


func signed_in_through_the_page() -> void:
	_signed_in = true
	leaves_private(HAuth.display_name)
	cleanup("%s signs out" % role, sign_out)


func given_partner_signed_in() -> bool:
	given("Player %d sees that the other player is signed in" % slot)
	var there: bool = await wait_until(func() -> bool: return PlayerLink.is_partner_signed_in(), PARTNER_LIMIT_S)
	return arrived(there, "the other window did not show as signed in within %d s" % int(PARTNER_LIMIT_S))


func then_follows(mission_id: String) -> bool:
	return await then_eventually("Player %d's window follows Player 1 into the mission" % slot, func() -> bool: return page() != null and page().info.get("id", "") == mission_id, PARTNER_LIMIT_S)

#endregion


#region What the page shows

func then_step_done(text: String, step_id: String, timeout_s: float = 30.0) -> bool:
	return await _then_step(text, step_id, STEP_DONE, timeout_s)


func then_step_failed(text: String, step_id: String, containing: String = "", timeout_s: float = 30.0) -> bool:
	_begin("then", text)
	await _answered(step_id, timeout_s)
	await wait_until(func() -> bool: return step_state(step_id) == STEP_FAILED, timeout_s)
	var last: Dictionary = _steps.back()
	last.expected = "failed" + ("" if containing == "" else ", saying \"%s\"" % containing)
	last.actual = step_summary(step_id)
	if stopped:
		return false
	if step_state(step_id) != STEP_FAILED and not step_state(step_id) in [STEP_DONE, STEP_SKIPPED]:
		_mark_open(TIMED_OUT, "the step did not settle within %d s" % int(timeout_s))
		return false
	var as_expected: bool = step_state(step_id) == STEP_FAILED and (containing == "" or containing in step_detail(step_id))
	if not as_expected:
		_mark_open(FAILED, "")
	return as_expected


func then_step_skipped(text: String, step_id: String, timeout_s: float = 30.0) -> bool:
	return await _then_step(text, step_id, STEP_SKIPPED, timeout_s)


func then_step_waiting(text: String, step_id: String, timeout_s: float = 30.0) -> bool:
	return await _then_step(text, step_id, STEP_WAITING, timeout_s)


func then_step_says(text: String, step_id: String, containing: String) -> bool:
	_begin("then", text)
	var last: Dictionary = _steps.back()
	last.expected = "\"%s\"" % containing
	last.actual = step_summary(step_id)
	var said: bool = containing in step_detail(step_id)
	if not said:
		_mark_open(FAILED, "")
	return said


func then_complete(text: String = "the page says Mission complete") -> bool:
	_begin("then", text)
	var shown: bool = await wait_until(func() -> bool: return complete_title() != "", CONTROL_LIMIT_S)
	var last: Dictionary = _steps.back()
	last.expected = "Mission complete"
	last.actual = complete_title() if shown else "no banner; steps: %s" % _all_steps()
	var complete: bool = complete_title() == "Mission complete"
	if not complete:
		_mark_open(FAILED, "")
	return complete


func _then_step(text: String, step_id: String, wanted: int, timeout_s: float) -> bool:
	_begin("then", text)
	var settled: Array[int] = [wanted, STEP_FAILED]
	if wanted == STEP_WAITING:
		settled.append_array([STEP_DONE, STEP_SKIPPED])
	await _answered(step_id, timeout_s)
	var reached: bool = await wait_until(func() -> bool: return step_state(step_id) in settled, timeout_s)
	var last: Dictionary = _steps.back()
	last.expected = STEP_STATES[wanted]
	last.actual = step_summary(step_id)
	if step_state(step_id) == wanted:
		return true
	if stopped:
		return false
	if not reached:
		_mark_open(TIMED_OUT, "not %s after %d s" % [STEP_STATES[wanted], int(timeout_s)])
	elif _is_busy(step_detail(step_id)):
		_mark_open(TIMED_OUT, "the backend did not answer in time or throttled the call")
	else:
		_mark_open(FAILED, "")
	return false


func _answered(step_id: String, timeout_s: float) -> void:
	if _pressed.get("step", "") != step_id:
		return
	var shown: String = _pressed.shown
	var since: int = _pressed.ticks
	_pressed = {}
	await wait_until(func() -> bool:
		if step_summary(step_id) != shown:
			return true
		return Time.get_ticks_msec() - since > ANSWER_GRACE_MS and not _calls_pending(), timeout_s, 0.05)


func _calls_pending() -> bool:
	for entry: Dictionary in Activity.entries:
		if entry.get("status", "") == "pending":
			return true
	return false


func _all_steps() -> String:
	var current: MissionPage = page()
	if current == null or current.mission == null:
		return "no page"
	var texts: PackedStringArray = []
	for row: StepRow in current.mission.steps:
		texts.append("%s %s" % [row.id, STEP_STATES[int(row.state)]])
	return ", ".join(texts)


func _is_busy(text: String) -> bool:
	for busy: String in BUSY_TEXTS:
		if busy in text:
			return true
	return false

#endregion


#region Controls

func _wait_for_control(step_id: String, control_name: String) -> Control:
	var found: bool = await wait_until(func() -> bool:
		var target: Control = control(step_id, control_name)
		return target != null and target.is_visible_in_tree(), CONTROL_LIMIT_S)
	if not check(found, "the step %s shows no control named %s" % [step_id if step_id != "" else "page", control_name]):
		return null
	return control(step_id, control_name)


func _reach(target: Control, what: String) -> bool:
	await get_tree().process_frame
	var scroll: ScrollContainer = _scroll_of(target)
	if scroll == null or scroll.get_global_rect().encloses(target.get_global_rect()):
		return true
	var reply: Dictionary = await _ui.call(&"run", "scroll", {"target": scroll, "to": target})
	return _accepted(reply, "scrolling to %s" % what)


func _make_room_below(target: Control) -> bool:
	var scroll: ScrollContainer = _scroll_of(target)
	if scroll == null:
		return true
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	for notch: int in 8:
		var room: float = scroll.get_global_rect().end.y - target.get_global_rect().end.y
		var above: float = target.get_global_rect().position.y - scroll.get_global_rect().position.y
		if room >= POPUP_ROOM or above < POPUP_ROOM * 0.5 or scroll.scroll_vertical >= int(bar.max_value - bar.page):
			break
		var reply: Dictionary = await _ui.call(&"run", "scroll", {"target": scroll, "amount": 1})
		if not _accepted(reply, "scrolling to make room for the list"):
			return false
	return true


func _scroll_of(target: Control) -> ScrollContainer:
	var parent: Node = target.get_parent()
	while parent != null and not parent is Window:
		if parent is ScrollContainer:
			return parent
		parent = parent.get_parent()
	return null


func _click(target: Control, what: String) -> bool:
	if not await _reach(target, what):
		return false
	var reply: Dictionary = await _ask("click", {"target": target})
	if not _accepted(reply, "clicking %s" % what):
		return false
	var data: Dictionary = reply.data
	return check(not data.has("warning"), "%s: %s" % [what, data.get("warning", "")])


func _ask(command: String, arguments: Dictionary) -> Dictionary:
	var reply: Dictionary = {}
	for attempt: int in ATTEMPTS:
		reply = await _ui.call(&"run", command, arguments)
		var error: Dictionary = reply.get("error", {})
		var missed: bool = error.get("code", "") in MISSED_INPUT and (error.get("code", "") != "occluded" or "hits nothing" in str(error.get("message", "")))
		if reply.get("ok", false) or not missed or not is_instance_valid(arguments.target):
			break
		await sleep(0.4)
	return reply


func _accepted(reply: Dictionary, what: String) -> bool:
	if reply.get("ok", false):
		return true
	var error: Dictionary = reply.get("error", {})
	return check(false, "%s: %s (%s)" % [what, public_text(str(error.get("message", ""))), error.get("code", "")])

#endregion


#region Teardown

func _leave_mission() -> bool:
	if get_tree().current_scene == null or Playground.shutting_down:
		return true
	if Playground.current_mission != "boot":
		Playground.open("boot")
	await sleep(0.3)
	await wait_until(func() -> bool: return not _calls_pending(), SETTLE_LIMIT_S)
	return true


func _before_cleanup() -> void:
	if not _ended_early() or not _skip.is_empty() or _shot_path == "" or _ui == null:
		return
	if DisplayServer.get_name() == "headless":
		_shot_withheld = "the walk ran headless; run with --display for a screenshot"
		return
	_shot_withheld = await _private_on_screen()
	if _shot_withheld != "":
		return
	var reply: Dictionary = await _ui.call(&"run", "screenshot", {"path": _shot_path})
	if reply.get("ok", false):
		_shot = _shot_path.get_file()
	else:
		_shot_withheld = "the screenshot could not be taken"


func _private_on_screen() -> String:
	if not PlayerLink.anonymize:
		return "the sample was not started with --anonymize"
	if Activity.show_sdk_log:
		return "the SDK log is on in the Activity panel"
	var private: Array[String] = [HAuth.product_user_id, HAuth.epic_account_id, HAuth.display_name, PlayerLink.partner_product_user_id(), PlayerLink.partner_epic_account_id()]
	for key: String in ["PRODUCT_ID", "SANDBOX_ID", "DEPLOYMENT_ID", "CLIENT_ID", "CLIENT_SECRET", "ENCRYPTION_KEY"]:
		private.append(_env(key))
	var reply: Dictionary = await _ui.call(&"run", "snapshot", {})
	if not reply.get("ok", false):
		return "the visible text could not be read"
	var data: Dictionary = reply.data
	for row: Dictionary in data.nodes:
		var text: String = row.get("text", "")
		if _long_id_text.search(text) != null:
			return "the page shows an id"
		for value: String in private:
			if value.length() >= 4 and value != player_name() and value in text:
				return "the page shows an id or a name"
	return ""


func _result_extras() -> Dictionary:
	return {"screenshot": _shot, "screenshot_withheld": _shot_withheld}

#endregion
