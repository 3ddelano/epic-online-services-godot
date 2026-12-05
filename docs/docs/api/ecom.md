---
title: Ecom
---

# Ecom

GDScript: `EOS.Ecom`. C#: `EOSG.Ecom`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HEcom](../heos/hecom.md). Guide: [Store and ownership](../topics/store.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### CheckoutOrientation

SDK: [EOS_ECheckoutOrientation](https://dev.epicgames.com/docs/api-ref/enums/eos-e-checkout-orientation)

| Name | Value |
| --- | --- |
| `Default` | 0 |
| `Portrait` | 1 |
| `Landscape` | 2 |

### EcomItemType

SDK: [EOS_EEcomItemType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-ecom-item-type)

| Name | Value |
| --- | --- |
| `Durable` | 0 |
| `Consumable` | 1 |
| `Other` | 2 |

### OwnershipStatus

SDK: [EOS_EOwnershipStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-ownership-status)

| Name | Value |
| --- | --- |
| `NotOwned` | 0 |
| `Owned` | 1 |

### RedeemEntitlementsResultListType

SDK: [EOS_ERedeemEntitlementsResultListType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-redeem-entitlements-result-list-type)

| Name | Value |
| --- | --- |
| `Redeemed` | 0 |
| `PreviouslyRedeemed` | 1 |
| `Invalid` | 2 |

## Functions

### checkout

```gdscript
EOS.Ecom.EcomInterface.checkout(options: CheckoutOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.Checkout` returns `Request<CheckoutResult>`.

SDK: [EOS_Ecom_Checkout](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-checkout)

Options: `CheckoutOptions` ([EOS_Ecom_CheckoutOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-checkout-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `override_catalog_namespace` | String | optional |
| `preferred_orientation` | [CheckoutOrientation](#checkoutorientation) |  |
| `entries` | [Array of Dictionary (EOS_Ecom_CheckoutEntry)](#eos_ecom_checkoutentry) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `transaction_id` | String |
| `ctc_token` | String |
| `ctc_token_type` | String |
| `catalog_region` | String |

### copy_all_entitlements

```gdscript
EOS.Ecom.EcomInterface.copy_all_entitlements(options: CopyAllEntitlementsOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllEntitlements` returns `Entitlement[]`.

SDK: [EOS_Ecom_CopyEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-entitlement-by-index)

Calls `get_entitlements_count`, then `copy_entitlement_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllEntitlementsOptions` ([EOS_Ecom_CopyEntitlementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-entitlement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_all_item_image_info

```gdscript
EOS.Ecom.EcomInterface.copy_all_item_image_info(options: CopyAllItemImageInfoOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllItemImageInfo` returns `KeyImageInfo[]`.

SDK: [EOS_Ecom_CopyItemImageInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-item-image-info-by-index)

Calls `get_item_image_info_count`, then `copy_item_image_info_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_KeyImageInfo)](#eos_ecom_keyimageinfo). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllItemImageInfoOptions` ([EOS_Ecom_CopyItemImageInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-item-image-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |

### copy_all_item_releases

```gdscript
EOS.Ecom.EcomInterface.copy_all_item_releases(options: CopyAllItemReleasesOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllItemReleases` returns `CatalogRelease[]`.

SDK: [EOS_Ecom_CopyItemReleaseByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-item-release-by-index)

Calls `get_item_release_count`, then `copy_item_release_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_CatalogRelease)](#eos_ecom_catalogrelease). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllItemReleasesOptions` ([EOS_Ecom_CopyItemReleaseByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-item-release-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |

### copy_all_last_redeem_entitlements_results

```gdscript
EOS.Ecom.EcomInterface.copy_all_last_redeem_entitlements_results(options: CopyAllLastRedeemEntitlementsResultsOptions) -> PackedStringArray
```

C#: `Ecom.EcomInterface.CopyAllLastRedeemEntitlementsResults` returns `string[]`.

SDK: [EOS_Ecom_CopyLastRedeemEntitlementsResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-last-redeem-entitlements-result-by-index)

Calls `get_last_redeem_entitlements_result_count`, then `copy_last_redeem_entitlements_result_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `CopyAllLastRedeemEntitlementsResultsOptions` ([EOS_Ecom_CopyLastRedeemEntitlementsResultByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-last-redeem-entitlements-result-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `result_type` | [RedeemEntitlementsResultListType](#redeementitlementsresultlisttype) |  |

### copy_all_last_redeemed_entitlements

```gdscript
EOS.Ecom.EcomInterface.copy_all_last_redeemed_entitlements(options: CopyAllLastRedeemedEntitlementsOptions) -> PackedStringArray
```

C#: `Ecom.EcomInterface.CopyAllLastRedeemedEntitlements` returns `string[]`.

SDK: [EOS_Ecom_CopyLastRedeemedEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-last-redeemed-entitlement-by-index)

Calls `get_last_redeemed_entitlements_count`, then `copy_last_redeemed_entitlement_by_index` for each index, and returns every item, each a String. An item the SDK fails to copy is left out with a warning.

Options: `CopyAllLastRedeemedEntitlementsOptions` ([EOS_Ecom_CopyLastRedeemedEntitlementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-last-redeemed-entitlement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_all_offer_image_info

```gdscript
EOS.Ecom.EcomInterface.copy_all_offer_image_info(options: CopyAllOfferImageInfoOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllOfferImageInfo` returns `KeyImageInfo[]`.

SDK: [EOS_Ecom_CopyOfferImageInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-image-info-by-index)

Calls `get_offer_image_info_count`, then `copy_offer_image_info_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_KeyImageInfo)](#eos_ecom_keyimageinfo). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllOfferImageInfoOptions` ([EOS_Ecom_CopyOfferImageInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-image-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |

### copy_all_offer_items

```gdscript
EOS.Ecom.EcomInterface.copy_all_offer_items(options: CopyAllOfferItemsOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllOfferItems` returns `CatalogItem[]`.

SDK: [EOS_Ecom_CopyOfferItemByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-item-by-index)

Calls `get_offer_item_count`, then `copy_offer_item_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_CatalogItem)](#eos_ecom_catalogitem). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllOfferItemsOptions` ([EOS_Ecom_CopyOfferItemByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-item-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |

### copy_all_offers

```gdscript
EOS.Ecom.EcomInterface.copy_all_offers(options: CopyAllOffersOptions) -> Array[Dictionary]
```

C#: `Ecom.EcomInterface.CopyAllOffers` returns `CatalogOffer[]`.

SDK: [EOS_Ecom_CopyOfferByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-by-index)

Calls `get_offer_count`, then `copy_offer_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_CatalogOffer)](#eos_ecom_catalogoffer). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllOffersOptions` ([EOS_Ecom_CopyOfferByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_all_transactions

```gdscript
EOS.Ecom.EcomInterface.copy_all_transactions(options: CopyAllTransactionsOptions) -> Array[EOSGTransaction]
```

C#: `Ecom.EcomInterface.CopyAllTransactions` returns `Transaction[]`.

SDK: [EOS_Ecom_CopyTransactionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-transaction-by-index)

Calls `get_transaction_count`, then `copy_transaction_by_index` for each index, and returns every item, each a [EOSGTransaction](#eosgtransaction). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllTransactionsOptions` ([EOS_Ecom_CopyTransactionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-transaction-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_entitlement_by_id

```gdscript
EOS.Ecom.EcomInterface.copy_entitlement_by_id(options: CopyEntitlementByIdOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyEntitlementById` returns `CopyEntitlementByIdResult`.

SDK: [EOS_Ecom_CopyEntitlementById](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-entitlement-by-id)

Options: `CopyEntitlementByIdOptions` ([EOS_Ecom_CopyEntitlementByIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-entitlement-by-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `entitlement` | [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement) |

### copy_entitlement_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_entitlement_by_index(options: CopyEntitlementByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyEntitlementByIndex` returns `CopyEntitlementByIndexResult`.

SDK: [EOS_Ecom_CopyEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-entitlement-by-index)

Options: `CopyEntitlementByIndexOptions` ([EOS_Ecom_CopyEntitlementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-entitlement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `entitlement` | [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement) |

### copy_entitlement_by_name_and_index

```gdscript
EOS.Ecom.EcomInterface.copy_entitlement_by_name_and_index(options: CopyEntitlementByNameAndIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyEntitlementByNameAndIndex` returns `CopyEntitlementByNameAndIndexResult`.

SDK: [EOS_Ecom_CopyEntitlementByNameAndIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-entitlement-by-name-and-index)

Options: `CopyEntitlementByNameAndIndexOptions` ([EOS_Ecom_CopyEntitlementByNameAndIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-entitlement-by-name-and-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_name` | String |  |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `entitlement` | [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement) |

### copy_item_by_id

```gdscript
EOS.Ecom.EcomInterface.copy_item_by_id(options: CopyItemByIdOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyItemById` returns `CopyItemByIdResult`.

SDK: [EOS_Ecom_CopyItemById](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-item-by-id)

Options: `CopyItemByIdOptions` ([EOS_Ecom_CopyItemByIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-item-by-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `item` | [Dictionary (EOS_Ecom_CatalogItem)](#eos_ecom_catalogitem) |

### copy_item_image_info_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_item_image_info_by_index(options: CopyItemImageInfoByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyItemImageInfoByIndex` returns `CopyItemImageInfoByIndexResult`.

SDK: [EOS_Ecom_CopyItemImageInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-item-image-info-by-index)

Options: `CopyItemImageInfoByIndexOptions` ([EOS_Ecom_CopyItemImageInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-item-image-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |
| `image_info_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `image_info` | [Dictionary (EOS_Ecom_KeyImageInfo)](#eos_ecom_keyimageinfo) |

### copy_item_release_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_item_release_by_index(options: CopyItemReleaseByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyItemReleaseByIndex` returns `CopyItemReleaseByIndexResult`.

SDK: [EOS_Ecom_CopyItemReleaseByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-item-release-by-index)

Options: `CopyItemReleaseByIndexOptions` ([EOS_Ecom_CopyItemReleaseByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-item-release-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |
| `release_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `release` | [Dictionary (EOS_Ecom_CatalogRelease)](#eos_ecom_catalogrelease) |

### copy_last_redeem_entitlements_result_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_last_redeem_entitlements_result_by_index(options: CopyLastRedeemEntitlementsResultByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyLastRedeemEntitlementsResultByIndex` returns `CopyLastRedeemEntitlementsResultByIndexResult`.

SDK: [EOS_Ecom_CopyLastRedeemEntitlementsResultByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-last-redeem-entitlements-result-by-index)

Options: `CopyLastRedeemEntitlementsResultByIndexOptions` ([EOS_Ecom_CopyLastRedeemEntitlementsResultByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-last-redeem-entitlements-result-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_index` | int |  |
| `result_type` | [RedeemEntitlementsResultListType](#redeementitlementsresultlisttype) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `entitlement_id` | String |

### copy_last_redeemed_entitlement_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_last_redeemed_entitlement_by_index(options: CopyLastRedeemedEntitlementByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyLastRedeemedEntitlementByIndex` returns `CopyLastRedeemedEntitlementByIndexResult`.

SDK: [EOS_Ecom_CopyLastRedeemedEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-last-redeemed-entitlement-by-index)

Options: `CopyLastRedeemedEntitlementByIndexOptions` ([EOS_Ecom_CopyLastRedeemedEntitlementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-last-redeemed-entitlement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `redeemed_entitlement_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `redeemed_entitlement_id` | String |

### copy_offer_by_id

```gdscript
EOS.Ecom.EcomInterface.copy_offer_by_id(options: CopyOfferByIdOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyOfferById` returns `CopyOfferByIdResult`.

SDK: [EOS_Ecom_CopyOfferById](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-by-id)

Options: `CopyOfferByIdOptions` ([EOS_Ecom_CopyOfferByIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-by-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `offer` | [Dictionary (EOS_Ecom_CatalogOffer)](#eos_ecom_catalogoffer) |

### copy_offer_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_offer_by_index(options: CopyOfferByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyOfferByIndex` returns `CopyOfferByIndexResult`.

SDK: [EOS_Ecom_CopyOfferByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-by-index)

Options: `CopyOfferByIndexOptions` ([EOS_Ecom_CopyOfferByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `offer` | [Dictionary (EOS_Ecom_CatalogOffer)](#eos_ecom_catalogoffer) |

### copy_offer_image_info_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_offer_image_info_by_index(options: CopyOfferImageInfoByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyOfferImageInfoByIndex` returns `CopyOfferImageInfoByIndexResult`.

SDK: [EOS_Ecom_CopyOfferImageInfoByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-image-info-by-index)

Options: `CopyOfferImageInfoByIndexOptions` ([EOS_Ecom_CopyOfferImageInfoByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-image-info-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |
| `image_info_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `image_info` | [Dictionary (EOS_Ecom_KeyImageInfo)](#eos_ecom_keyimageinfo) |

### copy_offer_item_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_offer_item_by_index(options: CopyOfferItemByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyOfferItemByIndex` returns `CopyOfferItemByIndexResult`.

SDK: [EOS_Ecom_CopyOfferItemByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-offer-item-by-index)

Options: `CopyOfferItemByIndexOptions` ([EOS_Ecom_CopyOfferItemByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-offer-item-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |
| `item_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `item` | [Dictionary (EOS_Ecom_CatalogItem)](#eos_ecom_catalogitem) |

### copy_transaction_by_id

```gdscript
EOS.Ecom.EcomInterface.copy_transaction_by_id(options: CopyTransactionByIdOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyTransactionById` returns `CopyTransactionByIdResult`.

SDK: [EOS_Ecom_CopyTransactionById](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-transaction-by-id)

Options: `CopyTransactionByIdOptions` ([EOS_Ecom_CopyTransactionByIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-transaction-by-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `transaction_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `transaction` | [EOSGTransaction](#eosgtransaction) |

### copy_transaction_by_index

```gdscript
EOS.Ecom.EcomInterface.copy_transaction_by_index(options: CopyTransactionByIndexOptions) -> Dictionary
```

C#: `Ecom.EcomInterface.CopyTransactionByIndex` returns `CopyTransactionByIndexResult`.

SDK: [EOS_Ecom_CopyTransactionByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-copy-transaction-by-index)

Options: `CopyTransactionByIndexOptions` ([EOS_Ecom_CopyTransactionByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-copy-transaction-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `transaction_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `transaction` | [EOSGTransaction](#eosgtransaction) |

### get_entitlements_by_name_count

```gdscript
EOS.Ecom.EcomInterface.get_entitlements_by_name_count(options: GetEntitlementsByNameCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetEntitlementsByNameCount` returns `long`.

SDK: [EOS_Ecom_GetEntitlementsByNameCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-entitlements-by-name-count)

Options: `GetEntitlementsByNameCountOptions` ([EOS_Ecom_GetEntitlementsByNameCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-entitlements-by-name-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_name` | String |  |

### get_entitlements_count

```gdscript
EOS.Ecom.EcomInterface.get_entitlements_count(options: GetEntitlementsCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetEntitlementsCount` returns `long`.

SDK: [EOS_Ecom_GetEntitlementsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-entitlements-count)

Options: `GetEntitlementsCountOptions` ([EOS_Ecom_GetEntitlementsCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-entitlements-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_item_image_info_count

```gdscript
EOS.Ecom.EcomInterface.get_item_image_info_count(options: GetItemImageInfoCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetItemImageInfoCount` returns `long`.

SDK: [EOS_Ecom_GetItemImageInfoCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-item-image-info-count)

Options: `GetItemImageInfoCountOptions` ([EOS_Ecom_GetItemImageInfoCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-item-image-info-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |

### get_item_release_count

```gdscript
EOS.Ecom.EcomInterface.get_item_release_count(options: GetItemReleaseCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetItemReleaseCount` returns `long`.

SDK: [EOS_Ecom_GetItemReleaseCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-item-release-count)

Options: `GetItemReleaseCountOptions` ([EOS_Ecom_GetItemReleaseCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-item-release-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `item_id` | String |  |

### get_last_redeem_entitlements_result_count

```gdscript
EOS.Ecom.EcomInterface.get_last_redeem_entitlements_result_count(options: GetLastRedeemEntitlementsResultCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetLastRedeemEntitlementsResultCount` returns `long`.

SDK: [EOS_Ecom_GetLastRedeemEntitlementsResultCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-last-redeem-entitlements-result-count)

Options: `GetLastRedeemEntitlementsResultCountOptions` ([EOS_Ecom_GetLastRedeemEntitlementsResultCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-last-redeem-entitlements-result-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `result_type` | [RedeemEntitlementsResultListType](#redeementitlementsresultlisttype) |  |

### get_last_redeemed_entitlements_count

```gdscript
EOS.Ecom.EcomInterface.get_last_redeemed_entitlements_count(options: GetLastRedeemedEntitlementsCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetLastRedeemedEntitlementsCount` returns `long`.

SDK: [EOS_Ecom_GetLastRedeemedEntitlementsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-last-redeemed-entitlements-count)

Options: `GetLastRedeemedEntitlementsCountOptions` ([EOS_Ecom_GetLastRedeemedEntitlementsCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-last-redeemed-entitlements-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_offer_count

```gdscript
EOS.Ecom.EcomInterface.get_offer_count(options: GetOfferCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetOfferCount` returns `long`.

SDK: [EOS_Ecom_GetOfferCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-offer-count)

Options: `GetOfferCountOptions` ([EOS_Ecom_GetOfferCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-offer-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### get_offer_image_info_count

```gdscript
EOS.Ecom.EcomInterface.get_offer_image_info_count(options: GetOfferImageInfoCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetOfferImageInfoCount` returns `long`.

SDK: [EOS_Ecom_GetOfferImageInfoCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-offer-image-info-count)

Options: `GetOfferImageInfoCountOptions` ([EOS_Ecom_GetOfferImageInfoCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-offer-image-info-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |

### get_offer_item_count

```gdscript
EOS.Ecom.EcomInterface.get_offer_item_count(options: GetOfferItemCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetOfferItemCount` returns `long`.

SDK: [EOS_Ecom_GetOfferItemCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-offer-item-count)

Options: `GetOfferItemCountOptions` ([EOS_Ecom_GetOfferItemCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-offer-item-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `offer_id` | String |  |

### get_transaction_count

```gdscript
EOS.Ecom.EcomInterface.get_transaction_count(options: GetTransactionCountOptions) -> int
```

C#: `Ecom.EcomInterface.GetTransactionCount` returns `long`.

SDK: [EOS_Ecom_GetTransactionCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-get-transaction-count)

Options: `GetTransactionCountOptions` ([EOS_Ecom_GetTransactionCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-get-transaction-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### query_entitlement_token

```gdscript
EOS.Ecom.EcomInterface.query_entitlement_token(options: QueryEntitlementTokenOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryEntitlementToken` returns `Request<QueryEntitlementTokenResult>`.

SDK: [EOS_Ecom_QueryEntitlementToken](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-entitlement-token)

Options: `QueryEntitlementTokenOptions` ([EOS_Ecom_QueryEntitlementTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-entitlement-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_names` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `entitlement_token` | String |

### query_entitlements

```gdscript
EOS.Ecom.EcomInterface.query_entitlements(options: QueryEntitlementsOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryEntitlements` returns `Request<QueryEntitlementsResult>`.

SDK: [EOS_Ecom_QueryEntitlements](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-entitlements)

Options: `QueryEntitlementsOptions` ([EOS_Ecom_QueryEntitlementsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-entitlements-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `include_redeemed` | bool |  |
| `override_catalog_namespace` | String | optional |
| `entitlement_names` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_offers

```gdscript
EOS.Ecom.EcomInterface.query_offers(options: QueryOffersOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryOffers` returns `Request<QueryOffersResult>`.

SDK: [EOS_Ecom_QueryOffers](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-offers)

Options: `QueryOffersOptions` ([EOS_Ecom_QueryOffersOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-offers-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `override_catalog_namespace` | String | optional |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_ownership

```gdscript
EOS.Ecom.EcomInterface.query_ownership(options: QueryOwnershipOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryOwnership` returns `Request<QueryOwnershipResult>`.

SDK: [EOS_Ecom_QueryOwnership](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-ownership)

Options: `QueryOwnershipOptions` ([EOS_Ecom_QueryOwnershipOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-ownership-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `catalog_namespace` | String | optional |
| `catalog_item_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `item_ownership` | Array of Dictionary with `id` (String), `ownership_status` ([OwnershipStatus](#ownershipstatus)) |

### query_ownership_by_sandbox_ids

```gdscript
EOS.Ecom.EcomInterface.query_ownership_by_sandbox_ids(options: QueryOwnershipBySandboxIdsOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryOwnershipBySandboxIds` returns `Request<QueryOwnershipBySandboxIdsResult>`.

SDK: [EOS_Ecom_QueryOwnershipBySandboxIds](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-ownership-by-sandbox-ids)

Options: `QueryOwnershipBySandboxIdsOptions` ([EOS_Ecom_QueryOwnershipBySandboxIdsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-ownership-by-sandbox-ids-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `sandbox_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `sandbox_id_item_ownerships` | Array of Dictionary with `sandbox_id` (String), `owned_catalog_item_ids` (Array of String) |

### query_ownership_token

```gdscript
EOS.Ecom.EcomInterface.query_ownership_token(options: QueryOwnershipTokenOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.QueryOwnershipToken` returns `Request<QueryOwnershipTokenResult>`.

SDK: [EOS_Ecom_QueryOwnershipToken](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-query-ownership-token)

Options: `QueryOwnershipTokenOptions` ([EOS_Ecom_QueryOwnershipTokenOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-query-ownership-token-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `catalog_namespace` | String | optional |
| `catalog_item_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `ownership_token` | String |

### redeem_entitlements

```gdscript
EOS.Ecom.EcomInterface.redeem_entitlements(options: RedeemEntitlementsOptions) -> EOSGRequest
```

C#: `Ecom.EcomInterface.RedeemEntitlements` returns `Request<RedeemEntitlementsResult>`.

SDK: [EOS_Ecom_RedeemEntitlements](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-redeem-entitlements)

Options: `RedeemEntitlementsOptions` ([EOS_Ecom_RedeemEntitlementsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-redeem-entitlements-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `entitlement_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `redeemed_entitlement_ids_count` | int |
| `previously_redeemed_entitlement_ids_count` | int |
| `invalid_entitlement_ids_count` | int |

## EOSGTransaction

C#: `Transaction`. Released with [EOS_Ecom_Transaction_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-transaction-release).

### EOSGTransaction.copy_all_entitlements

```gdscript
copy_all_entitlements(options: EOS.Ecom.TransactionCopyAllEntitlementsOptions = null) -> Array[Dictionary]
```

C#: `Transaction.CopyAllEntitlements` returns `Entitlement[]`.

SDK: [EOS_Ecom_Transaction_CopyEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-transaction-copy-entitlement-by-index)

Calls `EOSGTransaction.get_entitlements_count`, then `EOSGTransaction.copy_entitlement_by_index` for each index, and returns every item, each a [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement). An item the SDK fails to copy is left out with a warning.

### EOSGTransaction.copy_entitlement_by_index

```gdscript
copy_entitlement_by_index(options: EOS.Ecom.TransactionCopyEntitlementByIndexOptions) -> Dictionary
```

C#: `Transaction.CopyEntitlementByIndex` returns `TransactionCopyEntitlementByIndexResult`.

SDK: [EOS_Ecom_Transaction_CopyEntitlementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-transaction-copy-entitlement-by-index)

Options: `TransactionCopyEntitlementByIndexOptions` ([EOS_Ecom_Transaction_CopyEntitlementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-transaction-copy-entitlement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `entitlement_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `entitlement` | [Dictionary (EOS_Ecom_Entitlement)](#eos_ecom_entitlement) |

### EOSGTransaction.get_entitlements_count

```gdscript
get_entitlements_count(options: EOS.Ecom.TransactionGetEntitlementsCountOptions = null) -> int
```

C#: `Transaction.GetEntitlementsCount` returns `long`.

SDK: [EOS_Ecom_Transaction_GetEntitlementsCount](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-transaction-get-entitlements-count)

### EOSGTransaction.get_transaction_id

```gdscript
get_transaction_id() -> String
```

C#: `Transaction.GetTransactionId` returns `string`.

SDK: [EOS_Ecom_Transaction_GetTransactionId](https://dev.epicgames.com/docs/api-ref/functions/eos-ecom-transaction-get-transaction-id)

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Ecom_CatalogItem

SDK: [EOS_Ecom_CatalogItem](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-catalog-item)

| Key | Type |
| --- | --- |
| `catalog_namespace` | String |
| `id` | String |
| `entitlement_name` | String |
| `title_text` | String |
| `description_text` | String |
| `long_description_text` | String |
| `technical_details_text` | String |
| `developer_text` | String |
| `item_type` | [EcomItemType](#ecomitemtype) |
| `entitlement_end_timestamp` | int |

### EOS_Ecom_CatalogOffer

SDK: [EOS_Ecom_CatalogOffer](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-catalog-offer)

| Key | Type |
| --- | --- |
| `server_index` | int |
| `catalog_namespace` | String |
| `id` | String |
| `title_text` | String |
| `description_text` | String |
| `long_description_text` | String |
| `currency_code` | String |
| `price_result` | Result |
| `discount_percentage` | int |
| `expiration_timestamp` | int |
| `purchase_limit` | int |
| `available_for_purchase` | bool |
| `original_price64` | int |
| `current_price64` | int |
| `decimal_point` | int |
| `release_date_timestamp` | int |
| `effective_date_timestamp` | int |

### EOS_Ecom_CatalogRelease

SDK: [EOS_Ecom_CatalogRelease](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-catalog-release)

| Key | Type |
| --- | --- |
| `release_note` | String |
| `compatible_app_ids` | Array of String |
| `compatible_platforms` | Array of String |

### EOS_Ecom_CheckoutEntry

SDK: [EOS_Ecom_CheckoutEntry](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-checkout-entry)

| Key | Type |
| --- | --- |
| `offer_id` | String |

### EOS_Ecom_Entitlement

SDK: [EOS_Ecom_Entitlement](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-entitlement)

| Key | Type |
| --- | --- |
| `entitlement_name` | String |
| `entitlement_id` | String |
| `catalog_item_id` | String |
| `server_index` | int |
| `redeemed` | bool |
| `end_timestamp` | int |

### EOS_Ecom_KeyImageInfo

SDK: [EOS_Ecom_KeyImageInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-ecom-key-image-info)

| Key | Type |
| --- | --- |
| `type` | String |
| `url` | String |
| `width` | int |
| `height` | int |
