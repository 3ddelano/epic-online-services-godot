# 39. Mission walks in the end-to-end suite

Status: Accepted

## Context

The sample (`sample/`, `adr/0020-sample-playground.md`) is the plugin's showcase: 28 missions in `sample/missions/catalog.gd`, each a page of steps with inputs and buttons. The live suite (`adr/0038-live-end-to-end-suite.md`) calls the plugin's API from headless scripts, so it never loads a mission. A mission that breaks (a step that stays open, a wrong hint, a page that does not follow Player 1) was only found by someone walking it by hand, or by an agent with the `verify-eosg` skill, one command at a time.

## Decision

`python3 scripts/e2e` also walks every mission through the sample's real UI, as scenarios of a second kind in the same run and the same report.

### A walk is a scenario

- A walk is `tests/e2e/walks/<chapter>/<name>.gd`. It extends `tests/e2e/walk.gd`, which extends the scenario base class, so it has the same constants, steps, cleanups, statuses, players, leases, known-issue mechanism and masking. It adds one constant, `MISSION`, the id of the mission it walks. A mission can have several walks (with and without an Epic account, a second player who walks away).
- The runner starts the same `tests/e2e/player.gd` for it. The walk base class then loads `Main.tscn` the way the game starts, waits for the sample to create the platform, and signs the player in through the Sign in mission: it picks the method, types the name or the Dev Auth credential and presses Sign in. Every walk therefore starts with what a player does first, and `SIGN_IN` off leaves the player signed out for the missions that need no login.
- A walk only does what a player can: `open_mission` clicks the mission in the sidebar (and its chapter when it is folded), `fill`, `enter`, `choose` and `tick` use a step's inputs, `press` clicks a step's button, `press_in_row` a button in a table row, `start_over` the page's Start over. It then reads what the page shows: `then_step_done`, `then_step_failed`, `then_step_skipped` and `then_step_waiting` wait for a step's state, `then_step_says` checks its text, `table_rows`, `table_text`, `extra_text` and `banner_text` read tables and banners, and `then_complete` checks the "Mission complete" banner.
- Controls are found by the names the sample already gives them: a step is the node named after its id, a button is named after its text, an input is `<field label>/Input`. Nothing depends on a pixel position. Texts that come from the backend (ids, counts, names of achievements) are not compared; a walk checks the fixed part of a sentence, and both branches where the product's portal setup decides the outcome.
- A step that fails with `TooManyRequests`, `TimedOut`, `UnrecognizedResponse`, `ServiceFailure` or `NoConnection` in its text, or does not settle in time, is `timed out`, not `failed`, as in the API scenarios.
- A step whose function does not show "waiting" keeps its old state until the answer arrives. After `press`, the checks therefore wait until the step's text changes or no call of the Activity feed is pending, so they never read the previous answer.

### One driver, shared with verify-eosg

- The code that finds a control, clicks it through `Input.parse_input_event`, types, picks an item, scrolls with the mouse wheel and takes a screenshot was the `Driver` class inside `verify_tree.gd`. It moved to `.agents/skills/verify-eosg/harness/ui_driver.gd`, a node with one entry point, `run(command, arguments)`. The skill's harness keeps its file queue and calls `run` for each request; the walk base class adds the same node and calls `run` in process, with the control itself as the target. A fix to how a click is made reaches both.
- A click is refused when the control is hidden, disabled, covered or scrolled out of view. The walk scrolls to a control first, as a player would, and a refusal fails the step with the driver's reason. Three refusals mean the input was lost, not that the page is wrong (a field that did not take focus, a list that did not open, a pointer over nothing): the walk tries those up to three times, as a player would click again. Before it opens a list it scrolls until there is room below, because a list that opens over the pointer takes the release of the same click as a choice.

### Headless by default, windows on request

- Walks run headless: Godot's headless display server still lays the scene out, hit-tests and delivers input, so nothing in a walk needs a GPU. The base class gives the window the project's 1280x800, which is the sample's wide layout, and limits the process to 60 frames per second so that eight players do not each take a core.
- `--display` runs the walks in windows instead. On Linux the runner starts a private Xvfb for each player (or puts them all on `EOSG_DISPLAY`), so nothing appears on a desktop someone uses. One Xvfb for the whole run was tried first: a window that opens over another takes the pointer away from it, and 3 of 35 walks then failed with a click that hit nothing. A failed or timed out walk then saves a screenshot of each player's window: the report embeds it, and the file is in `screenshots/` next to the report.
- Software rendering under Xvfb is slow (a walk that takes 10 seconds headless takes 40 to 90, depending on what else the machine does), so walks get three times their `TIMEOUT` there. Headless stays the default for that reason.
- The masker cannot mask pixels. The runner always passes `--anonymize`, and before a screenshot the walk reads every visible text: it is not taken when the SDK log is on, or when a text holds an id of 16 or more hex digits, the player's or the partner's ids, the display name or a value of `sample/.env`. The report then says why there is none. The eight-digit prefixes the sample shows for a lobby or session ("Lobby 9b929d63… created") stay.
- Texts a walk copies into the report (a step's detail, a table) have every run of eight or more hex digits replaced, so not even those prefixes reach the report.

### Two players

- Player 1 and Player 2 find each other through files in `user://playground/` (`adr/0020-sample-playground.md`). A Device ID lives in the same directory tree (`.eos_sdk/` under `XDG_DATA_HOME` on Linux), so two processes that share `user://` are the same Device ID player, and two that do not share it cannot link.
- The sample got one flag for this, `--link-dir=<dir>`: `PlayerLink` and the Activity feed's shared files use that directory instead of `user://playground/`. Without the flag nothing changes. The runner gives each walk its own link directory in the run's temporary directory and passes `--player-slot=1` and `--player-slot=2`, so each player keeps its private directories and device id, pairs never see each other, and two-player walks run in parallel like any scenario.
- Two-player walks therefore need no Epic account. Player 2's window follows Player 1 into the mission, which the walk checks.
- The players coordinate through the page first (Player 2's step completes when Player 1's invite arrives) and use `publish`/`receive` only to order what the page does not: a player waits for the other before it leaves, since a banner that appears when the partner signs out moves the page under a click.

### Missions that need more than this machine has

- `needs = "epic"` (friends, presence) and the store missions have a walk with Epic accounts, skipped without them like any scenario, and a second walk with a Device ID player that checks the page explains itself: every step skipped with the reason, and "Nothing ran here" instead of "Mission complete".
- `needs = "portal"`, `"store"`, `"overlay"`, `"egs"` and `"anticheat"` are walked as far as the page goes. The walk passes when the page says what is missing where the mission's code says it should, and takes the other branch when the product has the feature. A walk only skips itself (`needs portal setup`) when it cannot check anything further, for example a product with no achievements.
- Nothing permanent happens on a real account: the walks never press Check out or Redeem, the achievement is unlocked on a `"fresh"` player, and the presence walk puts the old status back.

### Coverage and the report

- Every mission of the catalog has a walk, or an entry in `tests/e2e/manual.json` with `"mission": "<id>"` and a reason. `catalog.py` reads the missions from `catalog.gd` without Godot, and a mission with neither fails `python3 scripts/e2e`, `list` and the unit tests, so a new mission cannot be added without one. The parts of a mission no walk can do (a login in the browser, hearing a voice, a purchase in the overlay) are entries there as well, with the mission's chapter as their feature, and show as `manual` in the walks' section.
- A walk's id is `walks/<chapter>/<name>`. The report has two sections, "API behaviours" and "Sample mission walks", the second grouped by chapter in the sample's order, and the summary prints the totals of each kind. `--kind api` and `--kind walks` run one kind; a filter such as `walks/play` works as before.

## Consequences

- The sample changed in one place a player cannot see: `--link-dir` in `sample/scripts/PlayerLink.gd` and `sample/scripts/Activity.gd`.
- A full run starts about 50 more Godot processes. With four at a time, on a 16-core machine that was busy with other work, the 35 walks alone took about two and a half minutes and the whole suite six to eight.
- A walk reads `StepRow.state`, the labels of a step and a table's grid. Renaming a step id, a button or a field label in a mission breaks its walk, which is the point; renaming the nodes inside `StepRow.tscn` or `DataTable.tscn` breaks the base class in one place.
- One walk uses a `"fresh"` player (the achievement unlock), so a run creates and deletes four device ids instead of three.
- Under `--display` on Linux a full run of the walks took eleven and a half minutes on the same machine, against two and a half headless.
- `verify-eosg` and the walks share `ui_driver.gd`; the walks are a regression test for the driver, and the skill stays the tool for exploring by hand.
