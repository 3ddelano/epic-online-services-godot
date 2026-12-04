---
title: HUserInfo
sidebar_position: 32
---

# HUserInfo

Class, defined in `heos/huser_info.gd`, extends `BaseClass`. Generated from the script's `##` comments.

An Epic account's user info, returned by `HAuth.get_user_info_async` and `HFriends`

## Properties

### user_id {#user_id}

```gdscript
var user_id: String
```

Epic account id of the user

### country {#country}

```gdscript
var country: String
```

Country of the user, empty when unknown

### display_name {#display_name}

```gdscript
var display_name: String
```

Display name of the user

### display_name_sanitized {#display_name_sanitized}

```gdscript
var display_name_sanitized: String
```

Display name of the user, with characters the font may not render replaced

### preferred_language {#preferred_language}

```gdscript
var preferred_language: String
```

Preferred language of the user, empty when unknown

### nickname {#nickname}

```gdscript
var nickname: String
```

Nickname the local user gave this user, empty when none

## Methods

### from_user_info {#from_user_info}

```gdscript
static func from_user_info(user_info: Dictionary) -> HUserInfo
```

Creates an [`HUserInfo`](./huserinfo.md) from a user info `Dictionary` of the low-level API
