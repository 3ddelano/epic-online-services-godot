# Presence

The `HPresence` autoload sets what the local player's friends see next to their name and reads a friend's presence. Presence is part of Epic Account Services, so the player must log in with an Epic account (`HAuth.login_account_portal_async()`, `HAuth.login_devtool_async()`, ...). With an anonymous or device id login, `HAuth.has_epic_account()` is `false` and every call fails with `EOS.Result.InvalidUser`. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists the features that need an Epic account.

## Quick start

```gdscript
await HPresence.set_presence_async(EOS.Presence.Status.Online, "Racing in Margao", {"map": "margao", "lap": 2})

HPresence.presence_changed.connect(func(epic_account_id: String) -> void:
	var info := await HPresence.get_presence_async(epic_account_id)
	if info:
		print(EOS.Presence.Status.find_key(info.status), " ", info.rich_text, " ", info.data)
)
```

## Set and read presence

- `set_presence_async(status, rich_text, data)` sets the status and rich text and adds the data in one request. An empty `rich_text` clears it.
- `set_status_async(status)`, `set_rich_text_async(text)`, `set_data_async(data)` and `remove_data_async(keys)` each change one part of the presence and leave the rest as it was. Data keys and values are stored as strings. An empty `data` or `keys` changes nothing and returns `true`.
- `get_presence_async(epic_account_id)` returns an `HPresenceInfo` (status, rich text, data, join info, product and platform). Presence is shared between friends only, so reading someone who is not a friend fails. Pass `HAuth.epic_account_id` to read your own.
- `presence_changed(epic_account_id)` is emitted when the local player's or a friend's presence changes. It is not emitted once the player's Epic account is logged out, when the presence can no longer be read, so a handler like the one above doesn't fail during a logout.

## Join a friend's game

`set_join_info_async(join_info)` puts a string in the player's presence that your game uses to join them. Friends then see a Join button in the [social overlay](./overlay.md), and clicking it emits `HPresence.join_game_requested(join_info, epic_account_id)` in their game. For a game hosted with [Multiplayer](./multiplayer.md) over EOS, use the id of its lobby, which `HMultiplayer.join_async()` takes; a server address only works for a game that players connect to directly, like ENet on a public address:

```gdscript
HMultiplayer.hosted.connect(func() -> void:
	if HMultiplayer.lobby and not await HPresence.set_join_info_async(HMultiplayer.lobby.lobby_id):
		printerr("Could not set the join info: ", EOS.result_str(HPresence.last_result))
)
HMultiplayer.ended.connect(func(_reason: HMultiplayer.EndReason) -> void:
	if HAuth.has_epic_account():
		await HPresence.set_join_info_async("")
)

HPresence.join_game_requested.connect(func(join_info: String, _epic_account_id: String) -> void:
	if not await HMultiplayer.join_async(join_info):
		printerr("Could not join: ", EOS.result_str(HMultiplayer.last_result))
)
```

`HPresenceInfo.join_info` holds a player's join info. `set_join_info_async("")` removes it, and with it the Join button, for example when the player leaves their game.

The overlay shows a Join button for one of: a lobby with presence (`HLobbies.presence_enabled`), a session with presence, or join info. A friend's lobby or session emits `HLobbies.join_requested` or `HSessions.join_requested` instead.

## When a call fails

A failed call returns `false` or `null`, `HPresence.last_result` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HPresence.set_status_async"`).

## Reference

- [HPresence](../heos/hpresence.md) and [HPresenceInfo](../heos/hpresenceinfo.md)
- The [Presence](../api/presence.md) interface of the low-level API
