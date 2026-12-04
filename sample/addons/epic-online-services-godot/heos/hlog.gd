## Used for logging by HEOS classes
##
## See also [EOS.Logging] for EOS SDK logging
class_name HLog
extends RefCounted

enum LogLevel {
	OFF,
	ERROR,
	WARN,
	INFO,
	DEBUG,
	VERBOSE,
}

const _LOG_LEVEL_META := &"hlog_log_level"
const _DEFAULT_LOG_LEVEL := LogLevel.INFO

## Current log level
static var log_level: LogLevel:
	set(value):
		Engine.set_meta(_LOG_LEVEL_META, value)
	get:
		return Engine.get_meta(_LOG_LEVEL_META, _DEFAULT_LOG_LEVEL)


## Returns a new logger for the given class name
static func logger(clazz_name: String) -> HEOSLogger:
	return HEOSLogger.new(clazz_name)


## Used internally by HEOS classes for logging
class HEOSLogger extends RefCounted:
	var clazz_name: String

	func _init(p_clazz_name: String) -> void:
		clazz_name = p_clazz_name

	func verbose(msg: String) -> void:
		_log(LogLevel.VERBOSE, msg)

	func debug(msg: String) -> void:
		_log(LogLevel.DEBUG, msg)

	func info(msg: String) -> void:
		_log(LogLevel.INFO, msg)

	func warn(msg: String) -> void:
		_log(LogLevel.WARN, msg)

	func error(msg: String) -> void:
		_log(LogLevel.ERROR, msg)
	
	func _log(level: LogLevel, msg: String) -> void:
		if level <= Engine.get_meta(_LOG_LEVEL_META, _DEFAULT_LOG_LEVEL):
			var timestamp: String = Time.get_datetime_string_from_system(true, true)
			print("%s [%s] [%s] %s" % [timestamp, LogLevel.find_key(level), clazz_name, msg])
	
