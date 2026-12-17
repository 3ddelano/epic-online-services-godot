# Error handling

Every online call can fail: the player isn't logged in, the network is down, a lobby is full. The high-level API reports every failure the same way, so you can check one call where it matters and show the rest from one place.

## How a call reports a failure

- It returns `false` (actions), `null` (a query for one object) or an empty array (a query for a list).
- The autoload or object that made the call stores why in `last_result`, an `EOS.Result`. It is `EOS.Result.Success` after a call that worked. `HLobby`, `HLobbyMember` and `HSession` have their own `last_result`; the `H*` autoloads have one each.
- `HPlatform.operation_failed(operation, result_code)` is emitted once, with the call's name, like `"HLobbies.create_lobby_async"`.
- The plugin logs one error line that starts with the same name, like `HLobbies.create_lobby_async failed: result_code=TooManyRequests`, or says why, like `HP2P.set_port_range failed: port must be 0 to 65535, got 70000`. Lines just before it can say which step of the call failed. See [Logging](./logging.md) to change how much is logged.

Read `last_result` right after the call, before awaiting anything else, since the next call on the same object replaces it. Two calls that run at the same time on the same autoload or object share it: whichever finishes last sets it, so when you start several calls without awaiting each one, check each call's return value and get the reasons from `HPlatform.operation_failed`, which names the call:

```gdscript
func create_match() -> void:
	var lobby := await HLobbies.create_lobby_async({max_players = 4})
	if lobby:
		return
	match HLobbies.last_result:
		EOS.Result.InvalidUser:
			print("Log in first")
		EOS.Result.TimedOut, EOS.Result.NoConnection:
			print("Check your connection and try again")
		_:
			print("Could not create the lobby: ", EOS.result_str(HLobbies.last_result))
```

`EOS.result_str(result_code)` returns the result's name, like `"InvalidUser"`. It is meant for logs; show players your own text.

## Before setup and before login

A call made before `HPlatform.setup_eos_async()` has created the platform doesn't reach the SDK: it fails with `EOS.Result.NotConfigured` and logs one line that says to call `HPlatform.setup_eos_async()` first. The same happens after `EOS.Platform.PlatformInterface.release()`, with a line that says the platform was released. `HPlatform.is_ready()` tells whether the platform is set up. After a release nobody is logged in either: `HAuth.is_logged_in()` and `has_epic_account()` are `false`, though `HAuth.product_user_id` keeps its last value.

A call that needs a logged in player fails with `EOS.Result.InvalidUser` when nobody is logged in, and so does a call that needs an Epic account (friends, presence, the store, user info and the overlay's friends list) when the player has none. `HAuth.is_logged_in()` and `HAuth.has_epic_account()` tell which login the player has. Calls a dedicated server makes without a login, like creating a session, aren't blocked; the SDK decides whether the client policy allows them. Those are the session calls, achievement and leaderboard definitions, leaderboard records and other players' scores, title storage, a player's external accounts and the P2P settings. A client policy that allows them without a user lets a game call them before login, for example to show news from title storage. With a policy that needs a user they fail with `EOS.Result.InvalidUser` and log the same `no user is logged in` line as the other calls.

A call that takes a product user id, like `HStats.get_stats_async()`, `HAuth.get_external_accounts_async()` or `HLobby.invite_async()`, fails with `EOS.Result.InvalidParameters` when the id is not one: product user ids have 32 hexadecimal characters, like `HAuth.product_user_id`. EOS doesn't tell whether a well-formed id belongs to a player, so an invite to one that doesn't still succeeds. The calls that take an Epic account id, `HFriends.send_invite_async()`, `accept_invite_async()`, `reject_invite_async()`, `HPresence.get_presence_async()` and `HAuth.get_user_info_async()`, check it the same way. An Epic account id has the same form as a product user id, so a product user id passed to them reaches EOS, which treats it as an Epic account it doesn't know. The result depends on the call: `HFriends.send_invite_async()` fails with `NotConfigured`, and its log line says the id may not be an Epic account id; `accept_invite_async()` and `reject_invite_async()` fail with `FriendsNoInvitation`; `HPresence.get_presence_async()` and `HAuth.get_user_info_async()` fail with `NotFound`. Only the first one hints at the wrong kind of id, so when one of these fails for a player who exists, check that the id is an `epic_account_id` and not a `product_user_id`.

## Handle every failure in one place

Connect `HPlatform.operation_failed` once, in an autoload of your own, to log every failure or show a message:

```gdscript
extends Node

func _ready() -> void:
	HPlatform.operation_failed.connect(_on_operation_failed)


func _on_operation_failed(operation: String, result_code: EOS.Result) -> void:
	push_warning("%s failed: %s" % [operation, EOS.result_str(result_code)])
```

A call built on other calls reports once, under its own name: a failed `HMultiplayer.join_async()` emits `operation_failed` for `"HMultiplayer.join_async"`, not also for the lobby calls it made.

## Searches that find nothing

A search that finds nothing returns an empty array with `last_result` `EOS.Result.Success`, does not emit `operation_failed` and logs nothing at the error level. That holds for every `HLobbies.search_*` and `HSessions.search_*` call, including `search_by_lobby_id_async()` and `search_by_session_id_async()` for a lobby or session that doesn't exist. Check the size of the array:

```gdscript
func find_lobby(lobby_id: String) -> HLobby:
	var lobbies := await HLobbies.search_by_lobby_id_async(lobby_id)
	if lobbies.is_empty():
		if HLobbies.last_result == EOS.Result.Success:
			print("That lobby is gone")
		return null
	return lobbies[0]
```

## Results that aren't failures

Some results are normal. The rule: when a lookup asks for one thing that the game can't know exists before it asks, like a player's saved file, stat value or linked account, and it isn't there, that is not a failure. The call returns `null` (or an empty value), sets `last_result` to `NotFound`, logs only at the debug level and doesn't emit `operation_failed`. A cancel the game asked for is not a failure either. Check for these where you make the call:

| Call | Result | Means |
| --- | --- | --- |
| `HStorage.load_async()`, `load_bytes_async()`, `get_file_async()` | `NotFound` | The file doesn't exist yet, like the first time a player runs the game |
| `HStorage.load_title_file_async()` | `NotFound` | No Title Storage file has that name |
| `HStats.get_stat_async()` | `NotFound` | The player has no value for the stat yet |
| `HLeaderboards.get_user_rank_async()` | `NotFound` | The player has no rank on the leaderboard |
| `HSessions.get_session()` | `NotFound` | The player is in no session by that name, so it tells whether the player is in a match |
| `HAuth.get_external_account_by_type_async()` | `NotFound` | The player has no account of that type, like no Steam account |
| `HAuth.get_product_user_info_async()` | `NotFound` | The player has no external account, like after a Device ID login |
| `HMultiplayer.host_async()`, `join_async()`, `quick_join_async()` | `Canceled` | `HMultiplayer.leave_async()` or a logout stopped the call. It is logged at the info level |
| `HAuth.login_auto_async()` | | The attempt at the stored Epic login failed; it goes on to the next way to log in |

Asking for what is already so is not a failure either. Deleting or unregistering something that isn't there returns `true` with `last_result` `Success`, since it ends the way the game asked, and it is logged only at the debug level:

| Call | Returns `true` when |
| --- | --- |
| `HStorage.delete_async()` | The file doesn't exist |
| `HAuth.delete_device_id_async()` | The device has no device id |
| `HAuth.delete_persistent_auth_async()` | No Epic login is stored |
| `HSession.unregister_players_async()`, `register_players_async()` | The players weren't registered, or already were |
| `HLobby.leave_async()`, `destroy_async()`, `HMultiplayer.leave_async()` | EOS no longer has the lobby, for example because its owner destroyed it at the same moment |
| `HAuth.cancel_login_async()` | No login waits for the player |
| `HPresence.set_data_async({})`, `remove_data_async([])` | There is nothing to change |

A bad argument is still a failure, with an error line and `operation_failed`: an id that isn't one, or a name the game itself got wrong, like a stat name that isn't a stat of the product (`NotFound`, and the log names the missing stats). So are lookups of something the game should already have, like a lobby id it got from a search that is gone by the time it joins.

## Common results

| Result | Usual cause |
| --- | --- |
| `NotConfigured` | The platform isn't set up yet (`HPlatform.setup_eos_async()`) or was released, or the feature isn't available on this platform, like cloud saves without an encryption key |
| `AlreadyConfigured` | `HPlatform.setup_eos_async()` was called again after the platform was set up, for example when the scene that calls it is reloaded. Set up once, in an autoload, or check `HPlatform.is_ready()` first |
| `InvalidUser` | No player is logged in, or the call needs an Epic account and the player logged in without one. `HAuth.logout_async()` also fails with it when nobody is logged in. See [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) |
| `InvalidParameters` | An argument is empty or out of range, or a product user id is not one. The log says which |
| `NotFound` | The lobby, session, file or player doesn't exist, or the player isn't in that lobby |
| `InvalidState` | A login call while a player is logged in (call `HAuth.logout_async()` first to switch players), or the object can't be used for the call: an `HLobby` or `HSession` that emitted `left`, a member of such a lobby, or a search result the player hasn't joined, which can't be left or changed. `HLobby.rtc_send_data()` after `left` fails with `NotFound` instead |
| `AlreadyPending` | The same call is still running, or `HMultiplayer` already has a game |
| `Canceled` | The call was stopped before it finished, for example by `HMultiplayer.leave_async()` |
| `TimedOut`, `NoConnection` | The backend could not be reached. See [Application and network status](./initialization.md#application-and-network-status) |
| `TooManyRequests` | The game made too many calls in a short time. Wait before trying again |
| `AccessDenied`, `InvalidAuth` | The client policy doesn't allow the call, or the login is no longer valid |

Each guide lists the results of its own calls under **When a call fails**.

## Low-level calls

The `EOS.*` calls of the [low-level API](../api-reference.md) don't emit `operation_failed` or set `last_result`. They return an `EOS.Result`, a Dictionary with a `result_code`, or an `EOSGRequest` whose `completed` signal gives that Dictionary. On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only on success, unless the reference says a key is set on failure. `EOS.is_success()` and `EOS.result_str()` take either:

```gdscript
func query_ownership(catalog_item_id: String) -> void:
	var opts := EOS.Ecom.QueryOwnershipOptions.new()
	opts.catalog_item_ids = [catalog_item_id]
	var ret: Dictionary = await EOS.Ecom.EcomInterface.query_ownership(opts).completed
	if not EOS.is_success(ret):
		printerr("Query failed: ", EOS.result_str(ret))
```

When an Options object misses a field the SDK needs, the call also prints an engine error that names the field.

The low-level calls check little else: they pass your values to the SDK and return what it answers, and the SDK doesn't check everything either. Some examples:

- Ids go to the SDK as they are. `EOS.CustomInvites.CustomInvitesInterface.send_custom_invite()` with a `target_user_ids` entry that isn't a product user id returns `Success`.
- A value of another type is converted as Godot converts it. In `EOS.Stats.IngestStatOptions.stats`, an entry without `ingest_amount` ingests 0 and a String amount is read as a number.
- `EOS.RTCAudio.RTCAudioInterface.send_audio()` clamps samples outside the int16 range.
- `EOS.Logging.LoggingInterface.set_log_level()` returns `Success` for a category or level that doesn't exist.
- A session search by `set_target_user_id()` fails with a bare `InvalidParameters` on a dedicated server, as EOS runs it only for a logged in player.

The high-level calls check ids, types and ranges first and log what is wrong.

## Reference

- [HPlatform](../heos/hplatform.md), for `operation_failed`
- [Logging](./logging.md), for the plugin's and the SDK's logs
