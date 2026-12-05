---
title: HExternalAccount
sidebar_position: 19
description: "An external account linked to a product user, returned by HAuth"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hexternal_account.gd
---

# HExternalAccount

Class, defined in `heos/hexternal_account.gd`, extends `RefCounted`. Generated from the script's `##` comments.

An external account linked to a product user, returned by `HAuth`

## Properties

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

Product user id the external account is linked to

### display_name {#display_name}

```gdscript
var display_name: String
```

Display name of the external account, empty when it has none

### account_id {#account_id}

```gdscript
var account_id: String
```

Id of the external account

### account_id_type {#account_id_type}

```gdscript
var account_id_type: EOS.ExternalAccountType = EOS.ExternalAccountType.Epic
```

Type of the external account

### last_login_time {#last_login_time}

```gdscript
var last_login_time: int = EOS.Connect.CONNECT_TIME_UNDEFINED
```

Unix timestamp of the user's last login with this account, or `EOS.Connect.CONNECT_TIME_UNDEFINED`

## Methods

### from_external_account_info {#from_external_account_info}

```gdscript
static func from_external_account_info(info: Dictionary) -> HExternalAccount
```

Creates an [`HExternalAccount`](./hexternalaccount.md) from an external account info `Dictionary` of the low-level API
