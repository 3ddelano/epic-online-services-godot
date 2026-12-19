---
title: HFriends
sidebar_position: 4
description: "Autoload that gets the friends list of the logged in Epic account."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hfriends.gd
---

# HFriends

Autoload, defined in `heos/hfriends.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HFriends`. Generated from the script's `##` comments.

Guide: [Friends](../topics/friends.md), [Presence](../topics/presence.md). Low-level API: [Friends](../api/friends.md), [Presence](../api/presence.md).

Autoload that gets the friends list of the logged in Epic account.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| [`Array[HUserInfo]`](./huserinfo.md) | [`friends`](#friends) | `[]` |

## Methods

| Returns | Method |
| --- | --- |
| [`Array[HUserInfo]`](./huserinfo.md) | [`get_friends_async`](#get_friends_async)`()` |
| `bool` | [`send_invite_async`](#send_invite_async)`(epic_account_id: String)` |
| `bool` | [`accept_invite_async`](#accept_invite_async)`(epic_account_id: String)` |
| `bool` | [`reject_invite_async`](#reject_invite_async)`(epic_account_id: String)` |

## Signals

### friends_updated {#friends_updated}

```gdscript
signal friends_updated(epic_account_id: String, previous_status: EOS.Friends.FriendsStatus, current_status: EOS.Friends.FriendsStatus)
```

C#: `HFriends.FriendsUpdated`

Emitted when the local user's friend list changes: a friend request is sent or received, accepted or rejected, or a friend is removed.<br /> `epic_account_id` is the other user. `previous_status` and `current_status` tell what changed, for example `EOS.Friends.FriendsStatus.InviteReceived` for a new friend request, or `Friends` to `NotFriends` for a removed friend.<br /> [`friends`](#friends) is already updated when it is emitted.<br /> Within a few seconds of a login, EOS sometimes reports a friend as removed and, about half a second later, as a friend again. This is emitted for both changes, so wait a moment before acting on a removal, for example before taking the friend off the screen

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HFriends.LastResult`

Read-only. Result of the last call on HFriends that talked to EOS: `EOS.Result.Success` when it worked

### friends {#friends}

```gdscript
var friends: Array[HUserInfo] = []
```

C#: `HFriends.Friends`

The local user's friend list as [`HUserInfo`](./huserinfo.md), the same entries [`get_friends_async()`](#get_friends_async) returns: friends and pending friend requests, told apart by [`HUserInfo.friend_status`](./huserinfo.md#friend_status). Filled by [`get_friends_async()`](#get_friends_async), then kept up to date as [`friends_updated`](#friends_updated) is emitted, and cleared on logout

## Method descriptions

### get_friends_async {#get_friends_async}

```gdscript
func get_friends_async() -> Array[HUserInfo]
```

C#: `HFriends.GetFriendsAsync`

Returns the user's friends as an `Array` of [`HUserInfo`](./huserinfo.md), in the SDK's friend order, and stores it in [`friends`](#friends). Returns an empty `Array` on failure.<br /> The list also has the friend requests the user sent or received: [`HUserInfo.friend_status`](./huserinfo.md#friend_status) is `Friends` for a friend, and `InviteSent` or `InviteReceived` for a request. [`HUserInfo.is_friend()`](./huserinfo.md#is_friend) checks for a friend.<br /> The user info of all friends is queried at the same time. A friend whose user info can't be queried is left out.<br /> A list read while EOS reports a friend as removed for a moment after a login (see [`friends_updated`](#friends_updated)) doesn't have that friend, and [`friends_updated`](#friends_updated) is emitted when the friend is back.

### send_invite_async {#send_invite_async}

```gdscript
func send_invite_async(epic_account_id: String) -> bool
```

C#: `HFriends.SendInviteAsync`

Sends a friend request to the user with `epic_account_id`. Returns `true` when EOS sent it, not when the user accepted it: [`friends_updated`](#friends_updated) is emitted when they do.<br /> `epic_account_id` is an Epic account id, like [`HUserInfo.user_id`](./huserinfo.md#user_id): an id that isn't one fails with `EOS.Result.InvalidParameters`. A product user id has the same form, so EOS gets it and fails with `EOS.Result.NotConfigured`

### accept_invite_async {#accept_invite_async}

```gdscript
func accept_invite_async(epic_account_id: String) -> bool
```

C#: `HFriends.AcceptInviteAsync`

Accepts the friend request from the user with `epic_account_id`. Returns `true` when it worked.<br /> `epic_account_id` is an Epic account id, like [`HUserInfo.user_id`](./huserinfo.md#user_id): an id that isn't one fails with `EOS.Result.InvalidParameters`. A product user id has the same form, so EOS gets it and fails as for a user who sent no request, with `EOS.Result.FriendsNoInvitation`

### reject_invite_async {#reject_invite_async}

```gdscript
func reject_invite_async(epic_account_id: String) -> bool
```

C#: `HFriends.RejectInviteAsync`

Rejects the friend request from the user with `epic_account_id`. Returns `true` when it worked.<br /> `epic_account_id` is an Epic account id, like [`HUserInfo.user_id`](./huserinfo.md#user_id): an id that isn't one fails with `EOS.Result.InvalidParameters`. A product user id has the same form, so EOS gets it and fails as for a user who sent no request, with `EOS.Result.FriendsNoInvitation`
