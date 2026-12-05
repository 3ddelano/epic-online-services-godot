## Sets how much the [code]H*[/code] autoloads and classes log, and makes loggers for your own scripts.
##
## See also [EOS.Logging] for EOS SDK logging
class_name HLog
extends RefCounted

## How much the heos classes log. Each level also logs the levels above it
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


## A named logger, used by the [code]H*[/code] classes and available to your own scripts. Get one with [method HLog.logger]. A message is printed when its level is at most [member HLog.log_level]
class HEOSLogger extends RefCounted:
	## The name printed with each message
	var clazz_name: String

	func _init(p_clazz_name: String) -> void:
		clazz_name = p_clazz_name

	## Logs [param msg] at [constant HLog.LogLevel.VERBOSE]
	func verbose(msg: String) -> void:
		_log(LogLevel.VERBOSE, msg)

	## Logs [param msg] at [constant HLog.LogLevel.DEBUG]
	func debug(msg: String) -> void:
		_log(LogLevel.DEBUG, msg)

	## Logs [param msg] at [constant HLog.LogLevel.INFO]
	func info(msg: String) -> void:
		_log(LogLevel.INFO, msg)

	## Logs [param msg] at [constant HLog.LogLevel.WARN]
	func warn(msg: String) -> void:
		_log(LogLevel.WARN, msg)

	## Logs [param msg] at [constant HLog.LogLevel.ERROR]
	func error(msg: String) -> void:
		_log(LogLevel.ERROR, msg)
	
	func _log(level: LogLevel, msg: String) -> void:
		if level <= Engine.get_meta(_LOG_LEVEL_META, _DEFAULT_LOG_LEVEL):
			var timestamp: String = Time.get_datetime_string_from_system(true, true)
			print("%s UTC [%s] [%s] %s" % [timestamp, LogLevel.find_key(level), clazz_name, msg])
	
