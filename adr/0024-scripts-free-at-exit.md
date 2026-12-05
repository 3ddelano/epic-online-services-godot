# 24. Scripts that free at exit on Godot 4.7

Status: Accepted

## Context

On Godot 4.7.2 the sample printed `9 resources still in use at exit` and two leaked RIDs on every run, in the game, in the editor and in `scripts/conformance.py`. The leaked resources were scripts: `player.gd`, `bullet.gd` and `bullet.tscn` with what they hold, `sfx.gd`, `heos/hlog.gd` and `ui/theme/palette.gd`. No `EOSG*` native object leaked.

A GDScript holds a strong reference to every value it compiles in as a constant: a `preload`, another script named by its `class_name`, and in some cases itself. Scripts that reference each other in a loop are never freed by reference counting, so at exit `GDScriptLanguage::finish()` walks the list of live scripts and clears each one to break the loops. In 4.7 that walk reads the next list node before releasing the current script, and the release can free the next script, so the walk can stop early. Scripts it never reaches stay alive, and which ones depends on load order. Godot 4.8 rewrote the shutdown in several passes ([godotengine/godot#120976](https://github.com/godotengine/godot/pull/120976)); the unchanged sample frees everything on 4.8. The fix is not in 4.7, and the plugin supports Godot 4.2 and later.

The loops in our scripts were:

- `player.gd` preloads `bullet.tscn`, and `bullet.gd` named `Player` in `body is Player`.
- A script that reads or writes its own static variable by name compiles itself in as a constant (the static initializer and calls through a static getter don't). `hlog.gd` read `log_level` in its functions, `palette.gd` wrote all its colors in `use()`, and `snippets.gd` read `_cache` and `_track`.
- An inner class that names its outer class: `HLog.HEOSLogger` called `HLog._log_level_str` and read `HLog.log_level`.

Type annotations hold a reference only to a script from another file; a type from the same file, inner classes included, holds none.

## Decision

Scripts in the shipped addon and the sample don't form reference loops through values:

- A script doesn't name a script that names it back. `bullet.gd` checks `body.has_method("take_damage")` instead of `body is Player`.
- A script doesn't read or write its own static variables by name, and doesn't use its own `class_name` in an expression. `HLog.log_level` is a static property whose getter and setter store the level in `Engine` metadata, so `HLog.log_level = HLog.LogLevel.INFO` keeps working. `Palette` keeps its static colors, and `use()` sets them through the script object it gets from `new().get_script()`, which is not a compiled-in constant. `Snippets` is an instance with a per-page cache instead of static state.
- An inner class doesn't name its outer class. `HEOSLogger` reads the outer constants (`LogLevel`, the metadata key), which are plain values, and uses `LogLevel.find_key()` for the level name.

Type annotations count as naming a script too. Two loops were made only of them:

- `Mission` and `MissionPage`: broken on the cheaper side, `Mission.page` is untyped. Missions call only `update_flow()`, `add_step()` and `add_extra()` on it.
- `HLobby` and `HLobbyMember` keep their loop of type annotations: `HLobby.members` is `Array[HLobbyMember]` and `HLobbyMember.get_lobby()` returns `HLobby`. Typed access to a member's lobby is worth more to users of the high-level API than the risk, and this loop has not leaked on Godot 4.7.2 in the game, the editor, or a run that loads `hlobbymember.gd` first. A `preload` of the other script would form the same loop, so it is no way around it.

No other loop stays in the addon or the sample.

## Consequences

- The sample, the editor and `scripts/conformance.py` exit with no leaked resources or RIDs on Godot 4.7.2.
- `scripts/conformance.py` and `scripts/heos_smoke.py` fail on Godot's exit-time leak summaries (`resources still in use at exit`, leaked RIDs), so a new loop that leaks fails CI. They allowed these summaries until #393.
- New addon and sample code follows these rules until the minimum supported Godot version is 4.8. A quick check: run the sample with `--verbose --quit-after 300` and look for `Resource still in use`.
- `Engine` metadata holds `hlog_log_level`.
