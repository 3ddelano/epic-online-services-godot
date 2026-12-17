extends "../../scenario.gd"

const TITLE := "A game maps an Epic account id to its product user id and back"
const PLAYERS := {"player": "epic"}
const COVERS := ["EOS.Connect.ConnectInterface.query_external_account_mappings", "EOS.Connect.ConnectInterface.get_external_account_mapping", "EOS.Connect.ConnectInterface.query_product_user_id_mappings", "EOS.Connect.ConnectInterface.get_product_user_id_mapping", "EOS.Connect.ConnectInterface.get_product_user_external_account_count", "EOS.Connect.ConnectInterface.copy_product_user_external_account_by_index", "EOS.Auth.AuthInterface.copy_id_token"]


func player() -> void:
	when("the game looks up the product user of the player's Epic account id")
	var query := EOS.Connect.QueryExternalAccountMappingsOptions.new()
	query.account_id_type = EOS.ExternalAccountType.Epic
	query.external_account_ids = PackedStringArray([HAuth.epic_account_id])
	var queried: Dictionary = await EOS.Connect.ConnectInterface.query_external_account_mappings(query).completed
	then_equal("query_external_account_mappings completes with Success", EOS.result_str(queried), "Success")
	var mapping := EOS.Connect.GetExternalAccountMappingsOptions.new()
	mapping.account_id_type = EOS.ExternalAccountType.Epic
	mapping.target_external_user_id = HAuth.epic_account_id
	then("get_external_account_mapping returns the player's product user id", EOS.Connect.ConnectInterface.get_external_account_mapping(mapping) == HAuth.product_user_id)
	mapping.target_external_user_id = "0".repeat(31) + "1"
	then_equal("an account that was not queried maps to nothing", EOS.Connect.ConnectInterface.get_external_account_mapping(mapping), "")

	when("the game looks up the accounts of the player's product user id")
	var reverse := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	reverse.product_user_ids = PackedStringArray([HAuth.product_user_id])
	var reversed: Dictionary = await EOS.Connect.ConnectInterface.query_product_user_id_mappings(reverse).completed
	then_equal("query_product_user_id_mappings completes with Success", EOS.result_str(reversed), "Success")
	var by_type := EOS.Connect.GetProductUserIdMappingOptions.new()
	by_type.account_id_type = EOS.ExternalAccountType.Epic
	by_type.target_product_user_id = HAuth.product_user_id
	var epic: Dictionary = EOS.Connect.ConnectInterface.get_product_user_id_mapping(by_type)
	then("get_product_user_id_mapping returns the Epic account id", EOS.is_success(epic) and epic.account_id == HAuth.epic_account_id, EOS.result_str(epic))
	by_type.account_id_type = EOS.ExternalAccountType.Steam
	then_equal("it returns NotFound for a Steam account the player does not have", EOS.result_str(EOS.Connect.ConnectInterface.get_product_user_id_mapping(by_type)), "NotFound")
	var count_opts := EOS.Connect.GetProductUserExternalAccountCountOptions.new()
	count_opts.target_user_id = HAuth.product_user_id
	var count: int = EOS.Connect.ConnectInterface.get_product_user_external_account_count(count_opts)
	then("the product user has at least one external account", count >= 1, str(count))
	var index_opts := EOS.Connect.CopyProductUserExternalAccountByIndexOptions.new()
	index_opts.target_user_id = HAuth.product_user_id
	index_opts.external_account_info_index = count
	then("copying one past the last index fails", not EOS.is_success(EOS.Connect.ConnectInterface.copy_product_user_external_account_by_index(index_opts)))

	when("the player copies the id token of its Epic account")
	var token: Dictionary = EOS.Auth.AuthInterface.copy_id_token(EOS.Auth.CopyIdTokenOptions.new())
	then("copy_id_token returns a JWT for the Epic account", EOS.is_success(token) and token.id_token.account_id == HAuth.epic_account_id and str(token.id_token.json_web_token).split(".").size() == 3, EOS.result_str(token))
