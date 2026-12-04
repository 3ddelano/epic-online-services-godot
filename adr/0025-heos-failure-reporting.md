# 25. How heos reports failures

Status: Accepted

## Context

The `H*` autoloads and objects reported failure in different ways. Most actions returned `bool`, `HAuth.logout_async`, `HStats.ingest_stat_async` and the `HP2P` setters returned an `EOS.Result`, searches returned `null`, other queries `{}` or `[]`. When a call returned `false` the game could not tell why: the result code only went to the log, which a player never sees.

## Decision

- Every `H*` autoload (`HPlatform`, `HAuth`, `HAchievements`, `HFriends`, `HStats`, `HLeaderboards`, `HLobbies`, `HP2P`, `HSessions`) and every `H*` object that calls EOS (`HLobby`, `HLobbyMember`) has `last_result: EOS.Result`. Every public call that talks to EOS sets it, to `EOS.Result.Success` when the call worked. A call that fails before reaching EOS sets the code that says why: `InvalidParameters` for a bad argument, `InvalidState` for a lobby that is no longer valid, `LobbyNotOwner` for an owner-only action.
- `HPlatform` has `signal operation_failed(operation: String, result_code: EOS.Result)`. It is emitted once for every failed public call, with the call's name (`"HLobby.update_async"`), so a game can show errors in one place.
- Actions return `bool`. Queries return their value: a typed object or `null`, or an array that is empty on failure, where `last_result` tells a failure from an empty result. No public call returns a raw `EOS.Result`. `HPlatform.initialize_async` and `HPlatform.set_eos_log_level` still return their `EOS.Result`, and `HP2P.get_port_range` and `get_packet_queue_info` still return Dictionaries with a `result_code`, until their own issues change them.
- One helper, `HUtil._report_result(source, operation, result_code, log_failure = false)` in `heos/hutil.gd`, sets `last_result` on `source`, emits `operation_failed` on failure and returns whether the call worked. With `log_failure` it also logs the failure with its result code, for calls that have no failure message of their own. It finds `HPlatform` at `/root/HPlatform` at runtime, so `hutil.gd` names no autoload or `H*` object and forms no script reference loop (ADR 0024).
- A public call that uses another public call's work calls a private version of it that returns a result code or takes the operation name, so a failure is reported once, under the name of the call the game made. `HAuth.login_anonymous_async` reports `"HAuth.login_anonymous_async"`, not `"HAuth.login_game_services_async"`.
- A call that copies several items and skips the ones it can't copy still succeeds; the skipped items are logged.

## Consequences

- New `H*` APIs follow this convention and use `HUtil._report_result`.
- `HAuth.logout_async`, `HStats.ingest_stat_async`, `HP2P.set_relay_control`, `HP2P.set_port_range` and `HP2P.set_packet_queue_size` return `bool` instead of `EOS.Result` (breaking, listed in the update guide).
- `last_result` is shared by every call on the same autoload or object, so a game that runs two calls on one autoload at the same time must read it right after each `await`, before the next call finishes.
- `operation_failed` is not emitted for failures that come from SDK notifications, such as an automatic login refresh, or from work `HLobbies` does in the background, like filling in member names. Those are still logged and, for logins, emit `HAuth.login_error`.
