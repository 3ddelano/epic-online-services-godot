# 14. Callbacks return input structs from the request

Status: Accepted

## Context

Some callback infos carry a pointer back to a struct the caller passed in the options. `EOS_Mods_InstallModCallbackInfo::Mod` (and the same field of the uninstall and update callbacks) is the exact `EOS_Mod_Identifier*` given in `EOS_Mods_InstallModOptions::Mod`, not an SDK copy. A binding builds that struct and its strings on the stack of the call, so by the time the callback runs the pointer is dangling. Reading it returned blank fields or crashed in `String::utf8`.

The SDK copies what it needs during the call: keeping the struct alive until the callback gives the same result codes, only the echoed pointer is affected.

## Decision

A callback field that echoes an input struct is filled from the pending request (`adr/0012-pending-request-table.md`): `pending.options->get("mod")` returns the Dictionary the caller passed. The binding never dereferences the echoed pointer.

## Consequences

- The callback returns the caller's Dictionary as given, including keys the SDK ignores.
- A request detached at quit has no options, so the field is null there.
