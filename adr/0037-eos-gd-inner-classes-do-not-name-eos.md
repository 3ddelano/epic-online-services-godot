# 37. Inner classes of eos.gd do not name EOS

Status: Accepted

## Context

On Godot 4.2, a process that had loaded `eos.gd` took 25 to 90 seconds to exit, with the main thread busy the whole time (#682). 3.0.0 exited in a few seconds, and Godot 4.3 and newer were not affected.

Every inner class of a script is a `GDScript` of its own, and `eos.gd` has 526. When Godot 4.2 shuts GDScript down it calls `GDScript::clear()` on every script, and each call collects, for every loaded script, the scripts it depends on (`get_must_clear_dependencies()`; Godot 4.3 and newer skip it during shutdown as a "very costly operation"). A script depends on its inner classes, on the scripts in its constants, and on the scripts its functions name in code. The root `EOS` script therefore depends on all 526, and so does any script that names it.

The Options classes and interface functions defaulted `local_user_id` with `EOS.get_local_product_user_id()` and `EOS.get_local_epic_account_id()`. That named the root script in 250 places in 224 inner classes, so each of those depended on all 526 scripts, and the exit did 526 clears times 224 scripts times 526 dependencies. In 3.0.0 these defaults read the `EOSGRuntime` autoload, which is not a script dependency.

## Decision

The code of an inner class of `eos.gd` never names `EOS` or a function of the root script. What the inner classes share lives in small scripts that do not name `EOS` either, which `eos.gd` preloads as constants: `object_string.gd` for `_to_string()` and `local_user.gd` for the `local_user_id` defaults. The generator writes `_LocalUser.product_user_id()` and `_LocalUser.epic_account_id()` as defaults. `EOS.get_local_product_user_id()` and `EOS.get_local_epic_account_id()` return the same values, and the docs keep showing them as the default.

`tests/addon/test_eos_root_references.py` fails when an inner class of `eos.gd` names `EOS` or a root function, or when one of the two helper scripts names `EOS`.

## Consequences

- On Godot 4.2.2 a project with the plugin enabled exits about 1.5 seconds after `quit()`, where it took 25 seconds or more. Godot 4.7 is unchanged.
- The cost that is left is Godot 4.2's, and 3.0.0 had it too: every loaded script that names `EOS` in code depends on all its inner classes and adds about 0.08 seconds to the exit (200 such scripts: about 16 seconds). 29 of the heos scripts do. `docs/docs/topics/troubleshooting.md` tells games on 4.2 about it.
- A helper that an inner class needs goes into a script of its own, not into the root of `eos.gd`.
