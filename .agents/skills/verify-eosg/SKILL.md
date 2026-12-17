---
name: verify-eosg
description: Launch, control and verify the EOSG Godot sample app (sample/, macOS, Linux or Windows desktop, 1 to 4 instances) through real UI input, with screenshots and logs as evidence. Use after changing src/, eos.gd, heos/ or sample/, when reproducing a bug end to end, or whenever you need proof that the plugin works in a running game rather than just compiles.
---

# verify-eosg

`scripts/eosg` drives the real sample project. It launches Godot with a harness
(`harness/verify_tree.gd`, loaded via `--script`) that loads `Main.tscn` exactly like a normal
run, autoloads included, and accepts commands over a per-instance file queue. Clicks and key
presses are injected with `Input.parse_input_event`, so they go through Godot's normal
hit-testing, focus and signals. Nothing in `sample/` or the plugin is modified.

The commands themselves (find a control, click, type, select, scroll, wait, screenshot) live in
`harness/ui_driver.gd`. The scripted mission walks of the live suite (`python3 scripts/e2e
--kind walks`, `tests/e2e/walks/`) call the same driver in process, so run them after changing
it. Use the walks for regression and this skill for exploring and for evidence.

Run every command from the repo root. Alias for brevity:

```sh
E=.agents/skills/verify-eosg/scripts/eosg
```

`$E` with no arguments is the doctor: Godot version, build freshness, `sample/.env`, import
state, Dev Auth Tool port, every instance with its state, and the evidence folder. Run it first,
and again whenever anything looks off. Exit 4 means the environment is broken.
`$E <cmd> --help` gives the flags for one command.

## Launch

```sh
$E start host                      # ready = harness answers + log shows "EOS SDK Version:"
$E start host --devuser=<cred>     # also logs in via the Dev Auth Tool; ready = logged_in
$E start client --devuser=<cred2>  # second instance, next window quadrant
```

- Rebuilds with `scons dev_build=yes` first if any file in `src/` is newer than the platform's
  debug library (log in the evidence folder). Pass `--no-build` when someone else is mid-edit in `src/`.
- Runs `--headless --import` if `sample/.godot/` is missing, or if a script declaring a
  `class_name` is newer than Godot's global class cache (otherwise new classes fail to parse).
- Idempotent: starting a running instance reports its state and changes nothing.
- `--devuser` fails fast with `devauth_down` if nothing listens on `localhost:4545`. On macOS,
  only the user can fix that: run the EOS Dev Auth Tool, log in, and name a credential. On Linux,
  the headless service from `scripts/devauth` serves the same port; see "Dev Auth on Linux".
- Fails with `crashed`, `eos_setup_failed`, `login_error` or `not_ready`, each with the log
  lines that explain it.

## Control

Targets are a ref from `snapshot` (`@e12`, stable for the node's lifetime), an absolute path
(`/root/Main/...`), or a unique node-path suffix (`Stops/sign_in`, `"Credential name/Input"`).
Prefer path suffixes in anything you write down; refs are for the current session. Only `@e<N>`
is read as a ref, so generated node names such as `@CheckBox@24` work as targets too.

The sample is a list of missions (`sample/missions/catalog.gd`). In the sidebar, each chapter's
header is `<chapter>/Header` and each mission is `Stops/<mission>`; only the current chapter is
expanded. On the mission page, each step is a node named after its id under `Steps/`, its
buttons are named after their text (`"Create lobby"`), and each input is `<field label>/Input`.
`--mission=<id>` after `--` opens a mission at start, and the second instance you start is
Player 2: it follows Player 1 into two-player missions.

The layout follows the window width in points: wide (1100+), medium (720 to 1100, Activity in a
bottom sheet) and compact (under 720: `MenuBtn` opens the missions drawer, `ActivityBtn` the
sheet, and `DockButton` runs the current step's main action). The default 1920x1080 display
gives 960x540 windows, so the medium layout. For phone-sized windows, run your own display at
twice the size, for example `Xvfb :78 -screen 0 780x1688x24` and `EOSG_DISPLAY=:78` (390x844
windows), and `Xvfb :77 -screen 0 2560x1600x24` for 1280x800 wide ones. Pass
`--godot-arg=--theme=dark` to check the dark theme, and `--godot-arg=--no-link` on both instances
to test pairing through EOS instead of the same-machine link.

```sh
$E snapshot host                                   # visible buttons, inputs, labels with refs
$E snapshot host --root MissionPage --full         # subtree, untruncated, with node paths
$E click host Stops/sign_in                        # open a mission from the sidebar
$E get host Method/Input                           # full detail incl. items, rect, children
$E select host Method/Input "Dev Auth Tool"        # opens the popup by click, arrows, Enter
$E type host "Credential name/Input" "user1" --clear  # click to focus, select all, Backspace, keys
$E click host "Sign in" --shot sign-in --wait-text "Signed in"
$E type host "Amount/Input" "102" --clear --submit  # SpinBox: types into its LineEdit, Enter applies
$E key host Escape
$E scroll host MissionPage/Scroll --to @e23         # mouse wheel until the target is fully visible
$E scroll host MissionPage/Scroll --down 2          # or a fixed number of notches (--up N)
$E wait host --text "Failed" --timeout 30
$E wait host --log "User display name" --new       # log lines since the last action
$E screenshot host after-login
$E logs host --grep "ERROR|Failed" --tail 20
```

- Action commands (`click`, `type`, `select`, `key`) accept `--shot LABEL` (before and after
  screenshots) and `--wait-visible/--wait-hidden/--wait-text/--wait-log` to observe the effect
  in the same call.
- A `click` or `type` reply has `removed: true` when the action took the target out of the tree,
  like "Start over" rebuilding the mission page.
- `click` refuses with `occluded` when another control is on top of the target's center, with
  `clipped` when the target is scrolled out of view in a ScrollContainer (use `scroll --to`),
  and with `not_visible`/`offscreen` when the user could not click it either. Do not work around
  these; they are findings.
- Controls inside popups and other embedded windows are clicked like any other control.
- Window coordinates (`point` in replies) include the letterbox bars a resized window adds;
  screenshots show only the game viewport, so they can be offset from `point` by the bar size.
- `snapshot` flags: `disabled`, `pressed`, `focused`, `selected=N`, `value=X`, `zero_size`
  (laid out with no area, so the user cannot see it), `offscreen`.

## Evidence

Every session writes to `.verification/eosg/<YYYYmmdd-HHMMSS>/` (gitignored):
`<instance>.log` (stdout and stderr), numbered PNG screenshots, and `transcript.jsonl` (every
command and harness reply). Look at screenshots with the Read tool; they are the viewport
exactly as rendered.

`start` passes `--anonymize` to the sample, which shows "Player 1", "Player 2" instead of
display names; `start --show-names` turns that off for a check that needs the real names.
Screenshots for a PR, issue or anything else shared: keep the names hidden and leave
**SDK log** off in the Activity panel (its messages can include names and ids). Look at
every shared screenshot before posting it and make sure no client, product, sandbox or
deployment id, Epic or product user id, or display name is visible.

Proof standards:
- Drive the real user path: the controls a player would click, in the order they would. Never
  call scripts, setters or signals directly, and never use `--devuser` to prove the login UI.
- Capture the action and the resulting state: `--shot` on the action, plus a `wait`, `get` or
  `snapshot` that shows the new state.
- Check side effects, not just the screen: the log line from the plugin (`$E logs --new`), the
  second instance seeing the first (lobby member, P2P packet), the value after a re-query.
- Report what the screenshot shows. A test that passed with a visibly broken UI is a failure.

## Dev Auth on Linux

Epic ships the Dev Auth Tool only for Windows and macOS. On Linux, `scripts/devauth` serves the
same `localhost:4545/<cred>/exchange_code` endpoint and keeps its own Epic sessions refreshed
(`adr/0015-headless-dev-auth-service.md`). One-time setup per machine:

```sh
python3 scripts/devauth install                      # systemd user service, survives reboots
python3 scripts/devauth add user1                    # browser login: paste the eossdkauth?code= URL
python3 scripts/devauth import user1 user2 --from http://localhost:14545   # or copy from a Mac's tool
python3 scripts/devauth list                         # names, accounts, expiry, status
```

`import` needs the Mac's Dev Auth Tool reachable, for example through
`ssh -R 14545:localhost:4545 <linux-host>` run on the Mac. It creates new sessions; the Mac's
credentials keep working. A credential shown as `invalid` needs `add` or `import` again.
Service logs: `journalctl --user -u eosg-devauth`.

## Cleanup

```sh
$E stop host          # or: $E stop --all
```

Sends `quit`, which raises the same `WM_CLOSE_REQUEST` as closing the window (so `Main.gd`
leaves the P2P match and the pairing lobby, shuts EOS down and quits), then SIGTERM and SIGKILL
only to the PID this tool started, verified by its command line. Never kill Godot by name: the user may have the editor or their own game open.
Stopping the last instance closes the session and removes `.verification/eosg/.run/`; the
evidence folder stays. Run `$E stop --all` after failed attempts too.

## Isolation and gotchas

- The plugin library is this platform's debug entry in `eosg.gdextension` (macOS `.framework`,
  Linux `.so` for x86_64 or arm64, Windows `.dll`). Windows support is untested.
  Godot comes from `EOSG_GODOT`, then `/Applications/godot47.app` and `/Applications/Godot.app`
  on macOS, then `godot4.7` (the `config/features` version), `godot4`, `godot` and `Godot` on
  PATH, then `Godot_v<version>*` in PATH dirs, `~/.local/bin` and `~/Applications`; its version
  must match `config/features` in `sample/project.godot`. scons comes from PATH, else
  `python -m SCons`.
- Select all is Cmd+A on macOS and Ctrl+A elsewhere.
- On Linux each session starts its own Xvfb (1920x1080) on a free display and stops it when the
  last instance stops, so runs never touch a desktop someone is using and the real mouse cannot
  interfere. Set `EOSG_DISPLAY=:N` to run on an existing display instead, for example a VNC
  desktop you want to watch.
- Up to 4 instances, one window quadrant each (`--screenpos`). Each logged-in instance needs its
  own Dev Auth Tool credential; two instances with the same credential are the same player.
- Instances share `user://` (EOS cache, Godot logs). Do not run two verification sessions at
  once, and do not drive instances you did not start.
- New windows take focus when they open. Moving the real mouse over a window can change hover
  state mid-command; keep hands off while a journey runs.
- `--headless` (via `--godot-arg=--headless`) works for log-only checks, but `screenshot` then
  fails with `no_renderer`.
- Exit codes: 0 ok, 1 check failed (timeout, occluded, not found), 2 usage, 3 instance not
  running, 4 environment (Godot, build, `.env`, Dev Auth Tool), 5 harness did not answer.
