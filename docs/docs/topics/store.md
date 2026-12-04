# Store and ownership

The `HEcom` autoload checks what the local player owns in the Epic Games Store, reads and redeems their entitlements, and opens the checkout. Ecom is part of Epic Account Services, so the player must log in with an Epic account (`HAuth.login_account_portal_async()`, `HAuth.login_devtool_async()`, ...). With an anonymous or device id login, `HAuth.has_epic_account()` is `false` and every call fails with `EOS.Result.InvalidUser`. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists the features that need an Epic account.

## Quick start

```gdscript
if await HEcom.owns_item_async("<catalog item id>"):
	unlock_soundtrack()

var entitlements := await HEcom.get_entitlements_async()
for entitlement in entitlements:
	print(entitlement.entitlement_name)

if await HEcom.checkout_async(["<offer id>"]):
	var coins := await HEcom.get_entitlements_async(false, ["coin_pack"])
	var ids: Array[String] = []
	for entitlement in coins:
		ids.append(entitlement.entitlement_id)
	if await HEcom.redeem_entitlements_async(ids):
		add_coins(100 * ids.size())
```

## Ownership, entitlements and checkout

- `owns_item_async(item_id)` returns whether the player owns one catalog item; `owns_async(item_ids)` checks several at once and returns the owned ids. Item ids come from the Developer Portal.
- `get_entitlements_async(include_redeemed, entitlement_names)` returns `HEntitlement` objects (id, name, catalog item id, redeemed, end timestamp). By default it leaves out redeemed entitlements and returns every name.
- `redeem_entitlements_async(entitlement_ids)` marks consumable entitlements as used, so the game grants them once.
- `checkout_async(offer_ids)` opens the purchase in the Epic overlay and returns `true` when it finished. It needs the overlay, so it works on Windows with the Epic Games Launcher; elsewhere it fails with `EOS.Result.NotConfigured`. When the player closes the purchase, `last_result` is `EOS.Result.Canceled`.

## When a call fails

A failed call returns `false` or an empty array, `HEcom.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HEcom.checkout_async"`). `owns_item_async` also returns `false` for an item the player doesn't own, so check `last_result` to tell the two apart.

## Reference

- [HEcom](../heos/hecom.md) and [HEntitlement](../heos/hentitlement.md)
- The [Ecom](../api/ecom.md) interface of the low-level API
