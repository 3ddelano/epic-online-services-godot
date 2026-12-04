## An Epic account's user info, returned by [code]HAuth.get_user_info_async[/code] and [code]HFriends[/code]
class_name HUserInfo
extends BaseClass


func _init() -> void:
	super._init("HUserInfo")

## Epic account id of the user
var user_id: String

## Country of the user, empty when unknown
var country: String

## Display name of the user
var display_name: String

## Display name of the user, with characters the font may not render replaced
var display_name_sanitized: String

## Preferred language of the user, empty when unknown
var preferred_language: String

## Nickname the local user gave this user, empty when none
var nickname: String


## Creates an [HUserInfo] from a user info [Dictionary] of the low-level API
static func from_user_info(user_info: Dictionary) -> HUserInfo:
	var ret := HUserInfo.new()
	ret.user_id = user_info.get("user_id", "")
	ret.country = user_info.get("country", "")
	ret.display_name = user_info.get("display_name", "")
	ret.display_name_sanitized = user_info.get("display_name_sanitized", "")
	ret.preferred_language = user_info.get("preferred_language", "")
	ret.nickname = user_info.get("nickname", "")
	return ret
