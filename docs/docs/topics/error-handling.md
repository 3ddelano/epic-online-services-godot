# Error handling

Every online call can fail: the player isn't logged in, the network is down, a lobby is full. The high-level API reports every failure the same way, so you can check one call where it matters and show the rest from one place.

## How a call reports a failure

- It returns `false` (actions), `null` (a query for one object) or an empty array (a query for a list).
- The autoload or object that made the call stores why in `last_result`, an `EOS.Result`. It is `EOS.Result.Success` after a call that worked. `HLobby`, `HLobbyMember` and `HSession` have their own `last_result`; the `H*` autoloads have one each.
- `HPlatform.operation_failed(operation, result_code)` is emitted once, with the call's name, like `"HLobbies.create_lobby_async"`.

Read `last_result` right after the call, before awaiting anything else, since the next call on the same object replaces it:

```gdscript
func create_match() -> void:
	var lobby := await HLobbies.create_lobby_async({max_members = 4})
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

## Results that aren't failures

Some results are normal and are not reported through `operation_failed`. The call still returns `null` and sets `last_result`, so check for them where you make the call:

| Call | Result | Means |
| --- | --- | --- |
| `HStorage.load_async()`, `load_bytes_async()`, `get_file_async()` | `NotFound` | The file doesn't exist yet, like the first time a player runs the game |
| `HStats.get_stat_async()` | `NotFound` | The player has no value for the stat yet |
| `HLeaderboards.get_user_rank_async()` | `NotFound` | The player has no rank on the leaderboard |
| `HAuth.login_auto_async()` | | The attempt at the stored Epic login failed; it goes on to the next way to log in |

## Common results

| Result | Usual cause |
| --- | --- |
| `NotConfigured` | The platform isn't set up yet (`HPlatform.setup_eos_async()`), or the feature isn't available on this platform |
| `InvalidUser` | No player is logged in, or the call needs an Epic account and the player logged in without one. See [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) |
| `InvalidParameters` | An argument is empty or out of range. The log says which |
| `NotFound` | The lobby, session, file or player doesn't exist, or the player isn't in that lobby |
| `InvalidState` | The object can't be used any more, like an `HLobby` that emitted `left` |
| `AlreadyPending` | The same call is still running, or `HMultiplayer` already has a game |
| `Canceled` | The call was stopped before it finished, for example by `HMultiplayer.leave_async()` |
| `TimedOut`, `NoConnection` | The backend could not be reached. See [Application and network status](./initialization.md#application-and-network-status) |
| `TooManyRequests` | The game made too many calls in a short time. Wait before trying again |
| `AccessDenied`, `InvalidAuth` | The client policy doesn't allow the call, or the login is no longer valid |

Each guide lists the results of its own calls under **When a call fails**.

## Low-level calls

The `EOS.*` calls of the [low-level API](../api-reference.md) don't emit `operation_failed` or set `last_result`. They return an `EOS.Result`, a Dictionary with a `result_code`, or an `EOSGRequest` whose `completed` signal gives that Dictionary. `EOS.is_success()` and `EOS.result_str()` take either:

```gdscript
func query_ownership(offer_id: String) -> void:
	var opts := EOS.Ecom.QueryOwnershipOptions.new()
	opts.catalog_item_ids = [offer_id]
	var ret: Dictionary = await EOS.Ecom.EcomInterface.query_ownership(opts).completed
	if not EOS.is_success(ret):
		printerr("Query failed: ", EOS.result_str(ret))
```

When an Options object misses a field the SDK needs, the call also prints an engine error that names the field.

## Reference

- [HPlatform](../heos/hplatform.md), for `operation_failed`
- [Logging](./logging.md), for the plugin's and the SDK's logs
