extends "../../walk.gd"

const TITLE: String = "Browse the store: an Epic account queries the offers and looks inside one, or the page says the product has none"
const MISSION: String = "store_catalog"
const PLAYERS: Dictionary = {"player": "epic"}
const COVERS: Array = ["EOS.Ecom.EcomInterface.query_offers", "EOS.Ecom.EcomInterface.copy_offer_by_index", "EOS.Ecom.EcomInterface.copy_offer_item_by_index"]


func player() -> void:
	when("the player opens Browse the store")
	if not await open_mission(MISSION):
		return
	then("a banner says the store needs offers and an Epic account", "The store needs offers set up for your product" in banner_text(), banner_text())
	await then_step_done("the account step is done without a click, since the player has an Epic account", "account", 5.0)

	when("the player presses Query offers")
	if not await press("offers", "Query offers"):
		return
	var queried: int = await settled("offers", 60.0)
	if queried < 0:
		return
	if queried == STEP_FAILED:
		then_step_says("the step says the query failed and that offers are set up in the Developer Portal", "offers", "Offers need to be set up for this product in the Developer Portal")
		return
	if table_rows("offers") == 0:
		then_step_says("the step says the call worked, but the product has no offers", "offers", "this product has no offers")
		await then_step_skipped("the step that looks inside an offer is skipped", "items", 5.0)
		await then_complete()
		return
	var picker: OptionButton = control("items", "Offer")
	then("the table and the picker list the same offers", picker.item_count == table_rows("offers"), "%d rows, %d items" % [table_rows("offers"), picker.item_count])

	when("the player presses Show items for the first offer")
	if not await press("items", "Show items"):
		return
	await then_step_done("the step counts the items the offer grants", "items", 5.0)
	then_step_says("it says how many", "items", "This offer grants ")
	await then_complete()
