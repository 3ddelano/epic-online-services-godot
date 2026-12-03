extends Mission

var _controller: OptionButton
var _controllers: Array[int] = []


func lead() -> String:
	return "Metrics tells Epic when a player starts and stops playing. The Developer Portal turns these sessions into player counts and play time for your product."


func how_it_works() -> String:
	return "Call [b]begin_player_session[/b] when the player starts playing and [b]end_player_session[/b] when they stop. Both are instant calls that return a result; the SDK uploads the session in the background.\n\nThe account id is the player's Epic account when they have one, otherwise their product user id with the type [code]External[/code]. The controller type and an optional server address and game session id add detail to the analytics. Sessions show up in the Developer Portal under Game Analytics after some delay."


func docs() -> Array:
	return [
		["Metrics interface", "https://dev.epicgames.com/docs/game-services/eos-metrics-interface"],
		["EOS_Metrics_BeginPlayerSession", "https://dev.epicgames.com/docs/api-ref/functions/eos-metrics-begin-player-session"],
	]


func build() -> void:
	var begin := add_step("begin", "Start a play session", "Tell Epic this player started playing.")
	_controller = OptionButton.new()
	_controller.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for type_name in EOS.Metrics.UserControllerType:
		_controller.add_item(type_name.capitalize())
		_controllers.append(EOS.Metrics.UserControllerType[type_name])
	_controller.select(_controllers.find(EOS.Metrics.UserControllerType.MouseKeyboard))
	begin.add_body(field("Controller", _controller))
	begin.add_action("Begin session", _begin, true)
	var finish := add_step("end", "End the session", "Tell Epic the player stopped.")
	finish.add_action("End session", _end, true)


func _begin() -> void:
	#region begin
	var opts := EOS.Metrics.BeginPlayerSessionOptions.new()
	if HAuth.epic_account_id != "":
		opts.account_id_type = EOS.Metrics.MetricsAccountIdType.Epic
		opts.account_id = HAuth.epic_account_id
	else:
		opts.account_id_type = EOS.Metrics.MetricsAccountIdType.External
		opts.account_id = HAuth.product_user_id
	opts.display_name = HAuth.display_name if HAuth.display_name != "" else "Player"
	opts.controller_type = _controllers[_controller.selected]
	var result := EOS.Metrics.MetricsInterface.begin_player_session(opts)
	#endregion
	record("begin_player_session", result)
	if ok(result):
		done("begin", "Session started as an %s account." % ("Epic" if HAuth.epic_account_id != "" else "external"))
	else:
		failed("begin", result)


func _end() -> void:
	#region end
	var opts := EOS.Metrics.EndPlayerSessionOptions.new()
	if HAuth.epic_account_id != "":
		opts.account_id_type = EOS.Metrics.MetricsAccountIdType.Epic
		opts.account_id = HAuth.epic_account_id
	else:
		opts.account_id_type = EOS.Metrics.MetricsAccountIdType.External
		opts.account_id = HAuth.product_user_id
	var result := EOS.Metrics.MetricsInterface.end_player_session(opts)
	#endregion
	record("end_player_session", result)
	if ok(result):
		done("end", "Session ended. It appears in Game Analytics after a while.")
	else:
		failed("end", result)
