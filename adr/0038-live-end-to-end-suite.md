# 38. A live end-to-end behaviour suite

Status: Accepted

## Context

`scripts/conformance.py` and `scripts/heos_smoke.py` run without a login, so they only cover failure paths. What the plugin does against Epic's backend (a lobby found by search, a kick reaching the other player, an RPC split over several P2P packets) was checked twice by agents with throwaway headless scripts, which were not kept, and through the sample's UI with the `verify-eosg` skill, which is slow and needs someone to drive it.

## Decision

`python3 scripts/e2e` runs behaviour scenarios against the real backend and writes a report. It is run by hand: it needs `sample/.env`, the network and several seconds per scenario, so `scripts/ci-axi` and CI do not run it.

### Scenarios

- A scenario is one GDScript file, `tests/e2e/scenarios/<feature>/<name>.gd`, that extends `tests/e2e/scenario.gd` and tests one behaviour.
- Its metadata is constants in the script: `TITLE`, `PLAYERS` (player name to `"device"`, `"fresh"` or `"epic"`), `COVERS`, and optionally `TIMEOUT` (seconds, default 120), `SIGN_IN` (default `true`), `LEAVES`, `EXPECTED_ERRORS` (regular expressions) and `PLATFORMS`. The runner reads them from the source without starting Godot, so they are JSON-compatible literals: double-quoted strings, no trailing comma, no expression. One file holds the behaviour and what it needs, and the unit tests can check every scenario on a machine with no Godot.
- The script has one function per player, named after the player. The steps are calls: `given(text)` and `when(text)` open a step, `check(condition, detail)` fails the open step, `then(text, condition, detail)` and `then_equal(text, actual, expected)` record a check, `then_done(text, finished, source)` and `done(finished, source)` check a call that returns `true` and report the `last_result` of `source` when it did not, and `then_eventually(text, probe, timeout_s, detail)` polls a probe (which can await) until it returns `true`. Every step lands in the result with its text, player, status, expected and actual value, and time, so the report reads as behaviour. The step texts carry the meaning, since the repo has no comments (ADR 0001). A step's time runs until the next step starts.
- The documented failure convention has its own checks. `then_failed(text, returned_failure, source, operation, result)` passes when the call returned its failure value, `source.last_result` is `result` and `HPlatform.operation_failed` was emitted exactly once, as `operation` with `result`, since the last such check (`forget_failures()` starts the count again). `then_quiet(text, condition, source, result)` is for expected empty results, like a missing file: `last_result` is `result` and nothing was reported. `then_no_failures(text)` checks that nothing was reported since the last such check, for example after two players leave a game at the same moment.
- `own_log()` returns what the player's process printed so far, read from the log file the runner writes, so a scenario can check what the plugin logs (ids only at the debug level, which stat a `NotFound` names). Godot's editor binary flushes each print.
- `known_issue(issue, text, works)` marks a step that shows an open addon bug. It passes while `works` is false and fails once it is true, like a listed failure in `tests/heos_smoke/manual.json`, so the PR that fixes the bug turns it into a normal check. An engine error the bug prints goes in `EXPECTED_ERRORS`. The summary and the report list the known issues that still show, so a run tells which open bugs it saw.
- A failed check does not stop the function. The scenario returns where going on makes no sense (`if not check(...): return`).
- `cleanup(text, action)` registers an undo. The cleanups run last in, first out, when the player's function returns, after a failure, after a script error and at the time limit, each with a 20 second limit. A cleanup that fails is listed in the report.
- With `SIGN_IN` on, the base class sets the platform up with the sample's credentials (`Env`) and signs the player in before its function runs, as a recorded Given step. A `"device"` or `"fresh"` player signs in with `HAuth.login_anonymous_async`, an `"epic"` player with `HAuth.login_devtool_async`. Every player's cleanup signs out, and a `"fresh"` player's also deletes its device id.
- `skip(NEEDS_PORTAL_SETUP, reason)` ends a scenario as skipped when the product lacks what it needs (no achievements, no such stat, Kids Web Services off).
- What cannot be automated is listed in `tests/e2e/manual.json` with the reason, and shows in the report as `manual`.

### Players

- The runner starts one headless Godot per player on the sample project, with `tests/e2e/player.gd` as the main loop script, so the sample's autoloads and `sample/.env` are used as they are and nothing is added to `sample/`. Scripts outside the project load by absolute path, so the scenarios have no `class_name` and extend the base class by relative path.
- Each player gets its own `HOME`, XDG, `APPDATA` and `USERPROFILE` directories, so the sample's `user://` files never mix and each player has its own device id.
- A `"fresh"` player's directories are in the run's temporary directory, so it is a new product user every time. Use it only where the behaviour needs a player with no history: an achievement unlock, deleting a device id.
- A `"device"` player's directories are a slot in `~/.cache/eosg-e2e/players/` (`EOSG_E2E_PLAYERS` overrides it) that later runs use again, so it keeps its device id and product user. Epic limits how fast one machine can create and delete device ids: the first version made a new one for every player, and after about fifty in half an hour `EOS_Connect_CreateDeviceId` took from 37 seconds to over three minutes while the SDK retried, and then failed with `UnrecognizedResponse`, which timed out most scenarios. A full run now creates three and deletes three. A slot is leased to one scenario at a time with a lock file, like an Epic account, and a new slot is made when all are busy. Deleting the directory only means the next run creates the players again.
- Players of one scenario coordinate through files in a directory they share: `publish(key, value)` writes a small JSON file atomically, `receive(key, timeout_s)` waits for it. A barrier is a published key without a value, and `published(key)` tells whether one is there without waiting. Files were chosen over a socket because they need no server in the runner, work the same on every platform, and can be read after a failure.
- A player that ends early (a failed or timed out step, a skip) publishes a stop key, so the others stop waiting, clean up and exit. The runner publishes it too when a player's process dies or prints a script error.

### Epic accounts

- Epic accounts come from the Dev Auth Tool on `localhost:4545` (`scripts/devauth` on Linux). Their credential names are given with `--accounts a,b` or `EOSG_E2E_ACCOUNTS`. The runner never picks credentials on its own: the port can be probed, but the real Dev Auth Tool cannot list its credentials, and a machine can hold accounts that another session is using.
- An account is leased to one scenario at a time, so it is never logged in by two processes of a run. A scenario whose accounts are in use does not hold one of the `--jobs` workers: the worker takes the next scenario that can start, so the scenarios without an Epic account run beside the ones that queue for the two accounts. A lock file per account in the system's temporary directory (`eosg-e2e-leases/`) keeps two runs on one machine from using the same account; an account another live run holds is left out.
- A scenario that needs more Epic accounts than the run has, or any when nothing listens on the port, is skipped with that reason. Scenarios without an `"epic"` player run with no account.

### Statuses

- `passed`.
- `failed`: a check was wrong, a player's log has an engine or script error that `EXPECTED_ERRORS` does not match, or a player ended without a result.
- `timed out`: a `then_eventually` ran out, the scenario hit its `TIMEOUT`, or a call checked with `then_done` or `done` failed with `TooManyRequests`, `TimedOut`, `UnrecognizedResponse` (what the SDK returns when Epic throttles device id calls), `ServiceFailure` or `NoConnection`. Search indexes lag a few seconds and stats can read stale, so waits poll with a limit, and a run that only timed out exits with 3 instead of 1.
- `skipped`, with one of: needs Epic accounts, Dev Auth down, needs portal setup, needs another platform, needs two Epic accounts that are friends (`given_friends_with()` checks it, so a run given accounts that are not friends skips those scenarios instead of failing them).
- `manual`.

A failure wins over a timeout, which wins over a skip.

### Safety

- No player is a real one: device players exist only for this suite, and the Epic accounts are the developer accounts named on the command line.
- Permanent changes that need a player without history (an unlocked achievement, a deleted device id) happen on `"fresh"` players, which are new for every run. Stat increments land on a reusable device player.
- Bucket ids, attribute values, file names and display names start with the run id (`e2e-` and six hex digits) and the scenario's number.
- Scenarios with Epic accounts only read, or restore what they change (presence text).
- Each scenario declares what it has to leave behind in `LEAVES`, and the report adds a throwaway product user per fresh player that signed in and each reusable device player the run created. The report lists the total under "What this run leaves at Epic".
- The runner only ends processes it started.

### Report and privacy

- A run writes `report.json` and a self-contained `report.html` (inline CSS, no script, no external asset) to `.verification/e2e/<timestamp>/`, which is gitignored, and prints a short TOON summary like `ci-axi`. `--keep-logs` adds every player's Godot log.
- Nothing leaves the temporary directory unmasked. One masker rewrites the report, the summary and the kept logs: every value in `sample/.env`, every 32-digit hex id (product user, Epic account, lobby, session and portal ids all have this form), longer hex strings, JWTs, values after `token`, `secret` or `code`, email addresses, IP addresses, the home directory, the user name, the host name, and the display names of the Epic accounts (taken from each player's result and, where `scripts/devauth` is installed, from its list). The raw logs are deleted with the temporary directory.
- Scenarios never put an id or a name in a step text; masking is the second line of defence.

### Coverage

- `COVERS` names the public `H*` methods a scenario exercises, as in `tests/heos_smoke/cases.json` (`HLobbies.create_lobby_async`), and low-level methods as `EOS.<Class>.<Interface>.<method>`. A name that is in neither list fails the run and the unit tests.
- The report lists every public `H*` method no scenario covers, from the generator's list, so the gap shrinks visibly as scenarios are added.

## Consequences

- The unit tests (`tests/e2e/test_e2e.py`, run by `ci-axi` and the Lint workflow) check, without Godot or credentials: every scenario's metadata, that each player has its function, the coverage names, the masking, the account leasing, and the report built from a canned result.
- `scripts/check_gdscript_types.py` also checks `tests/e2e/`.
- The constants must stay JSON-compatible, which GDScript's trailing commas and `&"names"` are not.
- A scenario's constant cannot reuse a name the base class defines (`DEVICE`, `EPIC`, `PASSED`, `FAILED`, `TIMED_OUT`, `STOPPED`, ...): GDScript rejects it when the script loads, and the scenario fails with that error.
- Each fresh player leaves a product user without a device id at Epic. Nothing in the SDK deletes a product user.
- A scenario with a `"device"` player cannot assume the player has no stats, achievements or files from earlier runs; what it creates is named after the run and removed.
- Runs repeated back to back can still reach the device id limit: with eight device id calls per run the fifth run in a row did, with six the eighth. The scenarios with fresh players then show as `timed out` in the sign-in step, not as failed, and pass again some minutes later. Their `TIMEOUT` is 240 seconds to leave room for the SDK's retries.
- Device ids are isolated by the private directories on Linux. Where the SDK keeps the device id outside them (the macOS keychain, the Windows registry), two device players on one machine would be the same user; that has to be checked on those platforms before the two-player scenarios are trusted there.
- A platform is created once per process, so each setup variant (no encryption key, a server client, a short network timeout, credentials from the Project Settings) is its own scenario with `SIGN_IN` off.
- A dedicated server is a player with `SIGN_IN` off that sets `HPlatform.is_server` and uses the `SERVER_CLIENT_ID` and `SERVER_CLIENT_SECRET` of `sample/.env`; it never signs in.
- `auth/cancel_portal_login` starts a real Account Portal login. It runs on Linux only, where it first removes the desktop session from its own environment and sets `BROWSER=true`, so `xdg-open` cannot open a browser window. On Windows and macOS the SDK would open the player's browser on every run.
- Reusable device players keep what earlier runs gave them: a `SUM` stat grows with every run, so an achievement with a threshold on it unlocks at some point. Scenarios with device players accept both states and put unlocks they need on `"fresh"` players.
- Scripted walks of the sample's missions fit the same runner: a walk is a scenario whose player loads `Main.tscn` and drives it (`adr/0039-mission-walks-in-the-end-to-end-suite.md`).
