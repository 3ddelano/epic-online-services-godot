---
title: HPresenceInfo
sidebar_position: 30
---

# HPresenceInfo

Class, defined in `heos/hpresence_info.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A user's presence, returned by `HPresence.get_presence_async`

## Properties

### epic_account_id {#epic_account_id}

```gdscript
var epic_account_id: String
```

Epic account id of the user

### status {#status}

```gdscript
var status: EOS.Presence.Status = EOS.Presence.Status.Offline
```

Online status of the user

### rich_text {#rich_text}

```gdscript
var rich_text: String
```

Rich text the user's game set, like `"Racing in Margao"`

### data {#data}

```gdscript
var data: Dictionary = {}
```

Custom key-value data the user's game set, with `String` keys and values

### product_id {#product_id}

```gdscript
var product_id: String
```

Id of the product the user is playing, empty when unknown

### product_name {#product_name}

```gdscript
var product_name: String
```

Name of the product the user is playing, empty when unknown

### product_version {#product_version}

```gdscript
var product_version: String
```

Version of the product the user is playing, empty when unknown

### platform {#platform}

```gdscript
var platform: String
```

Platform the user is playing on, empty when unknown

## Methods

### from_presence {#from_presence}

```gdscript
static func from_presence(presence: Dictionary) -> HPresenceInfo
```

Creates an [`HPresenceInfo`](./hpresenceinfo.md) from a presence `Dictionary` returned by `EOS.Presence.PresenceInterface.copy_presence`
