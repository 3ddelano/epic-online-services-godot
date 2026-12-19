extends Mission

const NO_ACCOUNT_HINT := "Ecom calls act for an Epic account and this player has none. Sign out and sign in with Dev Auth, Account Portal or Persistent Auth."
const STORE_SETUP_HINT := "In the Developer Portal, check the product's store setup and make sure the client policy allows Ecom."

var _offers: Array[Dictionary] = []
var _offer_pick: OptionButton
var _entitlements: Array[Dictionary] = []
var _entitlement_table: DataTable


func lead() -> String:
	return "Buying goes through Epic's own checkout: your game asks for it, the overlay shows the purchase, and the player ends up with entitlements your game can read and redeem."


func how_it_works() -> String:
	return "[b]checkout[/b] hands one or more offers to the Epic overlay, which takes the payment. The request completes when the player finishes or closes the purchase. That needs the overlay, so it only works on Windows with the Epic Games Launcher and a product set up for the store.\n\nAfter a purchase the player owns [b]entitlements[/b]. [b]query_entitlements[/b] loads them, and [b]redeem_entitlements[/b] marks consumable ones as used so they are not granted twice.\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HEcom[/b] autoload does each step in one call: [b]HEcom.checkout_async[/b] buys offers, [b]get_entitlements_async[/b] reads entitlements, [b]redeem_entitlements_async[/b] redeems them, and [b]owns_item_async[/b] checks ownership of an item."


func docs() -> Array:
	return [
		["Ecom overview", "https://dev.epicgames.com/docs/epic-games-store/services/ecom/ecom-overview"],
		["EOS_Ecom_Checkout", "https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-checkout"],
		["EOS_Ecom_RedeemEntitlements", "https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-redeem-entitlements"],
	]


func banners() -> Array:
	if epic_account_id() == "" and local_user_id() != "":
		return [["BannerWarn", "This player signed in without an Epic account, so every Ecom call fails. Sign in with Dev Auth, Account Portal or Persistent Auth."]]
	return []


func build() -> void:
	var offers := add_step("offers", "Load the offers", "Checkout needs an offer id, so read the catalog first.")
	_offer_pick = option_input([])
	offers.add_body(field("Offer to buy", _offer_pick))
	offers.add_action("Query offers", _query_offers, true)
	offers.repeatable = true
	offers.continue_on_failure = true
	var buy := add_step("checkout", "Check out an offer", "Opens the purchase in the Epic overlay. Nothing is charged in a dev sandbox.")
	buy.add_action("Check out", _checkout, true)
	buy.continue_on_failure = true
	var owned := add_step("entitlements", "Read what you own", "Load the entitlements this account has for the product. This doesn't need the offers.")
	_entitlement_table = table(["Entitlement", "Redeemed"], "No entitlements loaded yet.")
	owned.add_body(_entitlement_table)
	owned.add_action("Query entitlements", _query_entitlements, true)
	owned.repeatable = true
	var redeem := add_step("redeem", "Redeem them", "Mark the unredeemed entitlements as used.")
	redeem.add_action("Redeem", _redeem, true)


func _query_offers() -> void:
	waiting("offers", "Asking the store for offers…")
	#region offers
	var ret: Dictionary = await track(EOS.Ecom.EcomInterface.query_offers(EOS.Ecom.QueryOffersOptions.new()), "query_offers").completed
	var offers: Array[Dictionary] = []
	if EOS.is_success(ret):
		for i in EOS.Ecom.EcomInterface.get_offer_count(EOS.Ecom.GetOfferCountOptions.new()):
			var copy_opts := EOS.Ecom.CopyOfferByIndexOptions.new()
			copy_opts.offer_index = i
			var copy_ret := EOS.Ecom.EcomInterface.copy_offer_by_index(copy_opts)
			if EOS.is_success(copy_ret):
				offers.append(copy_ret.offer)
	#endregion
	if not ok(ret):
		failed("offers", _query_error("query_offers", ret))
		skip("checkout", "Skipped: no offers loaded.")
		return
	_offers = offers
	_offer_pick.clear()
	for offer in _offers:
		_offer_pick.add_item(offer.title_text)
	if _offers.is_empty():
		done("offers", "No offers for this product, so there is nothing to buy.")
		skip("checkout", "Skipped: the product has no offers.")
	else:
		_offer_pick.select(0)
		if step("checkout").state == StepRow.State.SKIPPED:
			step("checkout").set_state(StepRow.State.TODO)
		done("offers", "Found %d offer%s." % [_offers.size(), "" if _offers.size() == 1 else "s"])


func _checkout() -> void:
	if _offers.is_empty():
		failed("checkout", "Load the offers first.")
		return
	var offer_id: String = _offers[_offer_pick.selected].id
	waiting("checkout", "Finish or close the purchase in the Epic overlay…")
	#region checkout
	var opts := EOS.Ecom.CheckoutOptions.new()
	opts.entries = [{offer_id = offer_id}]
	var ret: Dictionary = await track(EOS.Ecom.EcomInterface.checkout(opts), "checkout").completed
	#endregion
	if ok(ret):
		done("checkout", "Purchase finished. Transaction %s." % short_id(ret.get("transaction_id", "")))
	elif ret.get("result_code") == EOS.Result.Canceled:
		failed("checkout", "The purchase was closed before it finished.")
	else:
		failed("checkout", "checkout failed: %s. It needs the Epic overlay (Windows with the Epic Games Launcher)." % result_text(ret))


func _query_entitlements() -> void:
	waiting("entitlements", "Loading entitlements…")
	#region entitlements
	var opts := EOS.Ecom.QueryEntitlementsOptions.new()
	opts.include_redeemed = true
	var ret: Dictionary = await track(EOS.Ecom.EcomInterface.query_entitlements(opts), "query_entitlements").completed
	var entitlements: Array[Dictionary] = []
	if EOS.is_success(ret):
		for i in EOS.Ecom.EcomInterface.get_entitlements_count(EOS.Ecom.GetEntitlementsCountOptions.new()):
			var copy_opts := EOS.Ecom.CopyEntitlementByIndexOptions.new()
			copy_opts.entitlement_index = i
			var copy_ret := EOS.Ecom.EcomInterface.copy_entitlement_by_index(copy_opts)
			if EOS.is_success(copy_ret):
				entitlements.append(copy_ret.entitlement)
	#endregion
	if not ok(ret):
		failed("entitlements", _query_error("query_entitlements", ret))
		return
	_entitlements = entitlements
	_entitlement_table.clear()
	for e in _entitlements:
		_entitlement_table.add_row([e.entitlement_name, "Yes" if e.redeemed else "No"])
	done("entitlements", "This account owns %d entitlement%s." % [_entitlements.size(), "" if _entitlements.size() == 1 else "s"])
	if _unredeemed().is_empty():
		skip("redeem", "Nothing to redeem: every entitlement is already redeemed, or there are none.")


func _query_error(operation: String, ret: Dictionary) -> String:
	var message := "%s failed: %s." % [operation, result_text(ret)]
	if not HAuth.has_epic_account():
		return message + " " + NO_ACCOUNT_HINT
	if ret.get("result_code") in [EOS.Result.AccessDenied, EOS.Result.NotConfigured]:
		return message + " " + STORE_SETUP_HINT
	return message


func _redeem() -> void:
	var ids := _unredeemed()
	if ids.is_empty():
		skip("redeem", "Nothing to redeem.")
		return
	waiting("redeem", "Redeeming %d entitlement%s…" % [ids.size(), "" if ids.size() == 1 else "s"])
	#region redeem
	var opts := EOS.Ecom.RedeemEntitlementsOptions.new()
	opts.entitlement_ids = ids
	var ret: Dictionary = await track(EOS.Ecom.EcomInterface.redeem_entitlements(opts), "redeem_entitlements").completed
	#endregion
	if ok(ret):
		done("redeem", "Redeemed %d, already redeemed %d, invalid %d." % [ret.get("redeemed_entitlement_ids_count", 0), ret.get("previously_redeemed_entitlement_ids_count", 0), ret.get("invalid_entitlement_ids_count", 0)])
	else:
		failed("redeem", ret)


func _unredeemed() -> Array:
	var ids := []
	for e in _entitlements:
		if not e.redeemed:
			ids.append(e.entitlement_id)
	return ids
