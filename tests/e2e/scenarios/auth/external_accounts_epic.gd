extends "../../scenario.gd"

const TITLE := "A player with an Epic account reads the accounts linked to its product user and its user info"
const PLAYERS := {"player": "epic"}
const COVERS := ["HAuth.get_external_accounts_async", "HAuth.get_product_user_info_async", "HAuth.get_external_account_by_type_async", "HAuth.get_user_info_async", "HExternalAccount.from_external_account_info", "HUserInfo.from_user_info"]


func player() -> void:
	given("the login filled external_account_info")
	var filled: HExternalAccount = HAuth.external_account_info
	then("external_account_info is the Epic account", filled != null and filled.account_id == HAuth.epic_account_id and filled.account_id_type == EOS.ExternalAccountType.Epic)

	when("the player asks for all its external accounts")
	var accounts: Array[HExternalAccount] = await HAuth.get_external_accounts_async()
	var epic: Array[HExternalAccount] = accounts.filter(func(account: HExternalAccount) -> bool: return account.account_id_type == EOS.ExternalAccountType.Epic)
	if then("get_external_accounts_async returns one Epic account", epic.size() == 1, "%d accounts, %s" % [accounts.size(), result_of(HAuth)]):
		then("it is the logged in Epic account, linked to this product user", epic[0].account_id == HAuth.epic_account_id and epic[0].product_user_id == HAuth.product_user_id)
		then("it has the login's display name and a last login time", epic[0].display_name == HAuth.display_name and epic[0].last_login_time > 0)

	when("the player asks for the account it last logged in with")
	var last: HExternalAccount = await HAuth.get_product_user_info_async()
	then("get_product_user_info_async returns the Epic account", last != null and last.account_id == HAuth.epic_account_id, result_of(HAuth))

	when("the player asks for a Steam account it does not have")
	forget_failures()
	then_quiet("get_external_account_by_type_async returns null with NotFound", await HAuth.get_external_account_by_type_async(EOS.ExternalAccountType.Steam) == null, HAuth, EOS.Result.NotFound)

	when("the player reads its user info")
	var info: HUserInfo = await HAuth.get_user_info_async()
	if then("get_user_info_async returns it", info != null, result_of(HAuth)):
		then("it has the account id and both display names", info.user_id == HAuth.epic_account_id and info.display_name == HAuth.display_name and info.display_name_sanitized != "")
		then("it is not marked as a friend", not info.is_friend() and info.friend_status == EOS.Friends.FriendsStatus.NotFriends)

	when("the game passes ids that are not Epic account ids")
	forget_failures()
	then_failed("a malformed id fails with InvalidParameters", await HAuth.get_user_info_async("nope") == null, HAuth, "HAuth.get_user_info_async", EOS.Result.InvalidParameters)
	then_failed("a product user id fails with NotFound", await HAuth.get_user_info_async(HAuth.product_user_id) == null, HAuth, "HAuth.get_user_info_async", EOS.Result.NotFound)
