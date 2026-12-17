extends "../../scenario.gd"

const TITLE := "A game chooses how much the SDK logs and gets each message through log_msg"
const PLAYERS := {"player": "device"}
const COVERS := ["HPlatform.set_eos_log_level", "HStats.get_stats_async", "EOS.Logging.LoggingInterface.set_log_level"]


func player() -> void:
	var messages: Array[HLogMessage] = []
	HPlatform.log_msg.connect(func(msg: HLogMessage) -> void: messages.append(msg))

	when("the game turns the SDK log off for every category")
	then_done("set_eos_log_level returns true", HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Off), HPlatform)
	await sleep(0.5)
	messages.clear()
	await HStats.get_stats_async()
	await sleep(0.5)
	then_equal("a backend call emits no log_msg", messages.size(), 0)

	when("the game sets every category to VeryVerbose")
	then_done("set_eos_log_level returns true", HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.VeryVerbose), HPlatform)
	await HStats.get_stats_async()
	await then_eventually("a backend call emits log_msg", func() -> bool: return not messages.is_empty(), 10.0)
	var complete := true
	var levels := {}
	for msg: HLogMessage in messages:
		complete = complete and msg.category != "" and msg.message != "" and msg.level in EOS.Logging.LogLevel.values()
		levels[msg.level] = true
	then("every message has a category, a level and a text", complete)
	then("some messages are more detailed than Info", levels.keys().any(func(level: int) -> bool: return level > EOS.Logging.LogLevel.Info), str(levels.keys()))
	if not messages.is_empty():
		var first: HLogMessage = messages[0]
		then("a message prints as category, level name and text", str(first).begins_with(first.category + " | ") and str(first).ends_with(" | " + first.message))

	when("the game lowers every category to Error")
	then_done("set_eos_log_level returns true", HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Error), HPlatform)
	await sleep(0.5)
	messages.clear()
	await HStats.get_stats_async()
	await sleep(0.5)
	then("no message is more detailed than Error", messages.all(func(msg: HLogMessage) -> bool: return msg.level <= EOS.Logging.LogLevel.Error), str(messages.size()))

	when("the game passes a level and a category that do not exist")
	forget_failures()
	then_failed("a wrong level fails", not HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, 9999), HPlatform, "HPlatform.set_eos_log_level", EOS.Result.InvalidParameters)
	then_failed("a wrong category fails", not HPlatform.set_eos_log_level(-7, EOS.Logging.LogLevel.Info), HPlatform, "HPlatform.set_eos_log_level", EOS.Result.InvalidParameters)
	then_equal("the low-level call does not check them", EOS.Logging.LoggingInterface.set_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Off), EOS.Result.Success)
