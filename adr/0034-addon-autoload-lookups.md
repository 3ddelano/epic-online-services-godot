# 34. Addon scripts look autoloads up at runtime

Status: Accepted

## Context

Enabling the plugin in a new project printed `Identifier not found: HLobbies` (`heos/hlobby.gd`), and in the windowed editor every heos script that named an autoload failed with `Identifier "HAuth" not declared in the current scope`.

GDScript resolves an autoload name only once the autoload exists. In a project where the plugin is not enabled yet, none of its autoloads exist, but the editor still parses the addon's scripts: the windowed editor parses every script for its documentation on the first scan. A script that names `HAuth` fails to parse, and Godot keeps it cached as broken, so enabling the plugin later in the same session can't create the autoloads (`Failed to create an autoload, script ... is not compiling`). While the plugin is being enabled, `EditorAutoloadSettings` loads each autoload's script right after adding it, before the next one exists, and a name only becomes usable once its own script finished loading: `hlobbies.gd` loads `hlobby.gd`, which named `HLobbies`.

## Decision

No script in the shipped addon names an autoload in code (`##` docs and strings may). Scripts look an autoload up through the scene tree when they need it: `HUtil._autoload(^"/root/HAuth")`, and `HUtil._local_user_id()`, `HUtil._is_logged_in()` and `HUtil._has_epic_account()` for the common `HAuth` reads. The lookup returns a `Node`, so its members are accessed dynamically.

`tests/addon/test_autoload_names.py` fails on any autoload name from `plugin.gd` in the code of an addon script.

## Consequences

- Enabling the plugin in a new project prints no script errors on Godot 4.2 and 4.7, and the autoloads are created.
- Calls on autoloads from heos code aren't checked by the GDScript analyzer; `scripts/heos_smoke.py` runs them.
- Autoloads that connect to another autoload in `_ready()` need it registered first. `plugin.gd` registers `EOSGRuntime`, `HPlatform` and `HAuth` before the others.
