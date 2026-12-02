# 11. Completion signals are emitted deferred

Status: Accepted, amended by `adr/0018-async-calls-return-requests.md`: completions are now the `completed` and `progressed` signals of the returned `EOSGRequest`, still emitted deferred

## Context

`heos/`, the sample and user code start an async EOS call and then `await` its signal (`query_leaderboard_ranks(opts)` followed by `await IEOS.leaderboards_interface_query_leaderboard_ranks_callback`). The SDK runs the completion delegate inside the call when it rejects a request up front: `EOS_Leaderboards_QueryLeaderboardRanks` with an empty `LeaderboardId` reports `EOS_InvalidParameters` before it returns. The signal was emitted before the `await` started, so the coroutine never resumed, and it stayed connected to take the result of the next request of that kind.

## Decision

Completion delegates emit their `IEOS` signal with `IEOS::emit_signal_deferred`, which queues `emit_signal` with `call_deferred`. A completion signal therefore always arrives after the call that started the request returns, at the next message queue flush. The generator does this for every async function (`adr/0009-generated-bindings.md`).

Notifications (`AddNotify*`), the logging callback, RTC events and the `EOSGMultiplayerPeer` signals are emitted immediately. They never fire inside the user's call, and log lines must not be lost when the game crashes or quits.

The exceptions are notifications whose SDK header says the delegate "may be called from a thread other than the one from which the SDK is ticking": `EOS_RTCData_AddNotifyDataReceived`, `EOS_RTCAudio_AddNotifyAudioBeforeSend` and `EOS_RTCAudio_AddNotifyAudioBeforeRender`. Emitting there would run GDScript handlers on an SDK thread, so they are emitted with `emit_signal_deferred` too, which queues the signal for the main thread.

## Consequences

- `call(); await IEOS.<name>_callback` works for every result, including errors reported immediately.
- Completion signals arrive later in the same frame than before, still in the order the SDK reported them.
- A new hand-written async binding must emit with `emit_signal_deferred`.
