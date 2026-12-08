# 28. A generated smoke test for every heos method

Status: Accepted

## Context

`scripts/conformance.py` checks every low-level binding, but nothing checked the `heos/` scripts. A hand-written probe of 75 `H*` calls found script errors, engine errors and failures that broke the reporting convention of ADR 0025, and it covered only the methods someone remembered to add.

## Decision

- `scripts/gen` writes `tests/heos_smoke/cases.json` from the parsed heos scripts: one case per public method of every autoload and class, with its required argument types and declared return type. A new method gets a case without anyone adding it.
- `scripts/heos_smoke.py` runs `tests/heos_smoke/run.gd` in a temporary project that holds a copy of the addon and only the autoloads `plugin.gd` registers, with `HOME` and the XDG directories in the temporary directory. It reads no credentials and no `sample/.env`, and leaves nothing on the machine.
- Each case runs three times: before the platform exists, after `HPlatform.setup_eos_async` with dummy credentials and no encryption key, without a login, and after `EOS.Platform.PlatformInterface.release()`. Required arguments get empty values: `""`, `0`, an empty typed array, `null` for `H*` objects, a new Options object, an empty `EOSG*` handle.
- A case passes when the call returns within 10 seconds (the whole run stops after 15 minutes), prints no `ERROR:` or `SCRIPT ERROR:` (only `m_internal` null errors from the empty handle the test passed are allowed), returns its declared type, and reports per ADR 0025: when it sets `last_result` to a failure, `HPlatform.operation_failed` fires exactly once with the method's own name (any name of the same class for a deprecated alias) and the same code; otherwise it doesn't fire.
- `tests/heos_smoke/manual.json` holds what the generator can't know: calls to skip with a reason (logins, hosting, deleting local state, network waits, the setup calls the test makes itself), argument overrides, expected return values, aliases that report under the method they forward to, the lookups that may return `NotFound` without `operation_failed` (the results that aren't failures in `docs/docs/topics/error-handling.md`), and expected failures grouped by the open issue that causes them. An expected failure that passes fails the run, so the list shrinks when a fix lands, and an entry that names no method fails it too.
- Every heos class with public fields must print them: `str()` on a new instance must not start with `<`, Godot's default `<RefCounted#id>`. The classes build the text with `object_string.gd` in their `_to_string()` (#541).
- The markers go to stderr with the engine errors, so the runner can tell which case printed each error.

## Consequences

- `python3 scripts/ci-axi all` and the Builds workflow's API and conformance job run it after the build.
- A heos fix that resolves an expected failure removes its entry from `manual.json` in the same PR.
- It checks types and the reporting convention, not behavior that needs a login, a second player or the network; the sample stays the integration test for those.
