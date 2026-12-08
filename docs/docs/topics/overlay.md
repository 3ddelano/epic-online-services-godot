# Social overlay

The `HUI` autoload drives the Epic social overlay, which draws friends, invites and notifications on top of the game. The overlay runs on Windows with the Epic Games Launcher. On other platforms, such as Linux, the calls that change it (`show_friends_async()`, `hide_friends_async()`, `set_toggle_friends_key()` and `set_notification_location()`) fail with `EOS.Result.NotConfigured`, while the getters succeed: `is_friends_visible()` returns `false`, `get_toggle_friends_key()` returns `0` (no key) and `get_notification_location()` the SDK's default. Opening and hiding the friends list and `is_friends_visible()` need an Epic account login (`HAuth.login_account_portal_async()`, `HAuth.login_devtool_async()`, ...); with an anonymous or device id login those calls fail with `EOS.Result.InvalidUser`. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists the features that need an Epic account.

`HPlatform.is_interface_available("UI")` tells whether the platform provides the UI interface at all (see [Checking the setup and login state](./initialization.md#checking-the-setup-and-login-state)). It is also `true` where the overlay doesn't run, such as Linux, so to hide an overlay button, also check that the game runs on Windows and the player has an Epic account (`HAuth.has_epic_account()`).

## Quick start

```gdscript
HUI.overlay_visibility_changed.connect(func(_visible: bool, exclusive_input: bool) -> void:
	set_process_unhandled_input(not exclusive_input)
)

HUI.set_toggle_friends_key(EOS.UI.KeyCombination.Shift | EOS.UI.KeyCombination.F3)
HUI.set_notification_location(EOS.UI.NotificationLocation.BottomRight)

if not HUI.is_friends_visible():
	await HUI.show_friends_async()
```

## Overlay calls and signals

- `show_friends_async()` and `hide_friends_async()` open and close the friends list. `is_friends_visible()` tells whether it is open.
- `overlay_visibility_changed(visible, exclusive_input)` is emitted when the overlay opens or closes, also when the player uses the toggle key. While `exclusive_input` is `true` the overlay takes all input, so stop the game's own input handling, as the quick start does for its node. Pausing the whole scene tree (`get_tree().paused`) also stops the game itself, which other players in an online game keep playing; if a single-player game pauses, `EOSGRuntime` keeps ticking EOS while the tree is paused, so the signal for the overlay closing still arrives and the game can unpause. `is_overlay_visible()` and `is_exclusive_input()` return the last reported state.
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

A failed call returns `false`, `HUI.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HUI.show_friends_async"`). Before `HPlatform.setup_eos_async()`, every call fails with `EOS.Result.NotConfigured`. After it, the friends list calls fail with `EOS.Result.InvalidUser` until a player is logged in with an Epic account.

## Reference

- [HUI](../heos/hui.md)
- The [UI](../api/ui.md) interface of the low-level API
