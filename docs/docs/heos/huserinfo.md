---
title: HUserInfo
sidebar_position: 34
description: "An Epic account's user info, returned by HAuth.get_user_info_async() and HFriends.get_friends_async()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/huser_info.gd
---

# HUserInfo

Class, defined in `heos/huser_info.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HUserInfo`. Generated from the script's `##` comments.

Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md). Low-level API: [Auth](../api/auth.md), [Connect](../api/connect.md), [UserInfo](../api/userinfo.md).

An Epic account's user info, returned by [`HAuth.get_user_info_async()`](./hauth.md#get_user_info_async) and [`HFriends.get_friends_async()`](./hfriends.md#get_friends_async).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`user_id`](#user_id) |  |
| `String` | [`country`](#country) |  |
| `String` | [`display_name`](#display_name) |  |
| `String` | [`display_name_sanitized`](#display_name_sanitized) |  |
| `String` | [`preferred_language`](#preferred_language) |  |
| `String` | [`nickname`](#nickname) |  |
| [`EOS.Friends.FriendsStatus`](../api/friends.md#friendsstatus) | [`friend_status`](#friend_status) | `EOS.Friends.FriendsStatus.NotFriends` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_friend`](#is_friend)`()` |
| [`HUserInfo`](./huserinfo.md) | [`from_user_info`](#from_user_info)`(user_info: Dictionary)` static |

## Property descriptions

### user_id {#user_id}

```gdscript
var user_id: String
```

C#: `HUserInfo.UserId`

Epic account id of the user

### country {#country}

```gdscript
var country: String
```

C#: `HUserInfo.Country`

Country of the user, empty when unknown

### display_name {#display_name}

```gdscript
var display_name: String
```

C#: `HUserInfo.DisplayName`

Display name of the user

### display_name_sanitized {#display_name_sanitized}

```gdscript
var display_name_sanitized: String
```

C#: `HUserInfo.DisplayNameSanitized`

Display name of the user, with characters the font may not render replaced

### preferred_language {#preferred_language}

```gdscript
var preferred_language: String
```

C#: `HUserInfo.PreferredLanguage`

Preferred language of the user, empty when unknown

### nickname {#nickname}

```gdscript
var nickname: String
```

C#: `HUserInfo.Nickname`

Nickname the local user gave this user, empty when none

### friend_status {#friend_status}

```gdscript
var friend_status: EOS.Friends.FriendsStatus = EOS.Friends.FriendsStatus.NotFriends
```

C#: `HUserInfo.FriendStatus`

The local user's friend status with this user in [`HFriends.friends`](./hfriends.md#friends) and [`HFriends.get_friends_async()`](./hfriends.md#get_friends_async): `Friends`, or `InviteSent` or `InviteReceived` for a pending friend request. Always `NotFriends` in [`HAuth.get_user_info_async()`](./hauth.md#get_user_info_async)

## Method descriptions

### is_friend {#is_friend}

```gdscript
func is_friend() -> bool
```

C#: `HUserInfo.IsFriend`

Whether the local user and this user are friends, not just a pending friend request. Only set in [`HFriends`](./hfriends.md) results, like [`friend_status`](#friend_status)

### from_user_info {#from_user_info}

```gdscript
static func from_user_info(user_info: Dictionary) -> HUserInfo
```

C#: `HUserInfo.FromUserInfo`

Creates an [`HUserInfo`](./huserinfo.md) from a user info `Dictionary` of the low-level API
