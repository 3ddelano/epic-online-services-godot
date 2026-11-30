# 10. Drop singleton signal connections before teardown

Status: Accepted

## Context

`IEOS` and `EOSGPacketPeerMediator` are engine singletons freed in `uninitialize_eosg_module`, at the GDExtension scene level. Godot runs that after `ScriptServer::finish_languages()`, so every GDScript has already been cleared and is kept alive only by what still references it.

A GDScript lambda that does not use `self` is a `GDScriptLambdaCallable`. It holds a `Ref<GDScript>` and a `GDScript::UpdatableFuncPtr`, which keeps a raw pointer to the same script. In Godot 4.3 to 4.7 the members are declared in the order that destroys the `Ref` first. When the lambda holds the last reference, the script is freed, and `~UpdatableFuncPtr` then locks the freed script's `func_ptrs_to_update_mutex`. On macOS this aborts with `recursive_mutex lock failed: Invalid argument`. Upstream fixed the member order in godotengine/godot#122533 (4.8).

A game that connects such a lambda to any `IEOS` signal and never disconnects it hits this on every exit, whether it quits from script or closes the window. `Object::~Object` of `IEOS` drops the connection, and with it the last reference to the script.

## Decision

Before freeing the singletons, `uninitialize_eosg_module` disconnects every signal connection on them. It first stores each connection's target in an `Array` of Variants, taken with `Callable.get_object()` through `Variant::call`. That way Godot itself holds a reference to RefCounted targets such as the lambda's script. The Array is cleared only after every Callable copy is gone. The script then outlives the lambda and is freed normally afterwards.

The target is held as a Variant built inside Godot, not through godot-cpp's `Object::cast_to<RefCounted>`. godot-cpp may bind a `GDScript` target as a plain `Object` wrapper, which makes the cast return null, and resolving instance bindings of the extension's own objects at this point aborts.

## Consequences

- Quitting no longer aborts when game code leaves lambdas connected to `IEOS` or `EOSGPacketPeerMediator` signals.
- Scripts kept alive only by such connections are freed during extension teardown rather than by `~Object` of the singleton. They are freed either way.
- Once the minimum supported Godot version includes godotengine/godot#122533, this step can be removed.
