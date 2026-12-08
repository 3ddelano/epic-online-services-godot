# Logging

Two separate logs tell you what EOS and the plugin are doing:

| | The plugin's log (`HLog`) | The EOS SDK log |
| --- | --- | --- |
| Comes from | The `H*` autoloads and objects | The EOS SDK itself |
| Output | Printed to Godot's output | Emitted as `HPlatform.log_msg(msg)`; nothing is printed until you connect it |
| Level | `HLog.log_level`, an `HLog.LogLevel` | `HPlatform.set_eos_log_level(category, level)`, per `EOS.Logging.LogCategory` |
| Default | `INFO` | The SDK's own default, which includes `Info` and `Warning` messages |

## The plugin's log

The `H*` classes print what they do, like `2026-01-01 12:00:00 UTC [INFO] [HAuth] Logged into Epic Games Services`. Pick how much with `HLog.log_level`:

```gdscript
HLog.log_level = HLog.LogLevel.WARN
```

The levels, from least to most output, are `OFF`, `ERROR`, `WARN`, `INFO`, `DEBUG` and `VERBOSE`. `DEBUG` shows each step of a call, and `VERBOSE` also each lobby update: every setting, attribute and voice state that changed on an `HLobby` or its members. Sessions don't log their changes. `HLog.log_level` is shared by every `H*` class and can be changed at any time.

Player, lobby and session ids, like the player's product user id and Epic account id, are logged only at `DEBUG` and `VERBOSE`. Keep `INFO` or less in builds whose logs are shared.

## The EOS SDK log

The SDK logs what it sends to and receives from the backend, by category (`LogEOSAuth`, `LogEOSLobby`, ...). `HPlatform.log_msg` gets every message as an `HLogMessage` with its `category`, `level` and `message`:

```gdscript
func _ready() -> void:
	HPlatform.log_msg.connect(_on_eos_log_msg)
	if not await HPlatform.setup_eos_async():
		return
	HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Warning)
	HPlatform.set_eos_log_level(EOS.Logging.LogCategory.Lobby, EOS.Logging.LogLevel.Verbose)


func _on_eos_log_msg(msg: HLogMessage) -> void:
	if msg.level <= EOS.Logging.LogLevel.Error:
		push_error("%s | %s" % [msg.category, msg.message])
	else:
		print("%s | %s" % [msg.category, msg.message])
```

- `set_eos_log_level(category, level)` picks the level of one `EOS.Logging.LogCategory`, or of all of them with `AllCategories`. Set all first and then the ones you want to see more of. The levels are `Off`, `Fatal`, `Error`, `Warning`, `Info`, `Verbose` and `VeryVerbose`.
- Call it after `HPlatform.setup_eos_async()` (or `initialize_async()`). Before the SDK is initialized it fails with `EOS.Result.NotConfigured`.
- The SDK log can contain user and product ids. Keep it at `Warning` or `Error` in release builds.

See Epic's [Logging interface](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/logging-interface) page for what each level means.

## Printing results

`print()` and `str()` on an `H*` object show its class and public fields on one line. Enum values show their name, and long strings are shortened:

```gdscript
func print_owner(lobby: HLobby) -> void:
	print(lobby.get_owner())
	# HLobbyMember(last_result=Success, product_user_id="...", epic_account_id="...", display_name="...", attributes=[], rtc_state={...})
```

The text includes ids and display names, so don't put it in logs you share. `HCredentials` shows `client_secret` and `encryption_key` as `<hidden>`. In C#, `ToString()` on an `HObject` returns the same text.

## Errors without a log

Logs are for reading during development. To react to a failure in the game, use the return value, `last_result` and `HPlatform.operation_failed`; see [Error handling](./error-handling.md).

## Reference

- [HLog](../heos/hlog.md), [HLogMessage](../heos/hlogmessage.md) and [HPlatform](../heos/hplatform.md)
- The [Logging](../api/logging.md) interface of the low-level API
