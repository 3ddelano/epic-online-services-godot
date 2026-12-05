## A log message from the EOS SDK, emitted by [signal HPlatform.log_msg]
class_name HLogMessage
extends RefCounted


## Category of the message, such as [code]LogEOSAuth[/code]
var category: String

## Severity of the message
var level: EOS.Logging.LogLevel

## Text of the message
var message: String


func _to_string() -> String:
	var level_name: Variant = EOS.Logging.LogLevel.find_key(level)
	return "%s | %s | %s" % [category, level_name if level_name != null else level, message]
