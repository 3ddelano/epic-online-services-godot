---
title: HEcom
sidebar_position: 13
description: "Autoload that lists the offers of the Epic Games Store, checks what the local user owns, reads and redeems their entitlements, and opens the checkout. Needs an Epic account login."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hecom.gd
---

# HEcom

Autoload, defined in `heos/hecom.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that lists the offers of the Epic Games Store, checks what the local user owns, reads and redeems their entitlements, and opens the checkout. Needs an Epic account login.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HEcom that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_offers_async {#get_offers_async}

```gdscript
func get_offers_async() -> Array[HOffer]
```

Returns the offers of the game in the Epic Games Store as [`HOffer`](./hoffer.md) objects, with their titles, prices, discounts and purchase limits, or an empty `Array` on failure. Pass an offer's [`HOffer.offer_id`](./hoffer.md#offer_id) to [`checkout_async()`](#checkout_async) to buy it.<br /> Ecom needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### owns_async {#owns_async}

```gdscript
func owns_async(item_ids: PackedStringArray) -> Array[String]
```

Returns the ids in `item_ids` that the local user owns, or an empty `Array` on failure. `item_ids` are catalog item ids from the Developer Portal.<br /> Ecom needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### owns_item_async {#owns_item_async}

```gdscript
func owns_item_async(item_id: String) -> bool
```

Returns `true` when the local user owns the catalog item `item_id`. Returns `false` when they don't or when the call failed; [`last_result`](#last_result) tells them apart.<br /> Ecom needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### get_entitlements_async {#get_entitlements_async}

```gdscript
func get_entitlements_async(include_redeemed: bool = false, entitlement_names: PackedStringArray = PackedStringArray()) -> Array[HEntitlement]
```

Returns the local user's entitlements as [`HEntitlement`](./hentitlement.md) objects, or an empty `Array` on failure.<br /> `include_redeemed` also returns the entitlements that were already redeemed. `entitlement_names` limits the result to those names; empty returns every entitlement.<br /> Ecom needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### redeem_entitlements_async {#redeem_entitlements_async}

```gdscript
func redeem_entitlements_async(entitlement_ids: PackedStringArray) -> bool
```

Redeems the entitlements with `entitlement_ids`, marking consumable ones as used so they are not granted twice. Returns `true` when it worked. Ids that were already redeemed or are invalid don't make it fail.<br /> Ecom needs a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`

### checkout_async {#checkout_async}

```gdscript
func checkout_async(offer_ids: PackedStringArray) -> bool
```

Opens the Epic overlay to buy the offers with `offer_ids`. Returns `true` when the purchase finished. When the player closes the purchase, it returns `false` and [`last_result`](#last_result) is `EOS.Result.Canceled`.<br /> Checkout needs the Epic overlay and a login with an Epic account ([`HAuth.has_epic_account()`](./hauth.md#has_epic_account)); without one it fails with `EOS.Result.InvalidUser`
