extends Mission

var _offers: Array[Dictionary] = []
var _offer_table: DataTable
var _offer_pick: OptionButton
var _item_table: DataTable


func lead() -> String:
	return "The Ecom interface reads the offers you set up for your product in the Epic Games Store. Here you list them with their prices and look at the items each offer grants."


func how_it_works() -> String:
	return "An [b]offer[/b] is what a player buys: it has a title, a price and one or more [b]items[/b]. Owning an item gives the player an [b]entitlement[/b], which is what your game checks.\n\nEcom calls act for an Epic account, not a product user, so the player must sign in with an Epic account. [b]query_offers[/b] downloads the catalog into the SDK's cache; [b]get_offer_count[/b] and [b]copy_offer_by_index[/b] then read it without another request.\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HEcom.get_offers_async[/b] does all three and returns each offer with its title, price, discount and purchase limit."


func docs() -> Array:
	return [
		["Ecom overview", "https://dev.epicgames.com/docs/epic-games-store/services/ecom/ecom-overview"],
		["EOS_Ecom_QueryOffers", "https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-offers"],
	]


func build() -> void:
	var account := add_step("account", "Check your Epic account", "Ecom calls act for an Epic account, so Device ID sign-ins cannot use the store.")
	account.add_action("Check", _check_account, true)
	var offers := add_step("offers", "Query the offers", "Download the store catalog for this product.")
	_offer_table = table(["Offer", "Price", "For sale"], "No offers loaded yet.")
	offers.add_body(_offer_table)
	offers.add_action("Query offers", _query_offers, true)
	offers.repeatable = true
	var items := add_step("items", "Look inside an offer", "Pick an offer to see the items it grants.")
	_offer_pick = option_input([])
	items.add_body(field("Offer", _offer_pick))
	_item_table = table(["Item", "Entitlement name", "Type"], "Pick an offer and press Show items.")
	items.add_body(_item_table)
	items.add_action("Show items", _show_items, true)
	items.repeatable = true


func on_start() -> void:
	_check_account()


func _check_account() -> void:
	if epic_account_id() != "":
		done("account", "Signed in with an Epic account.")
	else:
		failed("account", "This player has no Epic account. Sign out and sign in with Dev Auth, Account Portal or Persistent Auth.")


func _query_offers() -> void:
	waiting("offers", "Asking the store for offers…")
	#region offers
	var opts := EOS.Ecom.QueryOffersOptions.new()
	var ret: Dictionary = await track(EOS.Ecom.EcomInterface.query_offers(opts), "query_offers").completed
	if not EOS.is_success(ret):
		failed("offers", "query_offers failed: %s. Offers need to be set up for this product in the Developer Portal." % EOS.result_str(ret))
		return
	var offers: Array[Dictionary] = []
	var count := EOS.Ecom.EcomInterface.get_offer_count(EOS.Ecom.GetOfferCountOptions.new())
	for i in count:
		var copy_opts := EOS.Ecom.CopyOfferByIndexOptions.new()
		copy_opts.offer_index = i
		var copy_ret := EOS.Ecom.EcomInterface.copy_offer_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			offers.append(copy_ret.offer)
	#endregion
	_offers = offers
	_offer_table.clear()
	_offer_pick.clear()
	for offer in _offers:
		_offer_table.add_row([offer.title_text, _price(offer), "Yes" if offer.available_for_purchase else "No"])
		_offer_pick.add_item(offer.title_text)
	if _offers.is_empty():
		done("offers", "The call worked, but this product has no offers. Add some in the Developer Portal under your product's store settings.")
		skip("items", "There are no offers to look inside.")
	else:
		done("offers", "Found %d offer%s." % [_offers.size(), "" if _offers.size() == 1 else "s"])
		_offer_pick.select(0)


func _show_items() -> void:
	if _offers.is_empty() or _offer_pick.selected < 0:
		failed("items", "Query the offers first.")
		return
	var offer_id: String = _offers[_offer_pick.selected].id
	#region items
	var count_opts := EOS.Ecom.GetOfferItemCountOptions.new()
	count_opts.offer_id = offer_id
	var items: Array[Dictionary] = []
	for i in EOS.Ecom.EcomInterface.get_offer_item_count(count_opts):
		var item_opts := EOS.Ecom.CopyOfferItemByIndexOptions.new()
		item_opts.offer_id = offer_id
		item_opts.item_index = i
		var item_ret := EOS.Ecom.EcomInterface.copy_offer_item_by_index(item_opts)
		if EOS.is_success(item_ret):
			items.append(item_ret.item)
	#endregion
	_item_table.clear()
	for item in items:
		_item_table.add_row([item.title_text, item.entitlement_name, EOS.Ecom.EcomItemType.find_key(item.item_type)])
	done("items", "This offer grants %d item%s." % [items.size(), "" if items.size() == 1 else "s"])


func _price(offer: Dictionary) -> String:
	var decimals: int = offer.get("decimal_point", 2)
	var amount := float(offer.get("current_price64", 0)) / pow(10.0, decimals)
	if amount == 0.0:
		return "Free"
	return "%s %s" % [String.num(amount, decimals), offer.get("currency_code", "")]
