# 8. Session retry test uses an SDK double

Status: Accepted

## Context

Issue #31 was a crash when EOS invoked the session update callback again after a non-final result (for example `EOS_OperationWillRetry`), after the options had been released. Reproducing it against Epic's backend needs an outage, which cannot be scripted.

## Decision

`tests/session_retry/` runs the compiled extension in a real Godot process against a test double of the SDK (`sdk_double.cpp`):

- The double delivers session update callbacks deterministically from `EOS_Platform_Tick` and never contacts Epic services.
- `run.py` generates no-op stubs for platform and session setup (`setup_stubs.cpp`). It copies their signatures from the installed SDK headers' `EOS_DECLARE_FUNC` declarations, so every stub has the exact ABI of the real function.
- Only a temporary copy of the extension framework gets the double. The real SDK is re-exported for pure helpers such as `EOS_EResult_IsOperationComplete`.
- `test.gd` drops its own reference to the update options right after the call (`options = null`), so the native asynchronous operation is the only owner. Each retry must still see the options, and the final callback must release them.

See `tests/session_retry/README.md` for how to run it.

## Consequences

- The test covers the native callback, Godot reference counting and the signals of the returned request. It does not cover real backend behavior.
- It runs on macOS and Linux x86_64. On macOS the double re-exports the real SDK (`install_name_tool`, `codesign`). On Linux it replaces `libEOSSDK-Linux-Shipping.so` and links a copy of the real SDK whose soname the runner renames.
