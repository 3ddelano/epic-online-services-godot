extends Mission

const LEVELS := ["Error", "Warning", "Info", "Verbose", "VeryVerbose"]

var _level: OptionButton
var _log_table: DataTable
var _log_counts := {}


func lead() -> String:
	return "Everything in EOS starts with a platform. The sample creates one when it starts, using the ids in sample/.env. Here you check it is up and turn the SDK's own logging up and down."


func how_it_works() -> String:
	return "The SDK is initialized once per process, then [b]create[/b] makes a platform handle for your product, sandbox and deployment. Every interface (Auth, Lobby, Stats…) is reached through that handle, and the [b]EOSGRuntime[/b] autoload ticks it every frame so callbacks arrive.\n\nThe SDK writes its own log through a callback. The plugin forwards it to [code]HPlatform.log_msg[/code]; you choose how much it says per category."


func docs() -> Array:
	return [
		["Platform interface", "https://dev.epicgames.com/docs/game-services/eos-platform-interface"],
		["Logging interface", "https://dev.epicgames.com/docs/game-services/eos-logging-interface"],
	]


func build() -> void:
	add_step("platform", "Create the platform", "The sample did this at startup from sample/.env.", "res://Main.gd::Create the platform")
	var version := add_step("version", "Read the SDK version", "Ask the SDK which version is running.")
	version.add_action("Get version", _read_version, true)
	var logs := add_step("logs", "Turn up the logs", "Pick a level and watch which categories start talking.")
	_level = option_input(LEVELS, 2)
	logs.add_body(field("Log level for all categories", _level))
	_log_table = table(["Category", "Messages"], "No SDK messages yet at this level.")
	logs.add_body(_log_table)
	logs.add_action("Apply", _apply_level, true)
	logs.repeatable = true
	HPlatform.log_msg.connect(_on_log)


func on_start() -> void:
	if Playground.platform_ready:
		done("platform", "Platform created at startup.")
	else:
		failed("platform", "The platform was not created. Check that sample/.env has your Developer Portal ids, then restart.")


func _read_version() -> void:
	#region version
	var version := EOS.Version.VersionInterface.get_version()
	var constants := EOS.Version.VersionInterface.get_constants()
	print("EOS SDK %s, %s" % [version, constants.copyright_string])
	#endregion
	Activity.record_result("get_version", EOS.Result.Success, version)
	done("version", "EOS SDK %s" % version)


func _apply_level() -> void:
	var level_name: String = LEVELS[_level.selected]
	#region logs
	var level: EOS.Logging.LogLevel = EOS.Logging.LogLevel[level_name]
	var result := EOS.Logging.set_log_level(EOS.Logging.LogCategory.AllCategories, level)
	#endregion
	record("set_log_level", result, level_name)
	_log_counts.clear()
	_log_table.clear()
	if ok(result):
		done("logs", "Logging at %s. Messages appear in the table as the SDK sends them." % level_name)
	else:
		failed("logs", result)


func _on_log(msg: EOS.Logging.LogMessage) -> void:
	if not step("logs").is_finished():
		return
	_log_counts[msg.category] = _log_counts.get(msg.category, 0) + 1
	_log_table.clear()
	var keys := _log_counts.keys()
	keys.sort_custom(func(a, b): return _log_counts[a] > _log_counts[b])
	for k in keys.slice(0, 6):
		_log_table.add_row([k, _log_counts[k]])


func cleanup() -> void:
	if HPlatform.log_msg.is_connected(_on_log):
		HPlatform.log_msg.disconnect(_on_log)
