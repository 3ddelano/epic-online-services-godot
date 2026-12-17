extends "../../scenario.gd"

const TITLE := "A player asks Kids Web Services for the age of consent"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.KWS.KWSInterface.query_age_gate"]
const NOT_SET_UP: Array[EOS.Result] = [EOS.Result.UnexpectedError, EOS.Result.NotConfigured, EOS.Result.Disabled, EOS.Result.AccessDenied, EOS.Result.MissingPermissions]


func player() -> void:
	when("the player queries the age gate")
	var ret: Dictionary = await EOS.KWS.KWSInterface.query_age_gate().completed
	if ret.result_code in NOT_SET_UP:
		skip(NEEDS_PORTAL_SETUP, "query_age_gate returned %s; enable and configure Kids Web Services for the product in the Developer Portal" % EOS.result_str(ret))
		return
	if not then_equal("query_age_gate succeeds", EOS.result_str(ret), "Success"):
		return
	then("it returns a country code", str(ret.get("country_code", "")) != "")
	then("it returns an age of consent", int(ret.get("age_of_consent", 0)) > 0)
