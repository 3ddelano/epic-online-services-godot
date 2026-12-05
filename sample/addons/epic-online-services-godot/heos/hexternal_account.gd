## An external account linked to a product user, returned by [method HAuth.get_external_accounts_async], [method HAuth.get_external_account_by_type_async] and [method HAuth.get_product_user_info_async].
class_name HExternalAccount
extends RefCounted


## Product user id the external account is linked to
var product_user_id: String

## Display name of the external account, empty when it has none
var display_name: String

## Id of the external account
var account_id: String

## Type of the external account
var account_id_type: EOS.ExternalAccountType = EOS.ExternalAccountType.Epic

## Unix timestamp of the user's last login with this account, or [constant EOS.Connect.CONNECT_TIME_UNDEFINED]
var last_login_time: int = EOS.Connect.CONNECT_TIME_UNDEFINED


## Creates an [HExternalAccount] from an external account info [Dictionary] of the low-level API
static func from_external_account_info(info: Dictionary) -> HExternalAccount:
	var ret := HExternalAccount.new()
	ret.product_user_id = info.get("product_user_id", "")
	ret.display_name = info.get("display_name", "")
	ret.account_id = info.get("account_id", "")
	ret.account_id_type = info.get("account_id_type", EOS.ExternalAccountType.Epic)
	ret.last_login_time = info.get("last_login_time", EOS.Connect.CONNECT_TIME_UNDEFINED)
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HExternalAccount")
