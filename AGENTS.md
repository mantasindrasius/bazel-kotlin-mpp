# bazel-kotlin-mpp

Bazel rules for Kotlin Multiplatform (`rules_kotlin_mpp`). `README.md` says what is implemented.

## Agent skills and commands

- Skills: `.agents/skills/<name>/SKILL.md` (canonical; `.claude/skills` links here).
- Commands: `.agents/commands/<name>.md` (`.claude/commands` links here).
- Profile: `.agents/profile/{commands,layout,tooling}.md` holds this repository's own facts. Skills read
  their commands and paths from it.

The skills and commands are copied unmodified from `mantasindrasius/tinker-studio` at commit `740b710c`.
`fluent-tests-kotlin` is this repository's own.
`.agents/profile/local-edits.md` is that repository's record of its edits to the upstream packs.

Some skill steps name things that exist only in tinker-studio. Here, skip these steps and say so in the report:

- `docs/architecture/flat-dependencies.md` and everything under `tools/flat-dependencies/`: the target-size,
  flat-edge and binary-size steps.
- `docs/build.md`: use `README.md` and `.agents/profile/commands.md`.
- `crates/…` paths and Rust rules, including the `fluent-tests-rust` skill.

## Worktrees

Remove a git worktree with `tools/worktrees/remove.sh <worktree>`: it also deletes that worktree's Bazel output
base, which `git worktree remove` leaves behind.
