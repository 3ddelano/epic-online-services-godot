## A user's presence, returned by [code]HPresence.get_presence_async[/code]
class_name HPresenceInfo
extends RefCounted


## Presence data key under which EOS stores the join info set with [code]HPresence.set_join_info_async[/code]. It is read into [member join_info], not [member data]
const JOIN_INFO_KEY: String = "EOS_JoinInfo"


## Epic account id of the user
var epic_account_id: String

## Online status of the user
var status: EOS.Presence.Status = EOS.Presence.Status.Offline

## Rich text the user's game set, like [code]"Racing in Margao"[/code]
var rich_text: String

## Custom key-value data the user's game set, with [String] keys and values. The join info is in [member join_info] instead
var data: Dictionary = {}

## Join info the user's game set with [code]HPresence.set_join_info_async[/code], empty when none is set
var join_info: String

## Id of the product the user is playing, empty when unknown
var product_id: String

## Name of the product the user is playing, empty when unknown
var product_name: String

## Version of the product the user is playing, empty when unknown
var product_version: String

## Platform the user is playing on, empty when unknown
var platform: String


## Creates an [HPresenceInfo] from a presence [Dictionary] returned by [code]EOS.Presence.PresenceInterface.copy_presence[/code]
static func from_presence(presence: Dictionary) -> HPresenceInfo:
	var info := HPresenceInfo.new()
	info.epic_account_id = presence.get("user_id", "")
	info.status = presence.get("status", EOS.Presence.Status.Offline)
	info.rich_text = presence.get("rich_text", "")
	info.product_id = presence.get("product_id", "")
	info.product_name = presence.get("product_name", "")
	info.product_version = presence.get("product_version", "")
	info.platform = presence.get("platform", "")
	for record: Dictionary in presence.get("records", []):
		var key: String = record.get("key", "")
		if key == JOIN_INFO_KEY:
			info.join_info = record.get("value", "")
		else:
			info.data[key] = record.get("value", "")
	return info


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HPresenceInfo")
