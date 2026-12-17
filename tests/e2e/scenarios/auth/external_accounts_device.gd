extends "../../scenario.gd"

const TITLE := "A Device ID player has no external account, and lookups with a bad id fail"
const PLAYERS := {"player": "device"}
const COVERS := ["HAuth.get_product_user_info_async", "HAuth.get_external_account_by_type_async", "HAuth.get_external_accounts_async"]


func player() -> void:
	when("the player asks for the account it last logged in with")
	then_quiet("get_product_user_info_async returns null with NotFound", await HAuth.get_product_user_info_async() == null, HAuth, EOS.Result.NotFound)
	then("external_account_info stays null", HAuth.external_account_info == null)

	when("the player asks for its Epic and Steam accounts")
	then_quiet("the Epic lookup returns null with NotFound", await HAuth.get_external_account_by_type_async(EOS.ExternalAccountType.Epic) == null, HAuth, EOS.Result.NotFound)
	then_quiet("the Steam lookup returns null with NotFound", await HAuth.get_external_account_by_type_async(EOS.ExternalAccountType.Steam) == null, HAuth, EOS.Result.NotFound)

	when("the player asks for all its external accounts")
	var accounts: Array[HExternalAccount] = await HAuth.get_external_accounts_async()
	then_quiet("get_external_accounts_async succeeds", true, HAuth, EOS.Result.Success)
	then("every account it returns belongs to the player", accounts.all(func(account: HExternalAccount) -> bool: return account.product_user_id == HAuth.product_user_id), str(accounts.size()))
	then("none of them is an Epic account", accounts.all(func(account: HExternalAccount) -> bool: return account.account_id_type != EOS.ExternalAccountType.Epic))

	when("the game passes an id that is not a product user id")
	then_failed("get_product_user_info_async fails", await HAuth.get_product_user_info_async("nope") == null, HAuth, "HAuth.get_product_user_info_async", EOS.Result.InvalidParameters)
	then_failed("get_external_account_by_type_async fails", await HAuth.get_external_account_by_type_async(EOS.ExternalAccountType.Epic, "nope") == null, HAuth, "HAuth.get_external_account_by_type_async", EOS.Result.InvalidParameters)
	then_failed("get_external_accounts_async fails", (await HAuth.get_external_accounts_async("nope")).is_empty(), HAuth, "HAuth.get_external_accounts_async", EOS.Result.InvalidParameters)

	when("the game asks about a well-formed id no player has")
	var nobody: String = "0".repeat(31) + "1"
	var none: Array[HExternalAccount] = await HAuth.get_external_accounts_async(nobody)
	then("get_external_accounts_async returns no account", none.is_empty(), result_of(HAuth))
