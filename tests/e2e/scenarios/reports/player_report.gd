extends "../../scenario.gd"

const TITLE := "A player reports another player's behaviour"
const PLAYERS := {"reporter": "device", "reported": "device"}
const COVERS := ["EOS.Reports.ReportsInterface.send_player_behavior_report"]
const LEAVES := ["two player reports about a reusable test player, in the Developer Portal under Player Moderation"]


func reported() -> void:
	publish("reported_id", HAuth.product_user_id)
	await receive("reports_sent")


func reporter() -> void:
	var reported_id: String = await receive_text("reported_id")
	if reported_id == "":
		return

	when("the reporter sends a cheating report with a message and a JSON context")
	var opts := EOS.Reports.SendPlayerBehaviorReportOptions.new()
	opts.reported_user_id = reported_id
	opts.category = EOS.Reports.PlayerReportsCategory.Cheating
	opts.message = "%s automated test report, please ignore" % tag
	opts.context = JSON.stringify({"run": run_id, "test": true})
	var ret: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	then_equal("send_player_behavior_report succeeds", EOS.result_str(ret), "Success")

	when("the reporter sends a report without a message or a context")
	opts.category = EOS.Reports.PlayerReportsCategory.Other
	opts.message = ""
	opts.context = ""
	var bare: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	then_equal("send_player_behavior_report succeeds", EOS.result_str(bare), "Success")

	when("the reporter sends a report with a context that is not JSON")
	opts.context = "not json"
	var not_json: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	then("it fails", not EOS.is_success(not_json), EOS.result_str(not_json))

	when("the reporter sends a report with the Invalid category")
	opts.context = ""
	opts.category = EOS.Reports.PlayerReportsCategory.Invalid
	var invalid: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	then("it fails", not EOS.is_success(invalid), EOS.result_str(invalid))

	when("the reporter reports itself")
	opts.category = EOS.Reports.PlayerReportsCategory.Other
	opts.reported_user_id = HAuth.product_user_id
	var itself: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	then("it fails", not EOS.is_success(itself), EOS.result_str(itself))
	publish("reports_sent")
