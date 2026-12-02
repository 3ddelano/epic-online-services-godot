# 16. File transfer requests emit their own signals

Status: Accepted, amended by `adr/0018-async-calls-return-requests.md`: the `IEOS` transfer signals are gone, and `EOSGFileTransferRequest` extends `EOSGRequest`

## Context

`PlayerDataStorage.read_file`, `PlayerDataStorage.write_file` and `TitleStorage.read_file` return an `EOSGFileTransferRequest`, but their data, progress and completion callbacks were only emitted as `IEOS` signals. Code running several transfers had to match every payload to its transfer by `client_data` or `filename`.

The SDK runs the completion delegate inside `ReadFile`/`WriteFile` when it rejects a request up front, for example an empty filename, and then returns a null handle. A wrapper created from the returned handle would not exist yet when that completion runs, and there would be no handle to wrap.

## Decision

`EOSGFileTransferRequest` has the signals `read_file_data`, `write_file_data`, `file_transfer_progress` and `completed`, with the same Dictionary as the matching `IEOS` signal. The `IEOS` signals are unchanged.

- The binding creates the wrapper before calling `ReadFile`/`WriteFile` and stores it next to the options in the pending request entry (`adr/0012-pending-request-table.md`). The handle is set on it after the call returns. A completion delivered inside the call therefore finds the wrapper.
- `read_file` and `write_file` always return the wrapper. For a request the SDK rejected up front, the wrapper has no handle, so `cancel_request`, `get_file_request_state` and `get_filename` fail with an error; `completed` reports the result.
- The wrapper signals are emitted deferred (`adr/0011-deferred-completion-signals.md`), right after the `IEOS` signal of the same callback. The queued call holds a reference to the wrapper, so it is emitted even if the entry was removed and nothing else references the wrapper.
- The entry keeps the wrapper alive until the final completion, so `read_file(options).completed.connect(...)` works without keeping the returned request. `detach_requests()` drops the wrapper with the options at tree exit, and `drop_requests()` at platform release.

## Consequences

- Each transfer can be followed on its own request object, including errors reported immediately.
- `read_file` and `write_file` no longer return null when the SDK rejects the request.
- A request still in flight at quit or platform release does not emit `completed`, like the `IEOS` signal.
