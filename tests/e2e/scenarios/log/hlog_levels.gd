extends "../../scenario.gd"

const TITLE := "A game logs through its own HLog logger and chooses how much the plugin prints"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HLog.logger", "HEOSLogger.verbose", "HEOSLogger.debug", "HEOSLogger.info", "HEOSLogger.warn", "HEOSLogger.error"]
const LEVELS: Array[String] = ["ERROR", "WARN", "INFO", "DEBUG", "VERBOSE"]


func player() -> void:
	var logger: HLog.HEOSLogger = HLog.logger("E2EGame")
	then_equal("logger returns a logger with the given name", logger.clazz_name, "E2EGame")

	when("the log level is VERBOSE and the game logs at every level")
	HLog.log_level = HLog.LogLevel.VERBOSE
	_log_all(logger, "all")
	var log_text: String = await _log_after("all-ERROR")
	then_equal("every level is printed", _printed(log_text, "all"), LEVELS)
	then("a line has a UTC time, the level and the logger's name", RegEx.create_from_string("\\d{4}-\\d\\d-\\d\\d \\d\\d:\\d\\d:\\d\\d UTC \\[WARN\\] \\[E2EGame\\] all-WARN").search(log_text) != null)

	when("the log level is WARN")
	HLog.log_level = HLog.LogLevel.WARN
	_log_all(logger, "warn")
	then_equal("only errors and warnings are printed", _printed(await _log_after("warn-ERROR"), "warn"), ["ERROR", "WARN"])

	when("the log level is OFF")
	HLog.log_level = HLog.LogLevel.OFF
	_log_all(logger, "off")
	print("e2e-marker-off")
	then_equal("nothing is printed", _printed(await _log_after("e2e-marker-off"), "off"), [])

	when("the plugin itself fails a call at log level OFF and then at ERROR")
	await HStats.get_stats_async()
	print("e2e-marker-quiet")
	then("OFF prints no line for the failure", not (await _log_after("e2e-marker-quiet")).contains("HStats.get_stats_async failed"))
	HLog.log_level = HLog.LogLevel.ERROR
	await HStats.get_stats_async()
	print("e2e-marker-loud")
	then("ERROR prints one line that starts with the call's name", (await _log_after("e2e-marker-loud")).count("[ERROR] [HStats] HStats.get_stats_async failed") == 1)
	then_equal("the level reads back as ERROR", HLog.log_level, HLog.LogLevel.ERROR)


func _log_all(logger: HLog.HEOSLogger, prefix: String) -> void:
	logger.verbose(prefix + "-VERBOSE")
	logger.debug(prefix + "-DEBUG")
	logger.info(prefix + "-INFO")
	logger.warn(prefix + "-WARN")
	logger.error(prefix + "-ERROR")


func _log_after(marker: String) -> String:
	await wait_until(func() -> bool: return own_log().contains(marker), 5.0)
	return own_log()


func _printed(log_text: String, prefix: String) -> Array[String]:
	var printed: Array[String] = []
	for level: String in LEVELS:
		if log_text.contains("[%s] [E2EGame] %s-%s" % [level, prefix, level]):
			printed.append(level)
	return printed
