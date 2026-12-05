---
title: HEntitlement
sidebar_position: 18
description: "An entitlement the local user owns, returned by HEcom.get_entitlements_async()"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hentitlement.gd
---

# HEntitlement

Class, defined in `heos/hentitlement.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HEntitlement`. Generated from the script's `##` comments.

Guide: [Store and ownership](../topics/store.md). Low-level API: [Ecom](../api/ecom.md).

An entitlement the local user owns, returned by [`HEcom.get_entitlements_async()`](./hecom.md#get_entitlements_async)

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`entitlement_id`](#entitlement_id) |  |
| `String` | [`entitlement_name`](#entitlement_name) |  |
| `String` | [`catalog_item_id`](#catalog_item_id) |  |
| `int` | [`server_index`](#server_index) | `-1` |
| `bool` | [`redeemed`](#redeemed) |  |
| `int` | [`end_timestamp`](#end_timestamp) | `-1` |

## Methods

| Returns | Method |
| --- | --- |
| [`HEntitlement`](./hentitlement.md) | [`from_entitlement`](#from_entitlement)`(entitlement: Dictionary)` static |

## Property descriptions

### entitlement_id {#entitlement_id}

```gdscript
var entitlement_id: String
```

C#: `HEntitlement.EntitlementId`

Id of this entitlement, passed to [`HEcom.redeem_entitlements_async()`](./hecom.md#redeem_entitlements_async)

### entitlement_name {#entitlement_name}

```gdscript
var entitlement_name: String
```

C#: `HEntitlement.EntitlementName`

Name of the entitlement, as set up for the item in the Developer Portal

### catalog_item_id {#catalog_item_id}

```gdscript
var catalog_item_id: String
```

C#: `HEntitlement.CatalogItemId`

Id of the catalog item that granted this entitlement

### server_index {#server_index}

```gdscript
var server_index: int = -1
```

C#: `HEntitlement.ServerIndex`

Server index of the entitlement, or `-1` when it has none

### redeemed {#redeemed}

```gdscript
var redeemed: bool
```

C#: `HEntitlement.Redeemed`

Whether the entitlement was redeemed

### end_timestamp {#end_timestamp}

```gdscript
var end_timestamp: int = -1
```

C#: `HEntitlement.EndTimestamp`

Unix timestamp when the entitlement expires, or `-1` when it never expires

## Method descriptions

### from_entitlement {#from_entitlement}

```gdscript
static func from_entitlement(entitlement: Dictionary) -> HEntitlement
```

C#: `HEntitlement.FromEntitlement`

Creates an [`HEntitlement`](./hentitlement.md) from an entitlement `Dictionary` returned by `EOS.Ecom.EcomInterface.copy_all_entitlements`
