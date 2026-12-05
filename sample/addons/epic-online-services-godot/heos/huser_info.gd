## An Epic account's user info, returned by [method HAuth.get_user_info_async] and [method HFriends.get_friends_async].
class_name HUserInfo
extends RefCounted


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

## The local user's friend status with this user in [member HFriends.friends] and [method HFriends.get_friends_async]: [code]Friends[/code], or [code]InviteSent[/code] or [code]InviteReceived[/code] for a pending friend request. Always [code]NotFriends[/code] in [method HAuth.get_user_info_async]
var friend_status: EOS.Friends.FriendsStatus = EOS.Friends.FriendsStatus.NotFriends

## Whether the local user and this user are friends, not just a pending friend request. Only set in [HFriends] results, like [member friend_status]
func is_friend() -> bool:
	return friend_status == EOS.Friends.FriendsStatus.Friends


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


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HUserInfo")
