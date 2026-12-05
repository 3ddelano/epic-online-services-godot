---
title: HExternalAccount
sidebar_position: 19
description: "An external account linked to a product user, returned by HAuth.get_external_accounts_async(), HAuth.get_external_account_by_type_async() and HAuth.get_product_user_info_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hexternal_account.gd
---

# HExternalAccount

Class, defined in `heos/hexternal_account.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HExternalAccount`. Generated from the script's `##` comments.

Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md). Low-level API: [Auth](../api/auth.md), [Connect](../api/connect.md), [UserInfo](../api/userinfo.md).

An external account linked to a product user, returned by [`HAuth.get_external_accounts_async()`](./hauth.md#get_external_accounts_async), [`HAuth.get_external_account_by_type_async()`](./hauth.md#get_external_account_by_type_async) and [`HAuth.get_product_user_info_async()`](./hauth.md#get_product_user_info_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`product_user_id`](#product_user_id) |  |
| `String` | [`display_name`](#display_name) |  |
| `String` | [`account_id`](#account_id) |  |
| [`EOS.ExternalAccountType`](../api/enums.md#externalaccounttype) | [`account_id_type`](#account_id_type) | `EOS.ExternalAccountType.Epic` |
| `int` | [`last_login_time`](#last_login_time) | `EOS.Connect.CONNECT_TIME_UNDEFINED` |

## Methods

| Returns | Method |
| --- | --- |
| [`HExternalAccount`](./hexternalaccount.md) | [`from_external_account_info`](#from_external_account_info)`(info: Dictionary)` static |

## Property descriptions

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HExternalAccount.ProductUserId`

Product user id the external account is linked to

### display_name {#display_name}

```gdscript
var display_name: String
```

C#: `HExternalAccount.DisplayName`

Display name of the external account, empty when it has none

### account_id {#account_id}

```gdscript
var account_id: String
```

C#: `HExternalAccount.AccountId`

Id of the external account

### account_id_type {#account_id_type}

```gdscript
var account_id_type: EOS.ExternalAccountType = EOS.ExternalAccountType.Epic
```

C#: `HExternalAccount.AccountIdType`

Type of the external account

### last_login_time {#last_login_time}

```gdscript
var last_login_time: int = EOS.Connect.CONNECT_TIME_UNDEFINED
```

C#: `HExternalAccount.LastLoginTime`

Unix timestamp of the user's last login with this account, or [`EOS.Connect.CONNECT_TIME_UNDEFINED`](../api/connect.md#constants)

## Method descriptions

### from_external_account_info {#from_external_account_info}

```gdscript
static func from_external_account_info(info: Dictionary) -> HExternalAccount
```

C#: `HExternalAccount.FromExternalAccountInfo`

Creates an [`HExternalAccount`](./hexternalaccount.md) from an external account info `Dictionary` of the low-level API
