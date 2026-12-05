---
title: HFriends
sidebar_position: 4
description: "Autoload that gets the friends list of the logged in Epic account."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hfriends.gd
---

# HFriends

Autoload, defined in `heos/hfriends.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that gets the friends list of the logged in Epic account.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HFriends that talked to EOS: `EOS.Result.Success` when it worked

### friends {#friends}

```gdscript
var friends: Array[HUserInfo] = []
```

The local user's friend list as [`HUserInfo`](./huserinfo.md), the same entries [`get_friends_async()`](#get_friends_async) returns: friends and pending friend requests, told apart by [`HUserInfo.friend_status`](./huserinfo.md#friend_status). Filled by [`get_friends_async()`](#get_friends_async), then kept up to date as [`friends_updated`](#friends_updated) is emitted, and cleared on logout

## Methods

### get_friends_async {#get_friends_async}

```gdscript
func get_friends_async() -> Array[HUserInfo]
```

Returns the user's friends as an `Array` of [`HUserInfo`](./huserinfo.md), in the SDK's friend order, and stores it in [`friends`](#friends). Returns an empty `Array` on failure.<br /> The list also has the friend requests the user sent or received: [`HUserInfo.friend_status`](./huserinfo.md#friend_status) is `Friends` for a friend, and `InviteSent` or `InviteReceived` for a request. [`HUserInfo.is_friend()`](./huserinfo.md#is_friend) checks for a friend.<br /> The user info of all friends is queried at the same time. A friend whose user info can't be queried is left out.

### send_invite_async {#send_invite_async}

```gdscript
func send_invite_async(epic_account_id: String) -> bool
```

Sends a friend request to the user with `epic_account_id`. Returns `true` when EOS sent it, not when the user accepted it: [`friends_updated`](#friends_updated) is emitted when they do

### accept_invite_async {#accept_invite_async}

```gdscript
func accept_invite_async(epic_account_id: String) -> bool
```

Accepts the friend request from the user with `epic_account_id`. Returns `true` when it worked

### reject_invite_async {#reject_invite_async}

```gdscript
func reject_invite_async(epic_account_id: String) -> bool
```

Rejects the friend request from the user with `epic_account_id`. Returns `true` when it worked

## Signals

### friends_updated {#friends_updated}

```gdscript
signal friends_updated(epic_account_id: String, previous_status: EOS.Friends.FriendsStatus, current_status: EOS.Friends.FriendsStatus)
```

Emitted when the local user's friend list changes: a friend request is sent or received, accepted or rejected, or a friend is removed.<br /> `epic_account_id` is the other user. `previous_status` and `current_status` tell what changed, for example `EOS.Friends.FriendsStatus.InviteReceived` for a new friend request, or `Friends` to `NotFriends` for a removed friend.<br /> [`friends`](#friends) is already updated when it is emitted
