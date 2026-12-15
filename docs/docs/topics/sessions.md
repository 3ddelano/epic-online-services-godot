# Sessions

A session advertises a game, often one on a dedicated server, so players can find and join it. The `HSessions` autoload creates, searches and joins sessions, and returns each one as an `HSession`. Use a lobby (`HLobbies`) instead when players gather and chat before a match; use a session when players find a game by its attributes and connect to its `host_address`.

Sessions work with any login, also an anonymous one (see [Which login a feature needs](../getting-started.md#which-login-a-feature-needs)). A dedicated server sets `HPlatform.is_server` and doesn't log in; see [Dedicated servers](./dedicated-servers.md).

## Create a session

```gdscript
var session := await HSessions.create_session_async("Match", {
	max_players = 8,
	bucket_id = "deathmatch",
	host_address = "203.0.113.5:7777",
	attributes = {map = "desert", ranked = true},
})
if not session:
	printerr("Create failed: ", EOS.result_str(HSessions.last_result))
```

The first argument is the session's local name, which the local game uses to find it again with `HSessions.get_session("Match")`. The settings and their defaults are listed in [`HSessions.create_session_async()`](../heos/hsessions.md#create_session_async). A custom `session_id` must be 16 to 64 characters; otherwise the call fails with `EOS.Result.InvalidParameters` before anything is sent.

## Find and join

```gdscript
var sessions := await HSessions.search_by_bucket_id_async("deathmatch")
var desert := await HSessions.search_by_attribute_async({map = "desert"})
var with_room := await HSessions.search_by_attribute_async({key = EOS.Sessions.SEARCH_MINSLOTSAVAILABLE, value = 1, comparison = EOS.ComparisonOp.GreaterThanOrEqual})

if sessions:
	var session := await HSessions.join_async(sessions[0], "Match")
	if session:
		connect_to(session.host_address)
```

A search returns `HSession` search results with the session's info and attributes (`get_attribute_value("map")`). `join_async()` returns a new `HSession` for the joined session. Joining a session the player is already in, under any local name, fails with `EOS.Result.SessionsSessionAlreadyExists`; use the `HSession` you have. `search_by_session_id_async()` and `search_by_product_user_id_async()` find a known session or the sessions a registered player is in.

A new session can take a few seconds to show up in searches: a search right after `create_session_async()` returns, also by its attributes, can find nothing. Search again after a short wait, as the [dedicated server](./dedicated-servers.md) example's client does.

## Run a match

The owner changes and runs the session:

```gdscript
if not await session.register_players_async([product_user_id]) or not await session.start_async():
	printerr("Could not start the match: ", EOS.result_str(session.last_result))
	return

session.set_attribute("map", "snow")
session.max_players = 10
if not await session.update_async():
	printerr("Update failed: ", EOS.result_str(session.last_result))

if not await session.end_async():
	printerr("End failed: ", EOS.result_str(session.last_result))
if not await session.destroy_async():
	printerr("Destroy failed: ", EOS.result_str(session.last_result))
```

- `register_players_async()` and `unregister_players_async()` track who is in the game, e.g. when players connect to and leave your server. Registered players fill `open_slots` and can be found with `search_by_product_user_id_async()`. Registering players who are already registered, or unregistering players who aren't, changes nothing and returns `true`. EOS runs `search_by_product_user_id_async()` only for a logged in player, so on a dedicated server it fails with `InvalidParameters`; the other searches work there. `registered_players` is only filled on the owner: EOS doesn't send it to the other players, and `refresh_async()` doesn't read it.
- `start_async()` and `end_async()` move `state` to `InProgress` and `Ended`. Players can join a started session only if `allow_join_in_progress` is `true`. When it is `false`, a started session is left out of bucket and attribute searches until it ends; `search_by_session_id_async()` still finds it, and `search_by_product_user_id_async()` does for a registered player. `join_async()` then fails with `EOS.Result.SessionsSessionInProgress`, except for a player the owner registered before `start_async()`, who can still join. `register_players_async()` fails with the same result once the session has started, so register the players of the match first.
- EOS doesn't count joins, only registered players: `join_async()` on a session with `open_slots == 0` succeeds, and it is `register_players_async()` that fails, with `EOS.Result.SessionsTooManyPlayers`. The owner decides who gets in: when registering a player fails, turn them away. A full session still shows up in a bucket search; search with `EOS.Sessions.SEARCH_MINSLOTSAVAILABLE` to leave it out.
- `update_async()` sends attribute changes and the current `bucket_id`, `max_players`, `permission_level`, `allow_join_in_progress`, `allow_invites` and `host_address`, and the platforms added to `allowed_platform_ids`. Only the owner can update a session: for another player `update_async()`, `set_attribute()` and `remove_attribute()` fail with `EOS.Result.SessionsNoPermission`, and `update_async()` puts the settings back to the session's values. On a search result, which the player hasn't joined, they fail with `EOS.Result.InvalidState`, and so do `leave_async()` and `destroy_async()`.
- For a player who doesn't own the session, `start_async()`, `end_async()`, `register_players_async()` and `unregister_players_async()` work but change only the session on that player's device. EOS allows this so players can mirror the owner's calls; the backend, other players and searches only see the owner's.
- `allowed_platform_ids` is fixed when the session is created, except that platforms can be added: EOS adds the ids an update sends to the session's list instead of replacing it. `update_async()` sends only the added ids. If an id was removed or the list was cleared, it returns `false` with `EOS.Result.InvalidParameters` and sends nothing. Whenever `update_async()` fails, `allowed_platform_ids` goes back to the session's list. To open a restricted session to every platform, create a new one.
- EOS checks the platform ids, depending on the product and the login: for example, it can reject `100` (`EOS.OnlinePlatformType.Epic`) for a player logged in anonymously, when a session is created or updated (`EOS.Result.SessionsInvalidSession`) or a lobby is created (`EOS.Result.LobbyInvalidSession`). The plugin passes the ids to EOS unchanged, so test the ids your game uses with your own product and logins. When EOS rejects an id in an update, it still keeps that id in its own copy of the session and sends it with every later update, so every later `update_async()` on that session fails with `EOS.Result.SessionsInvalidSession`, even one that only changes attributes. Destroy the session and create a new one.
- `leave_async()` leaves the session; for the owner it destroys it. `destroy_async()` is owner-only. Both emit `left(reason)` with an `HSession.LeaveReason`: `LEFT` when a player who doesn't own the session left (also from the social overlay), `DESTROYED` when the session was destroyed.
- `HAuth.logout_async()` leaves every session `HSessions` tracks before it logs out, the same way: it destroys the ones the player owns, and each emits `left`.

```gdscript
session.left.connect(func(reason: HSession.LeaveReason) -> void:
	if reason == HSession.LeaveReason.DESTROYED:
		print("The match is over")
)
```

EOS doesn't tell other players when the owner destroys a session; for them `refresh_async()` returns `false`.

EOS doesn't tell other players when the owner updates a session. Call `session.refresh_async()` to read it again, e.g. before showing it or when the game server tells players something changed. It emits `updated`.

## Invites

`session.invite_async(product_user_id)` invites a player. Their game gets `HSessions.session_invite_received(invite_id, sender_product_user_id)` and joins with `HSessions.join_by_invite_async(invite_id, "Match")`, or looks at the session first with `HSessions.get_session_by_invite_id(invite_id)`. An invite sent within about a second of the player signing in, before EOS delivers notifications to them, doesn't emit the signal, so also call `HSessions.query_invites_async()` after sign-in for the invite ids. A player who is registered in the session can't be invited to it: `invite_async()` fails with `EOS.Result.SessionsInviteFailed` and nothing arrives, also after they left the session.

`HSessions.reject_invite_async(invite_id)` declines an invite. EOS deletes it, so `query_invites_async()` no longer returns it. EOS keeps an invite until it's declined, even after the player joins the session with it, so joining a session with `join_async()` or `join_by_invite_async()` deletes the invites to it the same way.

When the player accepts a session invite in the [social overlay](./overlay.md), or clicks Join on a friend who is in a session with presence, `HSessions.join_requested(session, invite_id)` is emitted. `session` is the session to join, like a search result, and `invite_id` is empty when the player clicked Join. HSessions doesn't join on its own, since the game picks the local session name and may need to leave its current match first:

```gdscript
func _ready() -> void:
	HSessions.join_requested.connect(func(session: HSession, _invite_id: String) -> void:
		await HSessions.join_async(session, "Match")
	)
```

## When a call fails

A failed call returns `false`, `null` or an empty array, `last_result` on `HSessions` or the `HSession` holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HSession.start_async"`).

## Reference

- [HSessions](../heos/hsessions.md) and [HSession](../heos/hsession.md)
- The [Sessions](../api/sessions.md) interface of the low-level API
