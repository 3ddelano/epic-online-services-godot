---
title: HOffer
sidebar_position: 27
description: "An offer in the Epic Games Store that the local user can buy, returned by HEcom.get_offers_async()"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hoffer.gd
---

# HOffer

Class, defined in `heos/hoffer.gd`, extends `RefCounted`. Generated from the script's `##` comments.

An offer in the Epic Games Store that the local user can buy, returned by [`HEcom.get_offers_async()`](./hecom.md#get_offers_async)

## Properties

### offer_id {#offer_id}

```gdscript
var offer_id: String
```

Id of the offer, passed to [`HEcom.checkout_async()`](./hecom.md#checkout_async)

### title {#title}

```gdscript
var title: String
```

Title of the offer, in the user's language

### description {#description}

```gdscript
var description: String
```

Short description of the offer

### long_description {#long_description}

```gdscript
var long_description: String
```

Long description of the offer

### currency_code {#currency_code}

```gdscript
var currency_code: String
```

Currency of [`price`](#price) and [`original_price`](#original_price), like `"USD"`

### price_result {#price_result}

```gdscript
var price_result: EOS.Result = EOS.Result.Success
```

Whether EOS could read the price. When it is not `EOS.Result.Success`, [`price`](#price), [`original_price`](#original_price) and [`discount_percentage`](#discount_percentage) are `0`

### price {#price}

```gdscript
var price: int
```

Price to pay, with discounts, in the smallest unit of the currency: `499` with a [`decimal_point`](#decimal_point) of `2` is `4.99`. Use [`get_price()`](#get_price) for the amount

### original_price {#original_price}

```gdscript
var original_price: int
```

Price before discounts, in the smallest unit of the currency like [`price`](#price)

### decimal_point {#decimal_point}

```gdscript
var decimal_point: int
```

Number of digits of [`price`](#price) and [`original_price`](#original_price) after the decimal point

### discount_percentage {#discount_percentage}

```gdscript
var discount_percentage: int
```

How much is taken off [`original_price`](#original_price), in percent: `0` when the offer is not discounted, `25` for 25% off

### purchase_limit {#purchase_limit}

```gdscript
var purchase_limit: int = -1
```

How many times the user can buy the offer, or `-1` for no limit

### available_for_purchase {#available_for_purchase}

```gdscript
var available_for_purchase: bool
```

Whether the user can buy the offer now

### expiration_timestamp {#expiration_timestamp}

```gdscript
var expiration_timestamp: int = -1
```

Unix timestamp when the offer expires, or `-1` when it never expires

## Methods

### get_price {#get_price}

```gdscript
func get_price() -> float
```

Returns [`price`](#price) as an amount of the currency, like `4.99`

### get_original_price {#get_original_price}

```gdscript
func get_original_price() -> float
```

Returns [`original_price`](#original_price) as an amount of the currency

### get_price_text {#get_price_text}

```gdscript
func get_price_text() -> String
```

Returns the price to show, like `"4.99 USD"`

### from_offer {#from_offer}

```gdscript
static func from_offer(offer: Dictionary) -> HOffer
```

Creates an [`HOffer`](./hoffer.md) from an offer `Dictionary` returned by `EOS.Ecom.EcomInterface.copy_all_offers`
