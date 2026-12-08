# 29. Compile the doc snippets and require heos docs

Status: Accepted

## Context

The topic guides in `docs/docs/` hold about 45 GDScript and 8 C# snippets that were only checked by hand, so a renamed method or an untyped variable stayed in them until a reader copied it. The generated high-level reference skipped public heos members without a `##` comment, and the operation names that heos passes to `HUtil._report_result` (ADR 0025) matched their method only by convention.

## Decision

- `scripts/check_doc_snippets.py` compiles every ` ```gdscript ` and ` ```csharp ` block in `docs/docs/`, except the generated `api/` and `heos/` pages.
- GDScript snippets compile in a temporary project with a copy of the addon and its autoloads, like a game that installed the plugin, with `unsafe_property_access`, `unsafe_method_access`, `unsafe_cast` and `unsafe_call_argument` raised to errors, so a snippet that only works untyped fails.
- A snippet with a top-level `func` or `extends` is a script; any other is the body of a function. Snippets without `extends` extend `tests/doc_snippets/context.gd`, which declares the names the guides use without declaring them (`lobby: HLobby`, `session: HSession`, `product_user_id`, game functions like `connect_to()`), so a guide can continue the page's quick start without repeating it. Add a name there instead of padding the guide.
- C# snippets compile with the C# wrappers in a temporary .NET project, as written: the check adds no `using` directives, so each snippet shows the ones a reader needs (`using EOSG;`, `using Godot;`). A snippet that declares a class compiles unchanged. A fragment becomes the body of an async method on a class that extends `tests/doc_snippets/Context.cs`, with its own `using` lines moved above that class. In a Before/After block, `using` lines above `// Before` apply to the After half.
- In a block with a `# Before` (or `// Before`) line, only the lines after `# After` compile: the Before half shows removed API on purpose. Any other block that is not meant to compile is marked ` ```gdscript no-check `; Docusaurus ignores the extra word.
- `scripts/gen` fails on a public heos member or documented script's public inner class without a `##` description, and on an operation string `"<Class>.<method>"` that names no public method of the script, or, inside a public method, names another one. Inner classes such as `HLog.HEOSLogger` get their own reference page; they get no C# wrapper.
- Lines that start with `- ` in a `##` comment render as a Markdown list in the reference, with a leading `key:` in code.

## Consequences

- `python3 scripts/ci-axi all` and the Builds workflow's API and conformance job compile the snippets after the build, since they need the extension. The heos checks run wherever `scripts/gen --check` runs.
- Without the .NET SDK, `ci-axi` lists the C# snippets under `not_verified`.
- The check used to add `using Godot;` and `using EOSG;` to every C# snippet, which hid two class examples in csharp.md that failed with `CS0246` when copied. Compiling snippets as written catches that, at the cost of `using` lines at the top of short fragments.
