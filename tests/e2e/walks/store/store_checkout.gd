extends "../../walk.gd"

const TITLE: String = "Buy and redeem: an Epic account loads the offers and its entitlements without buying or redeeming, and the page skips what the product lacks"
const MISSION: String = "store_checkout"
const PLAYERS: Dictionary = {"player": "epic"}
const COVERS: Array = ["EOS.Ecom.EcomInterface.query_offers", "EOS.Ecom.EcomInterface.query_entitlements", "EOS.Ecom.EcomInterface.copy_entitlement_by_index"]


func player() -> void:
	when("the player opens Buy and redeem and presses Query offers")
	if not await open_mission(MISSION) or not await press("offers", "Query offers"):
		return
	var queried: int = await settled("offers", 60.0)
	if queried < 0:
		return
	var picker: OptionButton = control("offers", "Offer to buy")
	if queried == STEP_FAILED:
		then_step_says("the offers step points to the store setup in the Developer Portal", "offers", "Developer Portal")
		then_step_says("it says to check the client policy", "offers", "client policy allows Ecom")
		then("it does not promise access to entitlements", "can still read entitlements" not in step_detail("offers"))
		then_equal("the checkout step is skipped", step_state("checkout"), STEP_SKIPPED)
	elif picker.item_count == 0:
		then_step_says("the step says there is nothing to buy", "offers", "No offers for this product")
		then_equal("the checkout step is skipped", step_state("checkout"), STEP_SKIPPED)
		then_step_says("it says why", "checkout", "the product has no offers")
	else:
		then_step_says("the step counts the offers", "offers", "Found ")
		then_equal("the checkout step is open, and the walk leaves it alone: a purchase is confirmed by a person in the overlay", step_state("checkout"), STEP_ACTIVE)
		return

	when("the player presses Query entitlements")
	if not await press("entitlements", "Query entitlements"):
		return
	var owned: int = await settled("entitlements", 60.0)
	if owned < 0:
		return
	if owned == STEP_FAILED and ("AccessDenied" in step_detail("entitlements") or "NotConfigured" in step_detail("entitlements")):
		then_step_says("the entitlements step points to the store setup in the Developer Portal", "entitlements", "Developer Portal")
		then_step_says("it says to check the client policy", "entitlements", "client policy allows Ecom")
		return
	await then_step_done("the step counts what the account owns", "entitlements", 5.0)
	then_step_says("it says how many entitlements", "entitlements", "This account owns ")
	if step_state("redeem") == STEP_SKIPPED:
		then_step_says("the redeem step is skipped, since nothing is left to redeem", "redeem", "Nothing to redeem")
		await then_complete()
	else:
		then_equal("the redeem step is open, and the walk leaves it alone: redeeming changes the account for good", step_state("redeem"), STEP_ACTIVE)
