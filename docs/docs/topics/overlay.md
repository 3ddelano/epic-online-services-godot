# Social overlay

The `HUI` autoload drives the Epic social overlay, which draws friends, invites and notifications on top of the game. The overlay runs on Windows with the Epic Games Launcher; on other platforms the calls fail with `EOS.Result.NotConfigured`. Opening and hiding the friends list needs an Epic account login (`HAuth.login_account_portal_async()`, `HAuth.login_devtool_async()`, ...); with an anonymous or device id login those calls fail with `EOS.Result.InvalidUser`. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists the features that need an Epic account.

## Quick start

```gdscript
HUI.overlay_visibility_changed.connect(func(_visible: bool, exclusive_input: bool) -> void:
	get_tree().paused = exclusive_input
)

HUI.set_toggle_friends_key(EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3)
HUI.set_notification_location(EOS.UI.NotificationLocation.BottomRight)

if not HUI.is_friends_visible():
	await HUI.show_friends_async()
```

## Overlay calls and signals

- `show_friends_async()` and `hide_friends_async()` open and close the friends list. `is_friends_visible()` tells whether it is open.
- `overlay_visibility_changed(visible, exclusive_input)` is emitted when the overlay opens or closes, also when the player uses the toggle key. While `exclusive_input` is `true` the overlay takes all input, so pause the game's input. `EOSGRuntime` keeps ticking EOS while the scene tree is paused, so the signal for the overlay closing still arrives and the game can unpause. `is_overlay_visible()` and `is_exclusive_input()` return the last reported state.
- `get_toggle_friends_key()` and `set_toggle_friends_key(key_combination)` read and change the key that toggles the overlay: one `EOS.UI.KeyCombination` key, combined with modifiers (`Shift`, `Control_`, `Alt`, `Meta`).
- `get_notification_location()` and `set_notification_location(location)` read and change the corner where notifications appear.

## Invites and Join from the overlay

The overlay lets players accept invites and click Join on a friend. The autoload for each feature emits a signal with what the game needs to join, and leaves the joining to the game:

| Player action in the overlay | Signal | Join with |
| --- | --- | --- |
| Accepts a lobby invite, or clicks Join on a friend in a lobby | `HLobbies.join_requested(lobby, invite_id)` | `HLobbies.join_async(lobby)`, or `HMultiplayer.join_async(lobby)` for a game hosted with `HMultiplayer` |
| Accepts a session invite, or clicks Join on a friend in a session | `HSessions.join_requested(session, invite_id)` | `HSessions.join_async(session, "Match")` |
| Clicks Join on a friend with join info (`HPresence.set_join_info_async()`) | `HPresence.join_game_requested(join_info, epic_account_id)` | The game's own join, e.g. `HMultiplayer.join_async(join_info)` |

See [Lobbies](./lobbies.md#join-from-the-social-overlay), [Sessions](./sessions.md#invites) and [Presence](./presence.md#join-a-friends-game).

## When a call fails

A failed call returns `false`, `HUI.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HUI.show_friends_async"`). Before `HPlatform.setup_eos_async()`, the toggle key and notification calls fail with `EOS.Result.NotConfigured`, and the friends list calls with `EOS.Result.InvalidUser`, as nobody can be logged in yet.

## Reference

- [HUI](../heos/hui.md)
- The [UI](../api/ui.md) interface of the low-level API
