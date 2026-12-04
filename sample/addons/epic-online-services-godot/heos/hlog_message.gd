## A log message from the EOS SDK, emitted by [signal HPlatform.log_msg]
class_name HLogMessage
extends BaseClass


func _init() -> void:
	super._init("HLogMessage")

## Category of the message, such as [code]LogEOSAuth[/code]
var category: String

## Severity of the message
var level: EOS.Logging.LogLevel

## Text of the message
var message: String


func _to_string() -> String:
	return "%s | %s | %s" % [category, level, message]
