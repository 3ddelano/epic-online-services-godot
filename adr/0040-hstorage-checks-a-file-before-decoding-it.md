# 40. HStorage checks a file before decoding it

Status: Accepted

## Context

`HStorage.save_async()` stores a value as `var_to_bytes()` writes it, and `HStorage.load_async()` decodes the file with `bytes_to_var()`. It returns `null` with `PlayerDataStorageDataInvalid` when the file doesn't hold a saved value, which it tells by encoding the decoded value again and comparing the bytes.

`bytes_to_var()` prints an engine error for bytes it can't decode, and a script can't stop that: the error comes from `ERR_FAIL_*` checks in Godot's `decode_variant()` and its UTF-8 parser. `Engine.print_error_messages` only hides the console line, not the debugger's Errors tab. So a file written by `save_bytes_async()` or by another program printed one or more engine errors when it was loaded as a value (#708): seven raw bytes, a text file that starts with `#` (the first byte of a `PackedVector2Array`), and a saved string with one broken UTF-8 byte all did. `load_async()` only skipped files shorter than 4 bytes and files whose first byte is not a Variant type.

## Decision

`load_async()` decodes a file only when `var_bytes.gd` says it holds exactly one value as `var_to_bytes()` writes it on the running Godot version. The check reads the file once, as 32-bit words, without decoding it: the header of every value, the size of every fixed-size value, string, packed array, `NodePath` and `Signal`, the counts and element types of arrays and dictionaries (typed arrays since Godot 4.3, typed dictionaries since 4.4), and the UTF-8 of every string. It turns down objects, a value nested deeper than `save_async()` allows (64 levels), and every header flag `var_to_bytes()` doesn't write. `save_async()` refuses a value the check would turn down, so a file it writes can always be loaded.

The format comes from Godot's `core/io/marshalls.cpp` and `core/string/ustring.cpp`, read for 4.2 to 4.7. A fuzz run on Godot 4.2.2, 4.3, 4.4.1, 4.5.2, 4.7.2 and 4.8 encoded about 500 values of every kind with `var_to_bytes()` and broke each about 40 ways (flipped, zeroed and truncated bytes, wrong counts), plus 4000 random files, about 58000 files per version: the check accepted every value `save_async()` could save, and `bytes_to_var()` printed no error for any file the check accepted.

A Godot version that changes the format could make the check turn down a saved file, which would lose the player's data, while the error it prevents is a log line. So `var_bytes.gd` checks, once per run, that it accepts one value of every kind that this Godot version's `var_to_bytes()` writes, and that the version has no Variant type it doesn't know. If not, `load_async()` decodes files as it did before.

The heos smoke test checks `var_bytes.gd` on CI's Godot version: it accepts the samples, rejects broken copies of them without `bytes_to_var()` printing an error, and rejects a few files that are not values. The live scenario `storage/bytes_and_sizes` loads three such files and fails on an engine error.

## Consequences

- `load_async()` and `save_async()` read the file once more. It is about as fast as decoding for packed arrays and long ASCII strings, and slower for many small values and for non-ASCII text, measured on Godot 4.7.2: 200 ms against 50 ms for a Dictionary of 100000 entries, 270 ms against 40 ms for 100000 short non-ASCII strings, and 500 ms against 10 ms for a 2 MB string of non-ASCII text. A typical save of a few thousand values takes a few milliseconds.
- A new Variant type or encoding in a later Godot version turns the check off until `var_bytes.gd` learns it, and `load_async()` prints engine errors for broken files again on that version. The heos smoke test fails when `knows_format()` is false, so moving CI to such a version shows it.
- A typed `Dictionary` whose entries don't have its types decodes without an error, but `var_bytes.gd` turns it down. GDScript can't build one, so `save_async()` never writes one.
