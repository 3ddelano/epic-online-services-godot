extends Node

const DEVICE: String = "device"
const FRESH: String = "fresh"
const EPIC: String = "epic"
const NEEDS_PORTAL_SETUP: String = "needs_portal_setup"
const NEEDS_FRIENDS: String = "needs_friends"
const PASSED: String = "passed"
const FAILED: String = "failed"
const TIMED_OUT: String = "timeout"
const STOPPED: String = "stopped"
const STOP_KEY: String = "__stop"
const CLEANUP_LIMIT_S: float = 20.0
const DEV_AUTH_URL: String = "localhost:4545"
const BUSY_RESULTS: Array[EOS.Result] = [EOS.Result.TooManyRequests, EOS.Result.TimedOut, EOS.Result.UnrecognizedResponse, EOS.Result.ServiceFailure, EOS.Result.NoConnection]

var role: String = ""
var kind: String = ""
var credential: String = ""
var tag: String = ""
var run_id: String = ""
var settings: Dictionary = {}
var stopped: bool = false

var _shared_dir: String = ""
var _result_path: String = ""
var _abort_path: String = ""
var _deadline_ms: int = 0
var _steps: Array[Dictionary] = []
var _cleanups: Array[Dictionary] = []
var _cleanup_results: Array[Dictionary] = []
var _operation_failures: Array[String] = []
var _private_texts: Array[String] = []
var _skip: Dictionary = {}
var _body_done: bool = false
var _finishing: bool = false
var _note: String = ""
var _signed_in: bool = false
var _failure_mark: int = 0


#region Setup

func configure(spec: Dictionary) -> void:
	role = spec.role
	kind = spec.kind
	credential = spec.get("credential", "")
	tag = spec.tag
	run_id = spec.run_id
	settings = spec.get("settings", {})
	_shared_dir = spec.shared_dir
	_result_path = spec.result
	_abort_path = spec.abort
	_deadline_ms = Time.get_ticks_msec() + int(float(spec.deadline_s) * 1000.0)


func _ready() -> void:
	HPlatform.operation_failed.connect(_on_operation_failed)
	await _run()
	_body_done = true
	_finish()


func _process(_delta: float) -> void:
	if _finishing:
		return
	if FileAccess.file_exists(_abort_path):
		_note = "stopped by the runner: " + FileAccess.get_file_as_string(_abort_path).strip_edges()
		_mark_open(STOPPED, _note)
		_finish()
	elif Time.get_ticks_msec() > _deadline_ms:
		_note = "the scenario did not finish before its time limit"
		_mark_open(TIMED_OUT, _note)
		_finish()


func _run() -> void:
	if not has_method(role):
		_begin("given", "a player with the role %s" % role)
		_mark_open(FAILED, "the scenario has no function named %s" % role)
		return
	if _constant("SIGN_IN", true):
		given("%s is signed in" % _player_text())
		if not await sign_in():
			return
	await call(role)


func _constant(constant_name: String, default: Variant) -> Variant:
	var script: Script = get_script()
	return script.get_script_constant_map().get(constant_name, default)


func _player_text() -> String:
	var texts := {EPIC: "an Epic account", FRESH: "a new Device ID player", DEVICE: "a Device ID player"}
	return "%s, %s" % [role, texts.get(kind, kind)]

#endregion


#region Steps

func given(text: String) -> void:
	_begin("given", text)


func when(text: String) -> void:
	_begin("when", text)


func then(text: String, condition: bool, detail: String = "") -> bool:
	_begin("then", text)
	if not condition:
		_mark_open(FAILED, detail)
	return condition


func then_done(text: String, finished: bool, source: Object) -> bool:
	_begin("then", text)
	if not finished:
		_mark_unfinished(source)
	return finished


func done(finished: bool, source: Object) -> bool:
	if not finished:
		_mark_unfinished(source)
	return finished


func then_equal(text: String, actual: Variant, expected: Variant) -> bool:
	_begin("then", text)
	var step: Dictionary = _steps.back()
	step.expected = str(expected)
	step.actual = str(actual)
	var same: bool = typeof(actual) == typeof(expected) and actual == expected
	if not same:
		_mark_open(FAILED, "")
	return same


func then_eventually(text: String, probe: Callable, timeout_s: float = 30.0, detail: String = "") -> bool:
	_begin("then", text)
	var arrived_in_time: bool = await wait_until(probe, timeout_s)
	if not arrived_in_time and not stopped:
		_mark_open(TIMED_OUT, ("%s; " % detail if detail != "" else "") + "not true after %d s" % int(timeout_s))
	return arrived_in_time


func check(condition: bool, detail: String = "") -> bool:
	if not condition:
		_mark_open(FAILED, detail)
	return condition


func arrived(condition: bool, detail: String = "") -> bool:
	if not condition and not stopped:
		_mark_open(TIMED_OUT, detail)
	return condition


func skip(category: String, reason: String) -> void:
	if _skip.is_empty():
		_skip = {"category": category, "reason": reason}
	print("E2E skip %s: %s" % [category, reason])


func given_friends_with(epic_account_id: String) -> bool:
	for attempt: int in 4:
		if attempt > 0:
			await get_tree().create_timer(3.0).timeout
		var friends: Array[HUserInfo] = await HFriends.get_friends_async()
		for friend: HUserInfo in friends:
			if friend.user_id == epic_account_id:
				return true
	skip(NEEDS_FRIENDS, "the two Epic accounts this scenario got are not friends with each other; pass two that are with --accounts")
	return false

func cleanup(text: String, action: Callable) -> void:
	_cleanups.append({"text": text, "action": action})


func leaves_private(text: String) -> void:
	if text != "" and not text in _private_texts:
		_private_texts.append(text)


func result_of(source: Object) -> String:
	return EOS.result_str(source.get(&"last_result"))


func setting(key: String, default: String) -> String:
	return str(settings.get(key, default))


func _begin(keyword: String, text: String) -> void:
	_close_open()
	_steps.append({
		"keyword": keyword,
		"text": text,
		"player": role,
		"status": PASSED,
		"detail": "",
		"expected": "",
		"actual": "",
		"started_ms": int(Time.get_unix_time_from_system() * 1000.0),
		"duration_ms": -1,
		"ticks": Time.get_ticks_msec(),
	})
	print("E2E %s %s" % [keyword, text])


func _mark_unfinished(source: Object) -> void:
	var code: EOS.Result = source.get(&"last_result")
	if code in BUSY_RESULTS:
		_mark_open(TIMED_OUT, "the backend did not answer in time or throttled the call: %s" % EOS.result_str(code))
	else:
		_mark_open(FAILED, EOS.result_str(code))


func _close_open() -> void:
	if _steps.is_empty():
		return
	var step: Dictionary = _steps.back()
	if step.duration_ms < 0:
		step.duration_ms = Time.get_ticks_msec() - int(step.ticks)


func _mark_open(status: String, detail: String) -> void:
	if _steps.is_empty():
		_begin("given", "the scenario starts")
	var step: Dictionary = _steps.back()
	if step.status != PASSED:
		return
	step.status = status
	step.detail = detail
	print("E2E %s: %s" % [status, detail])

#endregion


#region Failure convention

func forget_failures() -> void:
	_failure_mark = _operation_failures.size()


func then_failed(text: String, returned_failure: bool, source: Object, operation: String, expected: EOS.Result) -> bool:
	_begin("then", text)
	var step: Dictionary = _steps.back()
	var reports: Array = _operation_failures.slice(_failure_mark)
	_failure_mark = _operation_failures.size()
	var report := "%s: %s" % [operation, EOS.result_str(expected)]
	step.expected = "a failure value, last_result %s, operation_failed once as %s" % [EOS.result_str(expected), report]
	step.actual = "%s, last_result %s, operation_failed %s" % ["a failure value" if returned_failure else "a success value", result_of(source), str(reports)]
	var same: bool = returned_failure and source.get(&"last_result") == expected and reports == [report]
	if not same:
		_mark_open(FAILED, "")
	return same


func then_quiet(text: String, condition: bool, source: Object, expected: EOS.Result) -> bool:
	_begin("then", text)
	var step: Dictionary = _steps.back()
	var reports: Array = _operation_failures.slice(_failure_mark)
	_failure_mark = _operation_failures.size()
	step.expected = "the documented value, last_result %s, no operation_failed" % EOS.result_str(expected)
	step.actual = "%s, last_result %s, operation_failed %s" % ["the documented value" if condition else "another value", result_of(source), str(reports)]
	var same: bool = condition and source.get(&"last_result") == expected and reports.is_empty()
	if not same:
		_mark_open(FAILED, "")
	return same


func then_no_failures(text: String) -> bool:
	_begin("then", text)
	var step: Dictionary = _steps.back()
	var reports: Array = _operation_failures.slice(_failure_mark)
	_failure_mark = _operation_failures.size()
	step.expected = "no operation_failed"
	step.actual = "operation_failed %s" % str(reports)
	if not reports.is_empty():
		_mark_open(FAILED, "")
	return reports.is_empty()


func known_issue(issue: int, text: String, works: bool, detail: String = "") -> bool:
	_begin("then", "%s (known issue #%d: this is what should happen, and does not yet)" % [text, issue])
	var step: Dictionary = _steps.back()
	step.issue = issue
	step.detail = detail
	step.expected = "still wrong, as issue #%d says" % issue
	step.actual = "works" if works else "still wrong"
	if works:
		_mark_open(FAILED, "issue #%d no longer shows: replace this known_issue with a normal check" % issue)
	return works


func own_log() -> String:
	return FileAccess.get_file_as_string(_result_path.get_base_dir().path_join("godot.log"))

#endregion


#region Waiting and coordination

func sleep(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func wait_until(probe: Callable, timeout_s: float = 30.0, interval_s: float = 0.2) -> bool:
	var start := Time.get_ticks_msec()
	while true:
		if stopped:
			return false
		var value: Variant = await probe.call()
		if value is bool and value:
			return true
		if Time.get_ticks_msec() - start > int(timeout_s * 1000.0):
			return false
		await sleep(interval_s)
	return false


func publish(key: String, value: Variant = true) -> void:
	var path := _shared_dir.path_join(key + ".json")
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	file.store_string(JSON.stringify({"value": value}))
	file.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func published(key: String) -> bool:
	return FileAccess.file_exists(_shared_dir.path_join(key + ".json"))


func receive(key: String, timeout_s: float = 60.0) -> Variant:
	var path := _shared_dir.path_join(key + ".json")
	var stop_path := _shared_dir.path_join(STOP_KEY + ".json")
	var start := Time.get_ticks_msec()
	while not FileAccess.file_exists(path):
		if stopped:
			return null
		if FileAccess.file_exists(stop_path):
			stopped = true
			_mark_open(STOPPED, "stopped while waiting for \"%s\": another player ended early" % key)
			return null
		if Time.get_ticks_msec() - start > int(timeout_s * 1000.0):
			stopped = true
			_mark_open(FAILED, "no player published \"%s\" within %d s" % [key, int(timeout_s)])
			return null
		await sleep(0.1)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		var holder: Dictionary = parsed
		return holder.get("value")
	return null


func receive_text(key: String, timeout_s: float = 60.0) -> String:
	var value: Variant = await receive(key, timeout_s)
	return "" if value == null else str(value)

#endregion


#region Players

func credentials() -> HCredentials:
	var creds := HCredentials.new()
	creds.product_name = "eosg-e2e"
	creds.product_version = "1.0"
	creds.product_id = _env("PRODUCT_ID")
	creds.sandbox_id = _env("SANDBOX_ID")
	creds.deployment_id = _env("DEPLOYMENT_ID")
	creds.client_id = _env("CLIENT_ID")
	creds.client_secret = _env("CLIENT_SECRET")
	creds.encryption_key = _env("ENCRYPTION_KEY")
	return creds


func set_up_platform() -> bool:
	if HPlatform.is_ready():
		return true
	return done(await HPlatform.setup_eos_async(credentials()), HPlatform)


func sign_in() -> bool:
	if not await set_up_platform():
		return false
	if kind == EPIC:
		var epic_ok: bool = await HAuth.login_devtool_async(DEV_AUTH_URL, credential)
		if epic_ok:
			_signed_in = true
			leaves_private(HAuth.display_name)
			cleanup("%s signs out" % role, sign_out)
		return done(epic_ok, HAuth)
	var device_ok: bool = await HAuth.login_anonymous_async(player_name())
	if device_ok:
		_signed_in = true
		if kind == FRESH:
			cleanup("%s deletes its device id" % role, HAuth.delete_device_id_async)
		cleanup("%s signs out" % role, sign_out)
	return done(device_ok, HAuth)


func sign_out() -> bool:
	if not HAuth.is_logged_in():
		return true
	return await HAuth.logout_async()


func player_name() -> String:
	return "%s-%s" % [tag, role]


func _env(key: String) -> String:
	var env: Node = get_node(^"/root/Env")
	return str(env.call(&"get_var", key))


func _on_operation_failed(operation: String, result_code: EOS.Result) -> void:
	_operation_failures.append("%s: %s" % [operation, EOS.result_str(result_code)])

#endregion


#region Teardown

func _finish() -> void:
	if _finishing:
		return
	_finishing = true
	stopped = true
	_close_open()
	if _ended_early():
		publish(STOP_KEY, role)
	await _before_cleanup()
	while not _cleanups.is_empty():
		var entry: Dictionary = _cleanups.pop_back()
		await _run_cleanup(entry)
	if HPlatform.is_ready():
		EOS.Platform.PlatformInterface.release()
		EOS.Platform.PlatformInterface.shutdown()
	_write_result()
	get_tree().quit()


func _before_cleanup() -> void:
	pass


func _result_extras() -> Dictionary:
	return {}


func _ended_early() -> bool:
	if not _body_done or not _skip.is_empty():
		return true
	for step: Dictionary in _steps:
		if step.status != PASSED:
			return true
	return false


func _run_cleanup(entry: Dictionary) -> void:
	var state := {"done": false, "ok": true}
	var start := Time.get_ticks_msec()
	_call_cleanup(entry.action, state)
	while not state.done and Time.get_ticks_msec() - start < int(CLEANUP_LIMIT_S * 1000.0):
		await get_tree().process_frame
	_cleanup_results.append({
		"text": entry.text,
		"player": role,
		"ok": state.done and state.ok,
		"detail": "" if state.done else "not finished after %d s" % int(CLEANUP_LIMIT_S),
		"duration_ms": Time.get_ticks_msec() - start,
	})
	print("E2E cleanup %s: %s" % [entry.text, "done" if state.done and state.ok else "failed"])


func _call_cleanup(action: Callable, state: Dictionary) -> void:
	var value: Variant = await action.call()
	state.ok = not (value is bool and not value)
	state.done = true


func _write_result() -> void:
	for step: Dictionary in _steps:
		step.erase("ticks")
	var file := FileAccess.open(_result_path + ".tmp", FileAccess.WRITE)
	var result := _result_extras()
	result.merge({
		"player": role,
		"kind": kind,
		"finished": _body_done,
		"signed_in": _signed_in,
		"note": _note,
		"skip": _skip,
		"steps": _steps,
		"cleanups": _cleanup_results,
		"operation_failures": _operation_failures,
		"private": _private_texts,
	})
	file.store_string(JSON.stringify(result))
	file.close()
	DirAccess.rename_absolute(_result_path + ".tmp", _result_path)

#endregion
