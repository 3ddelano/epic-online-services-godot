# 25. How heos reports failures

Status: Accepted

## Context

The `H*` autoloads and objects reported failure in different ways. Most actions returned `bool`, `HAuth.logout_async`, `HStats.ingest_stat_async` and the `HP2P` setters returned an `EOS.Result`, searches returned `null`, other queries `{}` or `[]`. When a call returned `false` the game could not tell why: the result code only went to the log, which a player never sees.

## Decision

- Every `H*` autoload (`HPlatform`, `HAuth`, `HAchievements`, `HFriends`, `HStats`, `HLeaderboards`, `HLobbies`, `HP2P`, `HSessions`) and every `H*` object that calls EOS (`HLobby`, `HLobbyMember`) has `last_result: EOS.Result`. Every public call that talks to EOS sets it, to `EOS.Result.Success` when the call worked. A call that fails before reaching EOS sets the code that says why: `InvalidParameters` for a bad argument, `InvalidState` for a lobby that is no longer valid, `LobbyNotOwner` for an owner-only action.
- `HPlatform` has `signal operation_failed(operation: String, result_code: EOS.Result)`. It is emitted once for every failed public call, with the call's name (`"HLobby.update_async"`), so a game can show errors in one place.
- Actions return `bool`. Queries return their value: a typed object or `null`, or an array that is empty on failure, where `last_result` tells a failure from an empty result. No public call returns a raw `EOS.Result`. `HPlatform.initialize_async` and `HPlatform.set_eos_log_level` still return their `EOS.Result`, and `HP2P.get_port_range` and `get_packet_queue_info` still return Dictionaries with a `result_code`, until their own issues change them.
- One helper, `HUtil._report_result(source, operation, result_code, log_failure = true)` in `heos/hutil.gd`, sets `last_result` on `source`, emits `operation_failed` on failure and returns whether the call worked. It also logs the failure as one error line, `<operation> failed: result_code=<result>`, so every failed call leaves a line in the log under the name `operation_failed` gives it. A call that has already logged its own `<operation> failed: <reason>` line, like the setup and login guard (ADR 0030), passes `log_failure = false`. Lines logged before it, by the steps of the call, may say which step failed and do not start with `<operation> failed`. The heos smoke test (ADR 0028) checks that each failure it sees logs exactly one line starting with `<operation> failed`. It finds `HPlatform` at `/root/HPlatform` at runtime, so `hutil.gd` names no autoload or `H*` object and forms no script reference loop (ADR 0024).
- A public call that uses another public call's work calls a private version of it that returns a result code or takes the operation name, so a failure is reported once, under the name of the call the game made. `HAuth.login_anonymous_async` reports `"HAuth.login_anonymous_async"`, not `"HAuth.login_game_services_async"`.
- A call that copies several items and skips the ones it can't copy still succeeds; the skipped items are logged.
- A search that finds nothing is not a failure: it returns an empty array with `Success`. EOS answers `NotFound` for a lobby or session id search with no match, and the `HLobbies` and `HSessions` searches turn that into an empty result, so every search reports no match the same way.
- A call that takes a product user id checks it before calling EOS and fails with `InvalidParameters` when it isn't 32 hexadecimal characters. `EOS_ProductUserId_IsValid` can't do it: it is true for any id made from a string, so EOS would accept the id and answer `Success` with nothing, or send an invite nobody gets.

## Consequences

- New `H*` APIs follow this convention and use `HUtil._report_result`.
- `HAuth.logout_async`, `HStats.ingest_stat_async`, `HP2P.set_relay_control`, `HP2P.set_port_range` and `HP2P.set_packet_queue_size` return `bool` instead of `EOS.Result` (breaking, listed in the update guide).
- `last_result` is shared by every call on the same autoload or object, so a game that runs two calls on one autoload at the same time must read it right after each `await`, before the next call finishes.
- `operation_failed` is not emitted for failures that come from SDK notifications, such as an automatic login refresh, or from work `HLobbies` does in the background, like filling in member names. Those are still logged and, for logins, emit `HAuth.login_error`.
