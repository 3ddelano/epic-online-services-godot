extends "../../scenario.gd"

const TITLE := "A player with an Epic account lists the store's offers, checks what it owns and reads its entitlements"
const PLAYERS := {"player": "epic"}
const COVERS := ["HEcom.get_offers_async", "HEcom.owns_async", "HEcom.owns_item_async", "HEcom.get_entitlements_async", "HEcom.redeem_entitlements_async", "HOffer.from_offer", "HOffer.get_price", "HOffer.get_original_price", "HOffer.get_price_text", "HEntitlement.from_entitlement"]
const NOT_SET_UP: Array[EOS.Result] = [EOS.Result.AccessDenied, EOS.Result.MissingPermissions, EOS.Result.NotConfigured, EOS.Result.Disabled, EOS.Result.EcomCatalogOfferStale]
const NOBODY_OWNS := "0123456789abcdef0123456789abcdef"


func player() -> void:
	when("the game passes no ids")
	then_failed("owns_async fails with InvalidParameters", (await HEcom.owns_async(PackedStringArray())).is_empty(), HEcom, "HEcom.owns_async", EOS.Result.InvalidParameters)
	then_failed("redeem_entitlements_async fails with InvalidParameters", not await HEcom.redeem_entitlements_async(PackedStringArray()), HEcom, "HEcom.redeem_entitlements_async", EOS.Result.InvalidParameters)

	when("the player lists the offers")
	var offers: Array[HOffer] = await HEcom.get_offers_async()
	if HEcom.last_result in NOT_SET_UP:
		then_failed("the failure is reported once under the call's name", offers.is_empty(), HEcom, "HEcom.get_offers_async", HEcom.last_result)
		skip(NEEDS_PORTAL_SETUP, "get_offers_async returned %s; give the product a store with an offer in the Developer Portal and let the client policy use Ecom" % result_of(HEcom))
		return
	if not done(HEcom.last_result == EOS.Result.Success, HEcom):
		return
	if offers.is_empty():
		skip(NEEDS_PORTAL_SETUP, "the store has no offers; add one in the Developer Portal")
		return
	var wrong := PackedStringArray()
	for offer: HOffer in offers:
		if offer.offer_id == "" or offer.title == "":
			wrong.append("an offer without an id or a title")
		if offer.price_result == EOS.Result.Success and (offer.price > offer.original_price or offer.discount_percentage < 0 or offer.discount_percentage > 100 or offer.currency_code == "" or not offer.get_price_text().ends_with(offer.currency_code) or offer.get_price() > offer.get_original_price()):
			wrong.append("an offer with a wrong price")
	then("each offer has an id, a title and a price that is at most its original price", wrong.is_empty(), ", ".join(wrong))

	when("the player checks an item nobody owns")
	then_quiet("owns_item_async returns false with Success", not await HEcom.owns_item_async(NOBODY_OWNS), HEcom, EOS.Result.Success)
	then_quiet("owns_async returns no ids with Success", (await HEcom.owns_async(PackedStringArray([NOBODY_OWNS]))).is_empty(), HEcom, EOS.Result.Success)

	when("the player reads its entitlements")
	var entitlements: Array[HEntitlement] = await HEcom.get_entitlements_async(true)
	then_quiet("get_entitlements_async succeeds", true, HEcom, EOS.Result.Success)
	then("each entitlement has an id and a name", entitlements.all(func(entitlement: HEntitlement) -> bool: return entitlement.entitlement_id != "" and entitlement.entitlement_name != ""))
	then_quiet("asking for a name nobody has returns none", (await HEcom.get_entitlements_async(true, PackedStringArray([tag + "-none"]))).is_empty(), HEcom, EOS.Result.Success)
