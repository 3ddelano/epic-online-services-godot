# 23. Local CI checks for agents

Status: Accepted

## Context

Most red CI runs were lint failures that a local run would have caught: clang-format on a file nobody thought to format (a new generator test fixture), a stale generated file, or a manifest that wasn't updated. AGENTS.md listed the commands, but agents ran them by hand, picked a subset, and ran clang-format on the files they edited instead of every file the `clang-format` pre-commit hook covers, so CI found what the local run missed.

## Decision

`scripts/ci-axi` runs the CI checks locally with the same commands as the workflows. It follows the [AXI](https://github.com/kunchenguid/axi) principles for agent-facing command-line tools:

- **Content first:** with no arguments it runs the lint profile (the Lint workflow plus the Builds workflow's generated-bindings check). `all` adds the build, `api_check.py` and `conformance.py`. `run <check>` runs single checks.
- **Token-efficient output:** stdout is [TOON](https://toonformat.dev/): one table row per check with its status, time and a one-line summary, then the details of each failure, truncated with a `--full` escape hatch.
- **Definitive results:** every check reports `pass`, `fail` or `skip`. A check that can't run on this machine (no dotnet, no Godot, no extracted SDK) is listed under `not_verified` with the CI job that still runs it, so a skip never reads as a pass.
- **Structured errors and exit codes:** 0 when nothing failed, 1 when a check failed, 2 for usage errors. Unknown commands, checks and flags are rejected with the valid ones listed.
- **Next steps:** each failure carries its fix (`fix`, `setup`, `api_check.py --update`), and progress goes to stderr.

The checks mirror the workflows, not the files an agent edited: clang-format runs over every tracked C, C++ and CUDA file the pre-commit hook covers, the comment check also compares the baseline with the merge base of `origin/main`, and `api` passes the last commit's subject as the PR title for the breaking-change rule. Lint checks run in parallel; the build, API and conformance checks run in order after them.

`setup` installs libclang and clang-format 16 into `~/.cache/eosg-ci-axi/venv`, so the checks don't depend on a global pip install or on pre-commit's cache. `fix` applies the automatic fixes: clang-format on the files that need it and a regenerate of the bindings.

## Consequences

- Agents run one command before pushing, and AGENTS.md says so.
- When a workflow gains a check or changes a command, `scripts/ci-axi` must change with it.
- The PR title and the Windows, Android and Apple builds are still only checked in CI.
