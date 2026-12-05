# 7. Dataclass string conversion

Status: Superseded. `Dataclass` was removed, and the `EOS.*` Options classes and heos objects print through `object_string.gd`, which leaves nested objects to their own `_to_string()`.

## Context

`Dataclass` (`sample/addons/epic-online-services-godot/dataclass.gd`) prints nested dataclasses. Options objects can reference each other, so printing must not recurse forever.

## Decision

`__variant_to_string` tracks the dataclasses it has visited and prints `<circular reference>` when it meets one again. For a nested dataclass it builds the string itself from `__get_props()` instead of calling that object's `_to_string()`, because `_to_string()` would start over with an empty visited list and lose the cycle detection.

## Consequences

- `_to_string()` overrides on nested dataclasses are not used when they are printed as part of a parent.
- The visited list is currently shared across siblings, so an object referenced twice without a cycle is also printed as `<circular reference>` (tracked in the comment audit).
