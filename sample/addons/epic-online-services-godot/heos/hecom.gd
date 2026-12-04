## Autoload that lists the offers of the Epic Games Store, checks what the local user owns, reads and redeems their entitlements, and opens the checkout. Needs an Epic account login.
extends Node

#region Signals

#endregion


#region Public vars

## Read-only. Result of the last call on HEcom that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars

var _log := HLog.logger("HEcom")

#endregion


#region Built-in methods

func _ready() -> void:
	pass

#endregion


#region Public methods

## Returns the offers of the game in the Epic Games Store as [HOffer] objects, with their titles, prices, discounts and purchase limits, or an empty [Array] on failure. Pass an offer's [member HOffer.offer_id] to [method checkout_async] to buy it.[br]
## Ecom needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func get_offers_async() -> Array[HOffer]:
	var operation := "HEcom.get_offers_async"
	var offers: Array[HOffer] = []
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return offers
	var ret: Dictionary = await EOS.Ecom.EcomInterface.query_offers(EOS.Ecom.QueryOffersOptions.new()).completed
	if not _report(operation, ret.result_code):
		return offers
	var count: int = EOS.Ecom.EcomInterface.get_offer_count(EOS.Ecom.GetOfferCountOptions.new())
	for i: int in range(count):
		var copy_opts := EOS.Ecom.CopyOfferByIndexOptions.new()
		copy_opts.offer_index = i
		var copy_ret: Dictionary = EOS.Ecom.EcomInterface.copy_offer_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			offers.append(HOffer.from_offer(copy_ret.offer))
		else:
			_log.error("Failed to copy offer: result_code=%s" % EOS.result_str(copy_ret))
	return offers


## Returns the ids in [param item_ids] that the local user owns, or an empty [Array] on failure. [param item_ids] are catalog item ids from the Developer Portal.[br]
## Ecom needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func owns_async(item_ids: PackedStringArray) -> Array[String]:
	var operation := "HEcom.owns_async"
	var owned: Array[String] = []
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return owned
	var ret: Dictionary = await _query_ownership_async(item_ids)
	if not _report(operation, ret.result_code):
		return owned
	for item: Dictionary in ret.get("item_ownership", []):
		if item.get("ownership_status", EOS.Ecom.OwnershipStatus.NotOwned) == EOS.Ecom.OwnershipStatus.Owned:
			owned.append(item.get("id", ""))
	return owned


## Returns [code]true[/code] when the local user owns the catalog item [param item_id]. Returns [code]false[/code] when they don't or when the call failed; [member last_result] tells them apart.[br]
## Ecom needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func owns_item_async(item_id: String) -> bool:
	var operation := "HEcom.owns_item_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var item_ids := PackedStringArray([item_id])
	var ret: Dictionary = await _query_ownership_async(item_ids)
	if not _report(operation, ret.result_code):
		return false
	for item: Dictionary in ret.get("item_ownership", []):
		if item.get("id", "") == item_id:
			return item.get("ownership_status", EOS.Ecom.OwnershipStatus.NotOwned) == EOS.Ecom.OwnershipStatus.Owned
	return false


## Returns the local user's entitlements as [HEntitlement] objects, or an empty [Array] on failure.[br]
## [param include_redeemed] also returns the entitlements that were already redeemed. [param entitlement_names] limits the result to those names; empty returns every entitlement.[br]
## Ecom needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func get_entitlements_async(include_redeemed: bool = false, entitlement_names: PackedStringArray = PackedStringArray()) -> Array[HEntitlement]:
	var operation := "HEcom.get_entitlements_async"
	var entitlements: Array[HEntitlement] = []
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return entitlements
	var query_opts := EOS.Ecom.QueryEntitlementsOptions.new()
	query_opts.include_redeemed = include_redeemed
	query_opts.entitlement_names = Array(entitlement_names)
	var ret: Dictionary = await EOS.Ecom.EcomInterface.query_entitlements(query_opts).completed
	if not _report(operation, ret.result_code):
		return entitlements
	var count: int = EOS.Ecom.EcomInterface.get_entitlements_count(EOS.Ecom.GetEntitlementsCountOptions.new())
	for i: int in range(count):
		var copy_opts := EOS.Ecom.CopyEntitlementByIndexOptions.new()
		copy_opts.entitlement_index = i
		var copy_ret: Dictionary = EOS.Ecom.EcomInterface.copy_entitlement_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			entitlements.append(HEntitlement.from_entitlement(copy_ret.entitlement))
		else:
			_log.error("Failed to copy entitlement: result_code=%s" % EOS.result_str(copy_ret))
	return entitlements


## Redeems the entitlements with [param entitlement_ids], marking consumable ones as used so they are not granted twice. Returns [code]true[/code] when it worked. Ids that were already redeemed or are invalid don't make it fail.[br]
## Ecom needs a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func redeem_entitlements_async(entitlement_ids: PackedStringArray) -> bool:
	var operation := "HEcom.redeem_entitlements_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var opts := EOS.Ecom.RedeemEntitlementsOptions.new()
	opts.entitlement_ids = Array(entitlement_ids)
	var ret: Dictionary = await EOS.Ecom.EcomInterface.redeem_entitlements(opts).completed
	return _report(operation, ret.result_code)


## Opens the Epic overlay to buy the offers with [param offer_ids]. Returns [code]true[/code] when the purchase finished. When the player closes the purchase, it returns [code]false[/code] and [member last_result] is [code]EOS.Result.Canceled[/code].[br]
## Checkout needs the Epic overlay and a login with an Epic account ([method HAuth.has_epic_account]); without one it fails with [code]EOS.Result.InvalidUser[/code]
func checkout_async(offer_ids: PackedStringArray) -> bool:
	var operation := "HEcom.checkout_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT):
		return false
	var opts := EOS.Ecom.CheckoutOptions.new()
	for offer_id: String in offer_ids:
		opts.entries.append({offer_id = offer_id})
	var ret: Dictionary = await EOS.Ecom.EcomInterface.checkout(opts).completed
	return _report(operation, ret.result_code)

#endregion


#region Private methods

func _query_ownership_async(item_ids: PackedStringArray) -> Dictionary:
	var opts := EOS.Ecom.QueryOwnershipOptions.new()
	opts.catalog_item_ids = Array(item_ids)
	return await EOS.Ecom.EcomInterface.query_ownership(opts).completed


func _report(operation: String, result_code: EOS.Result) -> bool:
	if result_code != EOS.Result.Success:
		_log.error("%s failed: result_code=%s" % [operation, EOS.result_str(result_code)])
	return HUtil._report_result(self, operation, result_code)

#endregion
