extends SceneTree

class Options extends RefCounted:
	var values: Dictionary
	func _init(data: Dictionary = {}):
		values = data
	func _get(key: StringName):
		return values.get(key)

var eos = Engine.get_singleton("IEOS")
var options_ref: WeakRef
var update_ref: WeakRef
var ranks_request_ref: WeakRef
var received: Array = []
var ranks_ref: WeakRef
var ranks_received: Array = []
var pending_received: Array = []
var output: Array[String] = []
var failed = false

func report(message: String):
	output.append(message)
	print(message)

func finish(code: int):
	if not OS.get_environment("EOSG_TEST_SHOW") == "1":
		quit(code)
		return
	root.title = "EOSG issue 31 — actual regression test"
	root.size = Vector2i(1100, 680)
	var background = ColorRect.new()
	background.color = Color("17202e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	var label = Label.new()
	label.position = Vector2(32, 32)
	label.add_theme_font_size_override("font_size", 22)
	label.text = "REAL GODOT / COMPILED EOSG — SDK CALLBACK TEST DOUBLE\n\n" + "\n".join(output)
	root.add_child(label)

func check(condition: bool, message: String) -> bool:
	if not condition:
		failed = true
		report("FAIL: " + message)
		finish(1)
	return condition

func is_alive(ref: WeakRef) -> bool:
	return ref.get_ref() != null

func _initialize():
	call_deferred("run")

func run():
	report("ISSUE 31 | Godot " + Engine.get_version_info().string)
	var platform = Options.new({
		"product_id": "", "sandbox_id": "", "deployment_id": "",
		"encryption_key": "", "flags": 0, "tick_budget_in_milliseconds": 0,
		"client_id": "", "client_secret": "", "override_country_code": "",
		"override_locale_code": "", "cache_directory": "", "is_server": true,
		"rtc_options": Options.new(),
	})
	if not check(eos.platform_interface_create(platform), "platform setup"): return
	var modification = eos.sessions_interface_create_session_modification(Options.new({
		"session_name": "Issue31", "bucket_id": "test", "max_players": 2,
		"local_user_id": "", "presence_enabled": false, "session_id": "",
		"sanctions_enabled": false, "allowed_platform_ids": [],
	}))
	if not check(modification.result_code == 0, "session setup"): return
	var options = Options.new({"session_modification": modification.session_modification})
	options_ref = weakref(options)
	var update = eos.sessions_interface_update_session(options)
	update.progressed.connect(on_result)
	update.completed.connect(on_result)
	update_ref = weakref(update)
	options = null
	update = null
	var ranks = Options.new({"leaderboard_id": "Board", "local_user_id": ""})
	ranks_ref = weakref(ranks)
	var ranks_request = eos.leaderboards_interface_query_leaderboard_ranks(ranks)
	ranks_request.progressed.connect(on_ranks)
	ranks_request.completed.connect(on_ranks)
	ranks_request_ref = weakref(ranks_request)
	ranks = null
	ranks_request = null
	var retries = int(OS.get_environment("EOSG_TEST_RETRIES"))
	var result = int(OS.get_environment("EOSG_TEST_RESULT"))
	var unsafe_replay = OS.get_environment("EOSG_TEST_UNSAFE_REPLAY") == "1"
	for index in range(retries):
		eos.tick()
		await process_frame
		report("After retry %d: options alive=%s request alive=%s" % [index + 1, is_alive(options_ref), is_alive(update_ref)])
		if not unsafe_replay:
			if not check(is_alive(options_ref) and is_alive(update_ref), "options or request freed while SDK will retry"): return
			if not check(received.size() == index + 1 and received[-1] == 19, "retry signal delivery"): return
			if not check(is_alive(ranks_ref) and is_alive(ranks_request_ref), "ranks options or request freed while SDK will retry"): return
			if not check(ranks_received.size() == index + 1 and ranks_received[-1] == 19, "ranks retry signal delivery"): return
	eos.tick()
	await process_frame
	if not check(received.size() == retries + 1 and received[-1] == result, "terminal signal delivery"): return
	if not check(not is_alive(options_ref) and not is_alive(update_ref), "options or request leaked after completion"): return
	if not check(ranks_received.size() == retries + 1 and ranks_received[-1] == result, "ranks terminal signal delivery"): return
	if not check(not is_alive(ranks_ref) and not is_alive(ranks_request_ref), "ranks options or request leaked after completion"): return
	eos.tick()
	await process_frame
	if not check(received.size() == retries + 1, "extra completion"): return
	if not check(ranks_received.size() == retries + 1, "extra ranks completion"): return
	if failed: return
	var pending = Options.new({"leaderboard_id": "Board", "local_user_id": ""})
	var pending_ref = weakref(pending)
	var pending_request = eos.leaderboards_interface_query_leaderboard_ranks(pending)
	pending_request.completed.connect(func(data): on_pending(data))
	var pending_request_ref = weakref(pending_request)
	pending = null
	pending_request = null
	if not check(is_alive(pending_ref) and is_alive(pending_request_ref), "pending options or request freed before completion"): return
	if OS.get_environment("EOSG_TEST_PENDING") == "release":
		eos.platform_interface_release()
		if not check(not is_alive(pending_ref), "pending options leaked after platform release"): return
		eos.tick()
		await process_frame
		if not check(pending_received.size() == 1, "pending completion delivered by platform release"): return
		if not check(not is_alive(pending_request_ref), "pending request leaked after platform release"): return
		if not check(ranks_received.size() == retries + 1, "ranks completion after platform release"): return
	report("PASS: %d retries -> %d; payload preserved" % [retries, result])
	report("Options and requests released on completion; no extra callback")
	report("Pending request at %s: options released" % OS.get_environment("EOSG_TEST_PENDING"))
	if OS.get_environment("EOSG_TEST_PENDING") == "release":
		eos.platform_interface_release()
	finish(0)

func on_result(data: Dictionary):
	received.append(data.result_code)
	check(data.session_name == "Issue31", "session name preserved")
	check(data.session_id == ("test-session-id" if data.result_code == 0 else ""), "session id preserved")
	report("Godot signal: result=%d" % data.result_code)

func on_ranks(data: Dictionary):
	ranks_received.append(data.result_code)
	check(data.leaderboard_id == "Board", "leaderboard id preserved")
	report("Godot ranks signal: result=%d" % data.result_code)

func on_pending(data: Dictionary):
	pending_received.append(data.result_code)
	report("Godot pending signal: result=%d" % data.result_code)
