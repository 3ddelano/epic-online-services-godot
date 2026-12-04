extends Mission

var _profile: DataTable
var _accounts: DataTable


func lead() -> String:
	return "A signed-in player has up to two IDs: an Epic account ID from Auth and a product user ID from Connect. Here you read the profile behind each and check that they point at the same person."


func how_it_works() -> String:
	return "[b]UserInfo[/b] reads Epic account profiles (display name, country, language). You query first, which fetches from the backend, then copy the cached result.\n\n[b]Connect[/b] keeps the mapping between a product user ID and every external account linked to it (Epic, Steam, a device ID…). Querying the mappings for a product user lets you list those accounts; querying an external account ID gives you back the product user ID, which is how you find another player in game services when you only know their Epic account."


func docs() -> Array:
	return [
		["UserInfo interface", "https://dev.epicgames.com/docs/epic-account-services/eos-user-info-interface"],
		["Connect interface", "https://dev.epicgames.com/docs/game-services/eos-connect-interface"],
	]


func build() -> void:
	var profile := add_step("user_info", "Read your Epic profile", "Query and copy your Epic account's user info.")
	_profile = table(["Field", "Value"], "Nothing read yet.")
	profile.add_body(_profile)
	profile.add_action("Read profile", _read_profile, true)

	var accounts := add_step("accounts", "List linked accounts", "Ask Connect which external accounts belong to your product user ID.")
	_accounts = table(["Account type", "Display name", "Last sign-in"], "Nothing read yet.")
	accounts.add_body(_accounts)
	accounts.add_action("List accounts", _list_accounts, true)

	var lookup := add_step("lookup", "Map back from Epic to product user", "Look up which product user ID your Epic account belongs to.")
	lookup.add_action("Look up", _lookup, true)


func on_start() -> void:
	if not HAuth.has_epic_account():
		skip("user_info", "Signed in without an Epic account (device ID), so there is no Epic profile to read.")
		skip("lookup", "Needs an Epic account to look up.")


func _masked(text: String) -> String:
	return "hidden" if PlayerLink.anonymize and text != "" else (text if text != "" else "–")


func _read_profile() -> void:
	waiting("user_info", "Querying user info…")
	#region user_info
	var query := EOS.UserInfo.QueryUserInfoOptions.new()
	query.target_user_id = HAuth.epic_account_id
	var ret: Dictionary = await track(EOS.UserInfo.UserInfoInterface.query_user_info(query), "query_user_info").completed
	var copy := EOS.UserInfo.CopyUserInfoOptions.new()
	copy.target_user_id = HAuth.epic_account_id
	var info = EOS.UserInfo.UserInfoInterface.copy_user_info(copy).get("user_info")
	#endregion
	if not ok(ret) or not info is Dictionary:
		failed("user_info", ret)
		return
	_profile.clear()
	_profile.add_row(["Display name", _masked(info.get("display_name", ""))])
	_profile.add_row(["Nickname", _masked(info.get("nickname", ""))])
	_profile.add_row(["Country", info.get("country", "") if info.get("country", "") != "" else "–"])
	_profile.add_row(["Preferred language", info.get("preferred_language", "") if info.get("preferred_language", "") != "" else "–"])
	done("user_info", "Profile copied from the UserInfo cache.")


func _list_accounts() -> void:
	waiting("accounts", "Querying mappings…")
	#region accounts
	var query := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	query.product_user_ids = [HAuth.product_user_id]
	var ret: Dictionary = await track(EOS.Connect.ConnectInterface.query_product_user_id_mappings(query), "query_product_user_id_mappings").completed
	var count_opts := EOS.Connect.GetProductUserExternalAccountCountOptions.new()
	count_opts.target_user_id = HAuth.product_user_id
	var count := EOS.Connect.ConnectInterface.get_product_user_external_account_count(count_opts)
	var linked: Array = []
	for i in count:
		var copy := EOS.Connect.CopyProductUserExternalAccountByIndexOptions.new()
		copy.target_user_id = HAuth.product_user_id
		copy.external_account_info_index = i
		linked.append(EOS.Connect.ConnectInterface.copy_product_user_external_account_by_index(copy).get("external_account_info", {}))
	#endregion
	if not ok(ret):
		failed("accounts", ret)
		return
	_accounts.clear()
	for account in linked:
		if account == null or not account is Dictionary or account.is_empty():
			continue
		var type_name = EOS.ExternalAccountType.find_key(int(account.get("account_id_type", -1)))
		var last_login: int = int(account.get("last_login_time", -1))
		var when := Time.get_datetime_string_from_unix_time(last_login, true) if last_login > 0 else "–"
		_accounts.add_row([str(type_name) if type_name != null else "Unknown", _masked(account.get("display_name", "")), when])
	done("accounts", "%d linked account%s." % [count, "" if count == 1 else "s"])


func _lookup() -> void:
	waiting("lookup", "Querying external account mappings…")
	#region lookup
	var query := EOS.Connect.QueryExternalAccountMappingsOptions.new()
	query.account_id_type = EOS.ExternalAccountType.Epic
	query.external_account_ids = [HAuth.epic_account_id]
	var ret: Dictionary = await track(EOS.Connect.ConnectInterface.query_external_account_mappings(query), "query_external_account_mappings").completed
	var get_opts := EOS.Connect.GetExternalAccountMappingsOptions.new()
	get_opts.account_id_type = EOS.ExternalAccountType.Epic
	get_opts.target_external_user_id = HAuth.epic_account_id
	var product_user_id := EOS.Connect.ConnectInterface.get_external_account_mapping(get_opts)
	#endregion
	if not ok(ret):
		failed("lookup", ret)
		return
	if product_user_id == HAuth.product_user_id:
		done("lookup", "Your Epic account maps back to your own product user ID.")
	elif product_user_id == "":
		failed("lookup", "No product user is linked to this Epic account yet.")
	else:
		done("lookup", "Your Epic account maps to %s." % who(product_user_id))
