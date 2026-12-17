extends "../../scenario.gd"

const TITLE := "A game reports the start and the end of a player's session to Metrics"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.Metrics.MetricsInterface.begin_player_session", "EOS.Metrics.MetricsInterface.end_player_session"]
const LEAVES := ["a player session of a few seconds in the product's metrics"]


func player() -> void:
	var begin := EOS.Metrics.BeginPlayerSessionOptions.new()
	begin.account_id_type = EOS.Metrics.MetricsAccountIdType.External
	begin.account_id = HAuth.product_user_id
	begin.display_name = player_name()
	begin.controller_type = EOS.Metrics.UserControllerType.MouseKeyboard
	begin.game_session_id = tag
	var end := EOS.Metrics.EndPlayerSessionOptions.new()
	end.account_id_type = EOS.Metrics.MetricsAccountIdType.External
	end.account_id = HAuth.product_user_id

	when("the game ends a session that was never started")
	then_equal("end_player_session returns NotFound", EOS.result_str(EOS.Metrics.MetricsInterface.end_player_session(end)), "NotFound")

	when("the game begins a player session with the product user id as an external account")
	then_equal("begin_player_session returns Success", EOS.result_str(EOS.Metrics.MetricsInterface.begin_player_session(begin)), "Success")
	cleanup("the game ends the player session", func() -> bool:
		EOS.Metrics.MetricsInterface.end_player_session(end)
		return true)

	when("the game begins it again while it runs")
	then_equal("begin_player_session returns DuplicateNotAllowed", EOS.result_str(EOS.Metrics.MetricsInterface.begin_player_session(begin)), "DuplicateNotAllowed")

	when("the game plays for two seconds and ends the session")
	await sleep(2.0)
	then_equal("end_player_session returns Success", EOS.result_str(EOS.Metrics.MetricsInterface.end_player_session(end)), "Success")
	then_equal("ending it twice returns NotFound", EOS.result_str(EOS.Metrics.MetricsInterface.end_player_session(end)), "NotFound")

	when("the game begins a session without an account id")
	begin.account_id = ""
	then_equal("begin_player_session returns InvalidParameters", EOS.result_str(EOS.Metrics.MetricsInterface.begin_player_session(begin)), "InvalidParameters")
