---
title: HPresenceInfo
sidebar_position: 30
description: "A user's presence, returned by HPresence.get_presence_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hpresence_info.gd
---

# HPresenceInfo

Class, defined in `heos/hpresence_info.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HPresenceInfo`. Generated from the script's `##` comments.

Guide: [Friends](../topics/friends.md), [Presence](../topics/presence.md). Low-level API: [Friends](../api/friends.md), [Presence](../api/presence.md).

A user's presence, returned by [`HPresence.get_presence_async()`](./hpresence.md#get_presence_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`epic_account_id`](#epic_account_id) |  |
| [`EOS.Presence.Status`](../api/presence.md#status) | [`status`](#status) | `EOS.Presence.Status.Offline` |
| `String` | [`rich_text`](#rich_text) |  |
| `Dictionary` | [`data`](#data) | `{}` |
| `String` | [`join_info`](#join_info) |  |
| `String` | [`product_id`](#product_id) |  |
| `String` | [`product_name`](#product_name) |  |
| `String` | [`product_version`](#product_version) |  |
| `String` | [`platform`](#platform) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HPresenceInfo`](./hpresenceinfo.md) | [`from_presence`](#from_presence)`(presence: Dictionary)` static |

## Constants

### JOIN_INFO_KEY {#JOIN_INFO_KEY}

```gdscript
const JOIN_INFO_KEY: String = "EOS_JoinInfo"
```

C#: `HPresenceInfo.JoinInfoKey`

Presence data key under which EOS stores the join info set with [`HPresence.set_join_info_async()`](./hpresence.md#set_join_info_async). It is read into [`join_info`](#join_info), not [`data`](#data)

## Property descriptions

### epic_account_id {#epic_account_id}

```gdscript
var epic_account_id: String
```

C#: `HPresenceInfo.EpicAccountId`

Epic account id of the user

### status {#status}

```gdscript
var status: EOS.Presence.Status = EOS.Presence.Status.Offline
```

C#: `HPresenceInfo.Status`

Online status of the user

### rich_text {#rich_text}

```gdscript
var rich_text: String
```

C#: `HPresenceInfo.RichText`

Rich text the user's game set, like `"Racing in Margao"`

### data {#data}

```gdscript
var data: Dictionary = {}
```

C#: `HPresenceInfo.Data`

Custom key-value data the user's game set, with `String` keys and values. The join info is in [`join_info`](#join_info) instead

### join_info {#join_info}

```gdscript
var join_info: String
```

C#: `HPresenceInfo.JoinInfo`

Join info the user's game set with [`HPresence.set_join_info_async()`](./hpresence.md#set_join_info_async), empty when none is set

### product_id {#product_id}

```gdscript
var product_id: String
```

C#: `HPresenceInfo.ProductId`

Id of the product the user is playing, empty when unknown

### product_name {#product_name}

```gdscript
var product_name: String
```

C#: `HPresenceInfo.ProductName`

Name of the product the user is playing, empty when unknown

### product_version {#product_version}

```gdscript
var product_version: String
```

C#: `HPresenceInfo.ProductVersion`

Version of the product the user is playing, empty when unknown

### platform {#platform}

```gdscript
var platform: String
```

C#: `HPresenceInfo.Platform`

Platform the user is playing on, empty when unknown

## Method descriptions

### from_presence {#from_presence}

```gdscript
static func from_presence(presence: Dictionary) -> HPresenceInfo
```

C#: `HPresenceInfo.FromPresence`

Creates an [`HPresenceInfo`](./hpresenceinfo.md) from a presence `Dictionary` returned by `EOS.Presence.PresenceInterface.copy_presence`
