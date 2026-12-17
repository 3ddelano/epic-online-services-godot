extends "../../scenario.gd"

const TITLE := "A player without sanctions queries its active sanctions and cannot appeal one that does not exist"
const PLAYERS := {"player": "device"}
const COVERS := ["EOS.Sanctions.SanctionsInterface.query_active_player_sanctions", "EOS.Sanctions.SanctionsInterface.get_player_sanction_count", "EOS.Sanctions.SanctionsInterface.copy_all_player_sanctions", "EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index", "EOS.Sanctions.SanctionsInterface.create_player_sanction_appeal"]


func player() -> void:
	when("the player queries its active sanctions")
	var ret: Dictionary = await EOS.Sanctions.SanctionsInterface.query_active_player_sanctions(EOS.Sanctions.QueryActivePlayerSanctionsOptions.new()).completed
	if not then_equal("query_active_player_sanctions succeeds", EOS.result_str(ret), "Success"):
		return
	then("the result names the player as the target", ret.get("target_user_id") == HAuth.product_user_id)
	then_equal("the test player has no sanctions", EOS.Sanctions.SanctionsInterface.get_player_sanction_count(EOS.Sanctions.GetPlayerSanctionCountOptions.new()), 0)
	then_equal("copy_all_player_sanctions returns none", EOS.Sanctions.SanctionsInterface.copy_all_player_sanctions(EOS.Sanctions.CopyAllPlayerSanctionsOptions.new()).size(), 0)
	var by_index: Dictionary = EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index(EOS.Sanctions.CopyPlayerSanctionByIndexOptions.new())
	then_equal("copy_player_sanction_by_index returns NotFound for the first index", EOS.result_str(by_index), "NotFound")

	when("the player appeals a sanction that does not exist")
	var appeal := EOS.Sanctions.CreatePlayerSanctionAppealOptions.new()
	appeal.reason = EOS.Sanctions.SanctionAppealReason.IncorrectSanction
	appeal.reference_id = tag + "-no-such-sanction"
	var appeal_ret: Dictionary = await EOS.Sanctions.SanctionsInterface.create_player_sanction_appeal(appeal).completed
	then("create_player_sanction_appeal fails", not EOS.is_success(appeal_ret), EOS.result_str(appeal_ret))
