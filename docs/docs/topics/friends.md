# Friends

The `HFriends` autoload reads the local player's friend list and reports changes to it. Friends are part of Epic Account Services, so the player must log in with an Epic account (`HAuth.login_account_portal_async()`, `HAuth.login_devtool_async()`, ...). With an anonymous or device id login, `HAuth.has_epic_account()` is `false` and the calls fail with `EOS.Result.InvalidUser`. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists the features that need an Epic account.

## Quick start

```gdscript
var friends := await HFriends.get_friends_async()
for friend in friends:
	if friend.is_friend():
		print(friend.display_name)

HFriends.friends_updated.connect(func(epic_account_id: String, previous_status: EOS.Friends.FriendsStatus, current_status: EOS.Friends.FriendsStatus) -> void:
	if current_status == EOS.Friends.FriendsStatus.InviteReceived:
		await HFriends.accept_invite_async(epic_account_id)
)
```

## Friend list and friend requests

- `get_friends_async()` returns each friend as an `HUserInfo` (`user_id`, `display_name`, ...) and stores the list in `HFriends.friends`. The list also has pending friend requests: `friend_status` is `Friends` for a friend, `InviteSent` for a request the player sent and `InviteReceived` for one they received. `is_friend()` checks for a friend.
- `HFriends.friends` stays up to date: when the list changes, the entry is added, removed or gets its new `friend_status` before `friends_updated` is emitted. It is cleared on logout.
- `friends_updated(epic_account_id, previous_status, current_status)` is emitted for every change: a request sent (`InviteSent`) or received (`InviteReceived`), accepted (`Friends`), rejected or a friend removed (`NotFriends`).
- Within a few seconds of a login, EOS sometimes reports a friend as removed (`Friends` to `NotFriends`) and, about half a second later, as a friend again. `friends_updated` is emitted for both changes, and a `get_friends_async()` read in between doesn't have that friend. Wait a moment before acting on a removal, for example before taking the friend off the screen.
- `send_invite_async(epic_account_id)`, `accept_invite_async(epic_account_id)` and `reject_invite_async(epic_account_id)` manage friend requests. Players can also manage them in the Epic Games Launcher and the social overlay; the changes arrive through `friends_updated` either way.

## When a call fails

A failed call returns `false` or an empty array, `HFriends.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HFriends.send_invite_async"`).

## Reference

- [HFriends](../heos/hfriends.md) and [HUserInfo](../heos/huserinfo.md)
- The [Friends](../api/friends.md) interface of the low-level API
