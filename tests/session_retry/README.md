# Session update retry regression (#31)

This test runs the **compiled EOSG extension inside a real Godot process**.
A test-only replacement SDK delivers session-update callbacks deterministically
from `EOS_Platform_Tick`. It exercises the public native update method, its actual
C++ callback, Godot reference counting, and the signals of the returned `EOSGRequest`.

It does **not** reproduce an Epic backend outage or HTTP 503. Platform and session
setup are test doubles; no credentials or network calls are needed. The real SDK
is re-exported for utility functions, including `EOS_EResult_IsOperationComplete`.
Only a temporary copy of the extension framework receives the SDK replacement.

## Run (macOS or Linux x86_64)

Requires the EOS SDK, Python 3, a built extension, and Xcode command-line tools on macOS or g++ on Linux. On Linux the double takes the place of `libEOSSDK-Linux-Shipping.so` and loads a renamed copy of the real SDK for everything it does not replace:

```sh
scons dev_build=yes
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot
```

The script drops its strong references to the update options and to the returned
request before the first callback. Each retry must keep both alive and emit
`progressed` with result 19. The final callback must release both, preserve the
payload, and emit `completed` exactly once. A leaderboard ranks query runs alongside it with
the same expectations, covering the shared request tracking in `IEOS`.

It then starts one more ranks query, connects a lambda to its request and leaves
it in flight. Like the real SDK, the double completes that request while the
platform is released. By default the test releases the platform, which must
deliver that completion once and free the options. With `--pending quit` it
quits instead: the options and the request must be freed before Godot shuts down its script
languages, and the completion that arrives during release at teardown must not
log an error, leak or crash. In headless mode, exit status is nonzero on a failed assertion,
engine error, leak warning at exit, missing PASS marker, crash, or timeout.

Additional cases:

```sh
# Retry then terminal failure (EOS_NoConnection).
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --result 1
# Direct success, direct failure, and cancellation.
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --retries 0
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --retries 0 --result 1
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --result 17
# Quit with a request still in flight.
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --pending quit
# Keep the actual test output visible in a Godot window for a screenshot.
python3 tests/session_retry/run.py --godot /Applications/godot43.app/Contents/MacOS/Godot --show
```

For debugging the original crash, `--unsafe-replay` skips the early lifetime
assertion and lets the next callback access the released options. Run that mode
only in this disposable test project. The normal regression fails cleanly before
accessing freed memory.
