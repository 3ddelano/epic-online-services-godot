---
title: HEntitlement
sidebar_position: 18
description: "An entitlement the local user owns, returned by HEcom.get_entitlements_async()"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hentitlement.gd
---

# HEntitlement

Class, defined in `heos/hentitlement.gd`, extends `RefCounted`. Generated from the script's `##` comments.

An entitlement the local user owns, returned by [`HEcom.get_entitlements_async()`](./hecom.md#get_entitlements_async)

## Properties

### entitlement_id {#entitlement_id}

```gdscript
var entitlement_id: String
```

Id of this entitlement, passed to [`HEcom.redeem_entitlements_async()`](./hecom.md#redeem_entitlements_async)

### entitlement_name {#entitlement_name}

```gdscript
var entitlement_name: String
```

Name of the entitlement, as set up for the item in the Developer Portal

### catalog_item_id {#catalog_item_id}

```gdscript
var catalog_item_id: String
```

Id of the catalog item that granted this entitlement

### server_index {#server_index}

```gdscript
var server_index: int = -1
```

Server index of the entitlement, or `-1` when it has none

### redeemed {#redeemed}

```gdscript
var redeemed: bool
```

Whether the entitlement was redeemed

### end_timestamp {#end_timestamp}

```gdscript
var end_timestamp: int = -1
```

Unix timestamp when the entitlement expires, or `-1` when it never expires

## Methods

### from_entitlement {#from_entitlement}

```gdscript
static func from_entitlement(entitlement: Dictionary) -> HEntitlement
```

Creates an [`HEntitlement`](./hentitlement.md) from an entitlement `Dictionary` returned by `EOS.Ecom.EcomInterface.copy_all_entitlements`
