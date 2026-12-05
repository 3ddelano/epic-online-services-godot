## An entitlement the local user owns, returned by [method HEcom.get_entitlements_async]
class_name HEntitlement
extends RefCounted


## Id of this entitlement, passed to [method HEcom.redeem_entitlements_async]
var entitlement_id: String

## Name of the entitlement, as set up for the item in the Developer Portal
var entitlement_name: String

## Id of the catalog item that granted this entitlement
var catalog_item_id: String

## Server index of the entitlement, or [code]-1[/code] when it has none
var server_index: int = -1

## Whether the entitlement was redeemed
var redeemed: bool

## Unix timestamp when the entitlement expires, or [code]-1[/code] when it never expires
var end_timestamp: int = -1


## Creates an [HEntitlement] from an entitlement [Dictionary] returned by [code]EOS.Ecom.EcomInterface.copy_all_entitlements[/code]
static func from_entitlement(entitlement: Dictionary) -> HEntitlement:
	var result := HEntitlement.new()
	result.entitlement_id = entitlement.get("entitlement_id", "")
	result.entitlement_name = entitlement.get("entitlement_name", "")
	result.catalog_item_id = entitlement.get("catalog_item_id", "")
	result.server_index = entitlement.get("server_index", -1)
	result.redeemed = entitlement.get("redeemed", false)
	result.end_timestamp = entitlement.get("end_timestamp", -1)
	return result


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HEntitlement")
