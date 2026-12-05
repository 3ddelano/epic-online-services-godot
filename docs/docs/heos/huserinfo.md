---
title: HUserInfo
sidebar_position: 34
description: "An Epic account's user info, returned by HAuth.get_user_info_async and HFriends"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/huser_info.gd
---

# HUserInfo

Class, defined in `heos/huser_info.gd`, extends `RefCounted`. Generated from the script's `##` comments.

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

### friend_status {#friend_status}

```gdscript
var friend_status: EOS.Friends.FriendsStatus = EOS.Friends.FriendsStatus.NotFriends
```

The local user's friend status with this user in [`HFriends.friends`](./hfriends.md#friends) and [`HFriends.get_friends_async()`](./hfriends.md#get_friends_async): `Friends`, or `InviteSent` or `InviteReceived` for a pending friend request. Always `NotFriends` in [`HAuth.get_user_info_async()`](./hauth.md#get_user_info_async)

## Methods

### is_friend {#is_friend}

```gdscript
func is_friend() -> bool
```

Whether the local user and this user are friends, not just a pending friend request. Only set in [`HFriends`](./hfriends.md) results, like [`friend_status`](#friend_status)

### from_user_info {#from_user_info}

```gdscript
static func from_user_info(user_info: Dictionary) -> HUserInfo
```

Creates an [`HUserInfo`](./huserinfo.md) from a user info `Dictionary` of the low-level API
