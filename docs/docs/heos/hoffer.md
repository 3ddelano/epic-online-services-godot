---
title: HOffer
sidebar_position: 27
description: "An offer in the Epic Games Store that the local user can buy, returned by HEcom.get_offers_async()"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hoffer.gd
---

# HOffer

Class, defined in `heos/hoffer.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HOffer`. Generated from the script's `##` comments.

Guide: [Store and ownership](../topics/store.md). Low-level API: [Ecom](../api/ecom.md).

An offer in the Epic Games Store that the local user can buy, returned by [`HEcom.get_offers_async()`](./hecom.md#get_offers_async)

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`offer_id`](#offer_id) |  |
| `String` | [`title`](#title) |  |
| `String` | [`description`](#description) |  |
| `String` | [`long_description`](#long_description) |  |
| `String` | [`currency_code`](#currency_code) |  |
| [`EOS.Result`](../api/enums.md#result) | [`price_result`](#price_result) | `EOS.Result.Success` |
| `int` | [`price`](#price) |  |
| `int` | [`original_price`](#original_price) |  |
| `int` | [`decimal_point`](#decimal_point) |  |
| `int` | [`discount_percentage`](#discount_percentage) |  |
| `int` | [`purchase_limit`](#purchase_limit) | `-1` |
| `bool` | [`available_for_purchase`](#available_for_purchase) |  |
| `int` | [`expiration_timestamp`](#expiration_timestamp) | `-1` |

## Methods

| Returns | Method |
| --- | --- |
| `float` | [`get_price`](#get_price)`()` |
| `float` | [`get_original_price`](#get_original_price)`()` |
| `String` | [`get_price_text`](#get_price_text)`()` |
| [`HOffer`](./hoffer.md) | [`from_offer`](#from_offer)`(offer: Dictionary)` static |

## Property descriptions

### offer_id {#offer_id}

```gdscript
var offer_id: String
```

C#: `HOffer.OfferId`

Id of the offer, passed to [`HEcom.checkout_async()`](./hecom.md#checkout_async)

### title {#title}

```gdscript
var title: String
```

C#: `HOffer.Title`

Title of the offer, in the user's language

### description {#description}

```gdscript
var description: String
```

C#: `HOffer.Description`

Short description of the offer

### long_description {#long_description}

```gdscript
var long_description: String
```

C#: `HOffer.LongDescription`

Long description of the offer

### currency_code {#currency_code}

```gdscript
var currency_code: String
```

C#: `HOffer.CurrencyCode`

Currency of [`price`](#price) and [`original_price`](#original_price), like `"USD"`

### price_result {#price_result}

```gdscript
var price_result: EOS.Result = EOS.Result.Success
```

C#: `HOffer.PriceResult`

Whether EOS could read the price. When it is not `EOS.Result.Success`, [`price`](#price), [`original_price`](#original_price) and [`discount_percentage`](#discount_percentage) are `0`

### price {#price}

```gdscript
var price: int
```

C#: `HOffer.Price`

Price to pay, with discounts, in the smallest unit of the currency: `499` with a [`decimal_point`](#decimal_point) of `2` is `4.99`. Use [`get_price()`](#get_price) for the amount

### original_price {#original_price}

```gdscript
var original_price: int
```

C#: `HOffer.OriginalPrice`

Price before discounts, in the smallest unit of the currency like [`price`](#price)

### decimal_point {#decimal_point}

```gdscript
var decimal_point: int
```

C#: `HOffer.DecimalPoint`

Number of digits of [`price`](#price) and [`original_price`](#original_price) after the decimal point

### discount_percentage {#discount_percentage}

```gdscript
var discount_percentage: int
```

C#: `HOffer.DiscountPercentage`

How much is taken off [`original_price`](#original_price), in percent: `0` when the offer is not discounted, `25` for 25% off

### purchase_limit {#purchase_limit}

```gdscript
var purchase_limit: int = -1
```

C#: `HOffer.PurchaseLimit`

How many times the user can buy the offer, or `-1` for no limit

### available_for_purchase {#available_for_purchase}

```gdscript
var available_for_purchase: bool
```

C#: `HOffer.AvailableForPurchase`

Whether the user can buy the offer now

### expiration_timestamp {#expiration_timestamp}

```gdscript
var expiration_timestamp: int = -1
```

C#: `HOffer.ExpirationTimestamp`

Unix timestamp when the offer expires, or `-1` when it never expires

## Method descriptions

### get_price {#get_price}

```gdscript
func get_price() -> float
```

C#: `HOffer.GetPrice`

Returns [`price`](#price) as an amount of the currency, like `4.99`

### get_original_price {#get_original_price}

```gdscript
func get_original_price() -> float
```

C#: `HOffer.GetOriginalPrice`

Returns [`original_price`](#original_price) as an amount of the currency

### get_price_text {#get_price_text}

```gdscript
func get_price_text() -> String
```

C#: `HOffer.GetPriceText`

Returns the price to show, like `"4.99 USD"`

### from_offer {#from_offer}

```gdscript
static func from_offer(offer: Dictionary) -> HOffer
```

C#: `HOffer.FromOffer`

Creates an [`HOffer`](./hoffer.md) from an offer `Dictionary` returned by `EOS.Ecom.EcomInterface.copy_all_offers`
