# 12. IEOS owns the options of pending requests

Status: Accepted, amended by `adr/0018-async-calls-return-requests.md`: each entry also holds the `EOSGRequest` the call returned

## Context

An async binding hands the SDK a `ClientData` pointer and gets it back in the completion callback, where it reads the caller's `client_data` from the options object. Each binding kept the options alive by calling `reference()` before the call and `unreference()` in the callback. That had two gaps:

- The SDK runs almost no pending callback when the platform is released or shut down. A request still in flight at that point kept its options forever, and Godot reported leaked ObjectDB instances and scripts at exit. The exception is a request such as `DeleteCache`, whose completion `EOS_Platform_Release` delivers inline.
- A callback with a result that is not final (`EOS_OperationWillRetry`, see `EOS_EResult_IsOperationComplete`) is called again later. Every binding except `UpdateSession` dropped its reference on the first call, so a retried request read freed memory.

## Decision

`IEOS` keeps the options of every pending request in a table keyed by a request id, and the SDK gets that id as `ClientData`:

- `begin_request(options)` adds the entry and returns the id to pass to the SDK.
- `finish_request(client_data, result_code)` returns the options from a completion callback and removes the entry once `EOS_EResult_IsOperationComplete` says the result is final.
- `get_request(client_data)` returns them from callbacks that run during the request, such as file transfer data and progress.
- An upload (`EOS_PlayerDataStorage_WriteFile`) also keeps its bytes and how many it has sent in the entry: `begin_request(options, request, upload)` stores the bytes, and `next_upload_chunk(client_data, ...)` copies the next chunk into the SDK's buffer. The offset is not stored on the caller's options, so two writes started with one Options object cannot overwrite each other's progress.
- `drop_requests()` clears the table. `platform_interface_release` calls it after `EOS_Platform_Release`.

`platform_interface_create` also connects `detach_requests()` to `tree_exited` of the root window, which Godot emits in `SceneTree::finalize` after every node has exited. It keeps every entry but points it at one empty placeholder, which frees the caller's options there instead of in `~IEOS`. That matters because `~IEOS` runs after `ScriptServer::finish_languages()`. Freeing options whose `client_data` holds a GDScript lambda at that point can free the lambda's script from inside the lambda and abort on macOS (`adr/0010-drop-singleton-connections-at-teardown.md`). The entries stay registered because `~IEOS` releases the platform after that, and a completion `EOS_Platform_Release` delivers must still find its request instead of logging a null `client_data` error. `drop_requests()` clears them after the release.

A callback that finds no entry fails with an error instead of reading the pointer. The generator emits this pattern for every async function (`adr/0009-generated-bindings.md`).

## Consequences

- Quitting or releasing the platform with requests in flight frees their options. Their signals are not emitted, except a completion that the release itself delivers. At quit that completion reads the empty placeholder, so its `client_data` is null.
- Retried requests keep their options until the final callback, for every binding.
- A new hand-written async binding passes `begin_request(p_options)` as `ClientData` and reads it back with `finish_request` or `get_request`. It never casts `ClientData` to an object.
- `tests/session_retry/` covers retries for a session update and a leaderboard query, and a request left in flight at platform release or at quit.
