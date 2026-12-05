# 32. Unity build for the generated C++

Status: Accepted

## Context

`SConstruct` compiled every file in `src/gen/` on its own: 41 generated files, each including `ieos.h` and through it godot-cpp, the EOS SDK headers and every interface's converters. A file that only includes `ieos.h` takes about 2.4 s to compile, and the generated files took 2.5 to 3.2 s each, so about 80% of the build was parsing the same headers 41 times (#606). `ieos.h` also included godot-cpp classes that only a few files use (`Engine`, `OS`, `ProjectSettings`, `SceneTree`, `Window`).

## Decision

- `scripts/gen` writes `src/gen/unity_1.cpp` to `unity_4.cpp`, each including about a quarter of the generated `.cpp` files, and `SConstruct` compiles those instead of `src/gen/*.cpp`. They are split in name order into four runs of about the same size, so the four take about as long to compile, and a file that grows moves at most the files at a boundary to the next unity file. The hand-written files in `src/` still compile on their own.
- The generated files stay separate files with their own includes, so they still read and diff like before, and a file that compiles alone compiles in a unity file. They already shared every `static` converter through `utils.h`, so putting them together needs no renaming.
- `ieos.h` no longer includes `Engine`, `OS`, `ProjectSettings`, `SceneTree` or `Window`; the files that use them include them, and the generator adds `project_settings.hpp` to an interface that has a path option.

## Consequences

- A full plugin build takes about half the wall time and a third of the CPU time (numbers in #606's PR).
- Changing one generated file recompiles its whole unity file, about a quarter of the generated code. Adding or growing a generated file can move a file at a boundary to the next unity file, which shows up in the regenerated `unity_*.cpp` and recompiles both.
- A generated file must not define a file-level name that another generated file also defines. The build fails with a redefinition error if one does.
- `python3 scripts/gen --check` covers the unity files like every other generated file, and reports a generated `.cpp` that no spec produces.
