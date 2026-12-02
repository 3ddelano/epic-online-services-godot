# 18. Async calls return request objects

Status: Accepted

## Context

Async bindings reported their result through one `IEOS` signal per function (`lobby_interface_create_lobby_callback`). The caller started the call and awaited that signal, which also delivered the results of every other call of that function. `heos/` tagged each Options object with a unique `client_data` and skipped results until its own arrived (`HRequest`). Code that forgot to do that took the wrong result whenever two calls of the same function overlapped, and a call rejected before the platform existed emitted nothing, so the await never resumed. Results that are not final (`EOS_OperationWillRetry`) came through the same signal, so every caller had to filter them with `EOS.is_operation_complete`.

## Decision

Every async binding returns an `EOSGRequest`, a `RefCounted` with the signals `completed(result)` and `progressed(result)`, plus `is_done()` and `get_result()`:

- `var ret = await EOS.Lobby.LobbyInterface.create_lobby(opts).completed` returns that call's result and nothing else.
- A result that is not final (`EOS_EResult_IsOperationComplete` is false) is emitted as `progressed`, and the request keeps waiting. The final one is emitted as `completed` once, and `get_result()` returns it from then on.
- Both signals are emitted deferred (`adr/0011-deferred-completion-signals.md`), and the queued call holds the request, so `await call().completed` works even when the SDK completes the request inside the call.
- The pending request table (`adr/0012-pending-request-table.md`) keeps the request next to the options until the final result, so the caller does not have to keep it. `detach_requests()` swaps it for an empty placeholder at tree exit, which frees the caller's connections, such as lambdas, before Godot shuts down its script languages.
- When the interface handle is null, the binding returns a request already completed with `EOS_InvalidState`, and with `EOS_InvalidParameters` when a required Options handle is missing, so an await never hangs.
- `EOSGFileTransferRequest` extends `EOSGRequest`. `read_file` and `write_file` return it, and its `read_file_data`, `write_file_data` and `file_transfer_progress` signals replace the `IEOS` signals of the same callbacks.
- The `IEOS` completion signals, the Options field `client_data` and the result keys `client_data`, `success`, `pending` and `<wrapper>` (`lobby_search`) are removed. Notifications keep their `IEOS` signals, since nobody starts them per call.
- Code that followed every login without starting it (`EOSGRuntime` and the P2P packet mediator) listens to the `login_status_changed` notifications of Auth and Connect instead of the login callbacks.

## Consequences

- One result per request, no tagging, and no stale results from other calls of the same function.
- Breaking for 3.0: every `await IEOS.<name>_callback` becomes `await <call>.completed`. The update guide lists the changes.
- `tests/session_retry/` checks that a request and its options stay alive through retries and are freed after the final result, at platform release and at quit, on Linux as well as macOS.
