extends "../../scenario.gd"

const TITLE := "The store calls fail with InvalidUser for a player without an Epic account, and offers and entitlements read as typed objects"
const PLAYERS := {"player": "device"}
const COVERS := ["HEcom.get_offers_async", "HEcom.owns_async", "HEcom.owns_item_async", "HEcom.get_entitlements_async", "HEcom.redeem_entitlements_async", "HEcom.checkout_async", "HOffer.from_offer", "HOffer.get_price", "HOffer.get_original_price", "HOffer.get_price_text", "HEntitlement.from_entitlement"]


func player() -> void:
	when("a Device ID player uses the store")
	var ids := PackedStringArray(["item"])
	then_failed("get_offers_async returns no offers", (await HEcom.get_offers_async()).is_empty(), HEcom, "HEcom.get_offers_async", EOS.Result.InvalidUser)
	then_failed("owns_async returns no ids", (await HEcom.owns_async(ids)).is_empty(), HEcom, "HEcom.owns_async", EOS.Result.InvalidUser)
	then_failed("owns_item_async returns false", not await HEcom.owns_item_async("item"), HEcom, "HEcom.owns_item_async", EOS.Result.InvalidUser)
	then_failed("get_entitlements_async returns no entitlements", (await HEcom.get_entitlements_async()).is_empty(), HEcom, "HEcom.get_entitlements_async", EOS.Result.InvalidUser)
	then_failed("redeem_entitlements_async returns false", not await HEcom.redeem_entitlements_async(ids), HEcom, "HEcom.redeem_entitlements_async", EOS.Result.InvalidUser)
	then_failed("checkout_async returns false without opening anything", not await HEcom.checkout_async(ids), HEcom, "HEcom.checkout_async", EOS.Result.InvalidUser)

	when("the game turns a discounted offer of the low-level API into an HOffer")
	var offer: HOffer = HOffer.from_offer({"id": "offer-1", "title_text": "Gold pack", "description_text": "100 gold", "long_description_text": "A hundred gold coins", "currency_code": "USD", "price_result": EOS.Result.Success, "current_price64": 374, "original_price64": 499, "decimal_point": 2, "discount_percentage": 75, "purchase_limit": 3, "available_for_purchase": true, "expiration_timestamp": 1900000000})
	then("it has the id, the texts and the limits", offer.offer_id == "offer-1" and offer.title == "Gold pack" and offer.description == "100 gold" and offer.long_description == "A hundred gold coins" and offer.purchase_limit == 3 and offer.available_for_purchase and offer.expiration_timestamp == 1900000000)
	then("get_price and get_original_price are amounts of the currency", is_equal_approx(offer.get_price(), 3.74) and is_equal_approx(offer.get_original_price(), 4.99))
	then_equal("get_price_text shows the amount and the currency", offer.get_price_text(), "3.74 USD")
	then_equal("discount_percentage is how much is taken off", offer.discount_percentage, 25)

	when("the offer's price could not be read")
	var unpriced: HOffer = HOffer.from_offer({"id": "offer-2", "price_result": EOS.Result.EcomCatalogOfferPriceInvalid, "current_price64": 999, "original_price64": 999, "discount_percentage": 50, "currency_code": "JPY"})
	then("the prices and the discount are 0 and price_result says why", unpriced.price == 0 and unpriced.original_price == 0 and unpriced.discount_percentage == 0 and unpriced.price_result == EOS.Result.EcomCatalogOfferPriceInvalid)
	then("a currency without decimals prints whole amounts", unpriced.get_price_text() == "0 JPY" and unpriced.purchase_limit == -1 and unpriced.expiration_timestamp == -1)

	when("the game turns an entitlement of the low-level API into an HEntitlement")
	var entitlement: HEntitlement = HEntitlement.from_entitlement({"entitlement_id": "ent-1", "entitlement_name": "gold", "catalog_item_id": "item-1", "server_index": 2, "redeemed": true, "end_timestamp": 1900000000})
	then("it has the ids, the name and the redeemed flag", entitlement.entitlement_id == "ent-1" and entitlement.entitlement_name == "gold" and entitlement.catalog_item_id == "item-1" and entitlement.server_index == 2 and entitlement.redeemed and entitlement.end_timestamp == 1900000000)
	var bare: HEntitlement = HEntitlement.from_entitlement({"entitlement_id": "ent-2"})
	then("missing fields keep their defaults", not bare.redeemed and bare.server_index == -1 and bare.end_timestamp == -1)
