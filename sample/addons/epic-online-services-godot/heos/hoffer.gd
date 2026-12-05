## An offer in the Epic Games Store that the local user can buy, returned by [method HEcom.get_offers_async]
class_name HOffer
extends RefCounted


## Id of the offer, passed to [method HEcom.checkout_async]
var offer_id: String

## Title of the offer, in the user's language
var title: String

## Short description of the offer
var description: String

## Long description of the offer
var long_description: String

## Currency of [member price] and [member original_price], like [code]"USD"[/code]
var currency_code: String

## Whether EOS could read the price. When it is not [code]EOS.Result.Success[/code], [member price], [member original_price] and [member discount_percentage] are [code]0[/code]
var price_result: EOS.Result = EOS.Result.Success

## Price to pay, with discounts, in the smallest unit of the currency: [code]499[/code] with a [member decimal_point] of [code]2[/code] is [code]4.99[/code]. Use [method get_price] for the amount
var price: int

## Price before discounts, in the smallest unit of the currency like [member price]
var original_price: int

## Number of digits of [member price] and [member original_price] after the decimal point
var decimal_point: int

## How much is taken off [member original_price], in percent: [code]0[/code] when the offer is not discounted, [code]25[/code] for 25% off
var discount_percentage: int

## How many times the user can buy the offer, or [code]-1[/code] for no limit
var purchase_limit: int = -1

## Whether the user can buy the offer now
var available_for_purchase: bool

## Unix timestamp when the offer expires, or [code]-1[/code] when it never expires
var expiration_timestamp: int = -1


## Returns [member price] as an amount of the currency, like [code]4.99[/code]
func get_price() -> float:
	return price / pow(10.0, decimal_point)


## Returns [member original_price] as an amount of the currency
func get_original_price() -> float:
	return original_price / pow(10.0, decimal_point)


## Returns the price to show, like [code]"4.99 USD"[/code]
func get_price_text() -> String:
	return "%s %s" % [("%." + str(decimal_point) + "f") % get_price(), currency_code]


## Creates an [HOffer] from an offer [Dictionary] returned by [code]EOS.Ecom.EcomInterface.copy_all_offers[/code]
static func from_offer(offer: Dictionary) -> HOffer:
	var result := HOffer.new()
	result.offer_id = offer.get("id", "")
	result.title = offer.get("title_text", "")
	result.description = offer.get("description_text", "")
	result.long_description = offer.get("long_description_text", "")
	result.currency_code = offer.get("currency_code", "")
	result.price_result = offer.get("price_result", EOS.Result.Success)
	result.decimal_point = offer.get("decimal_point", 0)
	result.purchase_limit = offer.get("purchase_limit", -1)
	result.available_for_purchase = offer.get("available_for_purchase", false)
	result.expiration_timestamp = offer.get("expiration_timestamp", -1)
	if result.price_result == EOS.Result.Success:
		result.price = offer.get("current_price64", 0)
		result.original_price = offer.get("original_price64", 0)
		result.discount_percentage = 100 - clampi(offer.get("discount_percentage", 100), 0, 100)
	return result


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HOffer")
