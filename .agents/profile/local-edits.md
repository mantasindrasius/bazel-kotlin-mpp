# Local edits to vendored skills

`.agents/skills/` and `.agents/commands/` are vendored from the `qape-skills` **core** pack, plus
the `coder-remote` and `cursor-subagent` skills from the **wix** pack (`.agents/qape-skills.lock.json`),
and the Rust test references of `fluent-tests-rust` from `tddy-coder`
(`.agents/vendored-skills.lock.json`), except the local skills and commands listed at the end. The vendored files are kept as the packs
ship them; the only changes are the edits below: wiring that hooks the two local skills into the
pack, the Coder settings for this repository, the operator's test-style migration policy, and the
Bazel commands in the Rust test references. `qape-skills status` lists these files as modified; that is
expected. Every edit ends with a `(Local edit — …: .agents/profile/local-edits.md)` pointer, so
`grep -rl 'profile/local-edits.md' .agents/skills .agents/commands` lists them.

After `qape-skills update`, for each `<path>.qape-skills-new` file: take the new version, re-apply
the edit named below at the same anchor with the same wording, and delete the `.qape-skills-new`
file. Paths without `.agents/commands/` are under `.agents/skills/`.

## PR streaks — wiring for the local `pr-streak` skill

| Files | Edit (anchor) |
| --- | --- |
| `pr-stack/references/plan-pr-stack-interview.md` | question **0. One PR, a stack, or a streak** before question 1 (_Decomposition_) of Step 1 |
| `pr-stack/SKILL.md` | the _A stack only when the work needs it_ note at the top of § _What a stack is_; § _A stack can be one unit of a PR streak_ after § _Node numbers_; a streak row at the top of the _Branches_ table's command rows |
| `pr-stack/references/pr-titles.md` | a paragraph before "**`K/N` closes the group**": the streak group `(#<streak-slug> <K><letter>/<N>)` |
| `pr-stack/references/stack-context.md` | a paragraph before "**`Kind` and `Workflow` are the dispatch**": the `**Streak**`, `**Stack**`, `**Placement**` lines |
| `pr-lifecycle/references/changeset.md`, `pr-lifecycle/references/restructure.md` | the `**Streak**` header line after `**Migration**` (changeset) / `**Complexity**` (restructure), and in `changeset.md` the field table under the header block |
| `planning/SKILL.md` | the one-PR-first sentences at the end of _Workflow_ step 1; a `/plan-pr-streak` line under § _Use These Source Procedures_; the "Prefer one PR" guardrail |
| `.agents/commands/{plan-pr-stack,yolo-pr-stack,merge-pr-stack}.md` | a `> **PR streak** —` line above "Run the … procedure" |

## Concurrent PRs — wiring for the local `pr-coordination` skill

| Files | Edit (anchor) |
| --- | --- |
| `planning/SKILL.md` | a "Before decomposing, check the open PRs" sentence at the end of _Workflow_ step 1 |
| `planning/references/planning-phase.md` | § _Step 2c: Check the open PRs — MANDATORY_ before § _Step 3_; a `## Concurrent PRs` sentence at the end of Step 5's first paragraph |
| `planning/references/plan-ft-dev.md` | § _Step 2c: Check the open PRs — MANDATORY_ before § _Step 3: Define Target State (State B)_ |
| `planning/references/plan-red.md` | a **Step 2c** sentence after the _Planning Phase_ intro |
| `pr-stack/references/plan-pr-stack-analysis.md` | § _Step 2c: Check the open PRs — MANDATORY_ at the end of the file, and a "Then run § _Step 2c_" sentence ending Step 2's last paragraph |
| `pr-lifecycle/references/start-changeset.md` | a **Then the open PRs** sentence ending step 3; `## Concurrent PRs` in step 6's list |
| `pr-lifecycle/references/changeset.md` | § _2.6. Concurrent PRs_ before § _3. Affected Packages_ |
| `.agents/commands/plan-red.md` | the Step 2c pointer in item 4 |

## Coder — `coder-remote` settings for this repository

| Files | Edit (anchor) |
| --- | --- |
| `coder-remote/references/workspace-setup.md` | § _1. Local prerequisites_, the `coder whoami` row: the deployment URL is read from `.agents/profile/tooling.md` § _Coder deployment_ instead of a hardcoded Wix URL; § exit-codes table, row **18**: a generic "authorize the key for your GitHub org's SSO" in place of the `wix-private` org |
| `coder-remote/SKILL.md` | a `TODO(bazel-workspace)` note after "This skill owns the workspace.": the yarn steps do not apply to this Bazel + Rust repository; the profile's Coder sections |
| `coder-remote/references/main-agent-steps.md` | a `TODO(bazel-workspace)` note under § _2. A worktree per unit of work_: no `scripts/setup-worktree.sh` or `yarn install` here |

Every `cursor-subagent` file is unedited, and of `coder-remote/scripts/` only `coder-remote.sh`, for the rule below.

## Worktree deletion clears its Bazel output base — the operator's rule

Bazel keeps one output base for each checkout, outside it, and `git worktree remove` leaves it behind. Every path that
removes a worktree now takes that output base with it (`AGENTS.md` § _Bazel cache_, of 2026-12-26):
`tools/worktrees/remove.sh <worktree>` stops the worktree's Bazel server (`bazel info output_base`, then
`bazel --noblock_for_lock shutdown`), removes the worktree, and deletes the output base only when its `DO_NOT_BUILD_HERE`
names the worktree; never the shared disk cache or the repository cache. `--output-base-only` keeps the worktree. These
edits make the skills use it; each ends with a `(Local edit — worktree deletion clears its Bazel output base: …)` pointer.

| Files | Edit (anchor) |
| --- | --- |
| `pr-stack/references/worktrees.md` | § _Delete a temporary worktree as soon as its branch is pushed_: the `git worktree remove` block replaced by `tools/worktrees/remove.sh`, and the paragraph after it |
| `pr-stack/references/plan-pr-stack-completion.md` | the removal block of the _Each implementer worktree is temporary_ paragraph, the sentence after it, and "most of it its Bazel output base" in the next one |
| `pr-stack/references/yolo-pipeline-stages.md` | § _3 — Green: remove the worktree_: the removal line, and the paragraph after the block |
| `pr-stack/references/yolo-completion.md` | § _What invoking `/yolo-pr-stack` decides_: the removal sentence, and the `git worktree remove --force` exception |
| `pr-stack/references/yolo-cursor-offload.md` | the _Step 3 removal_ row, first column |
| `pr/references/abandon-worktree.md` | a bullet ending § _3. Clear the worktree_ (`--output-base-only`, then `git clean`, here in place of `yarn worktree:clear`); a sentence after the reminder of § _4. Report_ |
| `coder-remote/scripts/coder-remote.sh` | `cmd_remove_worktree`: the Bazel server stopped before the busy check (its cwd is the worktree), the output base checked, and deleted after `git worktree remove` (`OUTPUT_BASE_REMOVED=`) |
| `coder-remote/SKILL.md` | the `remove-worktree` row of the commands table |
| `coder-remote/references/main-agent-steps.md` | a sentence in § _5. Finish_ after "keep the worktree and say where it is" |

`/yolo-pr-stack` and the local `/yolo-pr-streak` remove their ephemeral worktrees through `yolo-pipeline-stages.md` § _3_,
so they need no edit of their own; `/cleanup-local-branches` deletes branches only, and removes no worktree.

## Test-style migration in Wrap and refactor PRs — the operator's policy

The pack's contract had a Wrap only score a touched legacy suite and file a `non-fluent-tests`
record, with every migration in a PR of its own. The operator's policy migrates the touched suites
during the Wrap and at the start of a refactor PR, within a bound (the PR's share of the file at
least a third of it at the merge base, or a small suite under a per-PR cap). These edits carry it;
each ends with a `(Local edit — test-style migration in Wrap and refactor PRs: …)` pointer.

| Files | Edit (anchor) |
| --- | --- |
| `testing/references/fluent-style.md` | the intro's last sentence (and the Rust reference it names); the mandate's _rest of a non-fluent suite_ row and the paragraph under the table; the _pre-existing suite_ threshold row split in two (within / beyond the bound) and the sentence after the table; a sentence ending the _Attribution_ paragraph; the new § _Migrating in Wrap and refactor PRs_ before § _Migrating a suite_; that section's first paragraph; § _When a PR grows an oversized, non-fluent test file_ rewritten (the bound decides in every mode, no halt); the first sentence of § _2. The sweep_ |
| `testing/SKILL.md` | the § _Fluent style_ paragraph |
| `testing/references/validate-tests.md` | the end of item 2 and item 3 of the fluent score steps |
| `code-cleaning/references/pr-wrap.md` | § _Workflow row_: the oversized test-file halt removed from the halts list, a sentence after it; the _Always when the diff adds or edits a test file_ TODO; step 2's paragraph after "there is no deferral for a test this PR wrote"; the step 2 row of the output table; the **Test readability** summary line |
| `code-cleaning/references/pr-wrap-file-length.md` | the _A test file_ bullet of step 4: the bound decides, no halt |
| `code-restructuring/SKILL.md` | a _Migrate the touched test suites before the baseline_ bullet above _A green baseline first_ in § _Non-negotiables_ |
| `code-restructuring/references/baseline.md` | a **First, migrate the suites the restructure will touch** paragraph at the top of step 1 |
| `code-restructuring/references/rules.md` | the step 1 migration commits in the _Commit each row's work_ rule |
| `tdd/references/red.md` | the parenthesis on the suite's other tests in the fluent paragraph |

`docs/architecture/flat-dependencies.md` (§ _Refactoring order_, its _tests of a refactoring PR_
paragraph and the slice queue's intro) is this repository's own document, not vendored.

## Size of a target — the operator's rule

No target grows past 10,000 production lines (`docs/architecture/flat-dependencies.md` § _Size_, of 2026-12-24). It is
split before the work when the plan shows it would pass (**ground-softening**), or after the work when it passed
during it (**sweep**). These edits make the plans and the Wrap measure it; each ends with a
`(Local edit — size of a target: …)` pointer, but for the two short lines of `pr-wrap.md` named last.

| Files | Edit (anchor) |
| --- | --- |
| `pr-stack/references/plan-pr-stack-analysis.md` | the paragraph _A target that the stack takes over the size limit_ before § _Step 2c_ |
| `pr-stack/references/yolo-sweep.md` | the paragraph _Every target that passed the size limit is in the backlog too_ in § _Collect_, before _Missed migration step_ |
| `pr-lifecycle/references/changeset.md` | § _7.5. Target size_ before § _8. Technical Changes_ |
| `pr-lifecycle/references/restructure.md` | `## Target size` in the skeleton, before `## Related Feature Documentation` |
| `planning/SKILL.md` | the _Measure the targets_ sentence at the end of _Workflow_ step 1 |
| `code-cleaning/references/pr-wrap.md` | § _4.5 Target size → plan the split_ before § _5. Code Quality_; without a pointer: the _target size measured_ entry in the _Always_ list of the row TODOs, and the **Target size** line of the output format |

The local skill `pr-streak/references/plan.md` has the same rule in § _Step 2 — analysis_, and needs no pointer.

## Edges that are not flat — ground-softening and sweep, the operator's rule

A plan that works in code with an edge that is not flat — a line of the allowlist, or an edge to the implementation of a
deep module where its `:api` or `-interface` belongs — cuts the edge in a PR that lands before the work
(**ground-softening**), or, when the cut needs what the work brings or the edge comes to light during it, plans the cut as a
**sweep** node right after the work, in the PR that worked in the edge (`docs/architecture/flat-dependencies.md` § _Edges that
are not flat_ and planning rule 12, of 2026-12-26). The edges mirror those of the size rule above, at the same places; each
ends with a `(Local edit — flat dependencies, ground-softening and sweep: …)` pointer, but for the two short lines of
`pr-wrap.md` named last.

| Files | Edit (anchor) |
| --- | --- |
| `pr-stack/references/plan-pr-stack-analysis.md` | the paragraph _An edge that is not flat in the code a node changes_, after the size paragraph and before § _Step 2c_ |
| `pr-stack/references/yolo-sweep.md` | the paragraph _Every edge that is not flat that a node worked in without cutting it first is in the backlog too_ in § _Collect_, after the size paragraph |
| `pr-lifecycle/references/changeset.md` | § _7.6. Edges that are not flat_ after § _7.5. Target size_ |
| `pr-lifecycle/references/restructure.md` | `## Edges that are not flat` in the skeleton, after `## Target size` |
| `planning/SKILL.md` | the _Find the edges that are not flat_ sentence after the _Measure the targets_ sentence at the end of _Workflow_ step 1 |
| `code-cleaning/references/pr-wrap.md` | § _4.6 Edges that are not flat → plan the sweep_ after § _4.5_; without a pointer: the _edges that are not flat checked_ entry in the _Always_ list of the row TODOs (shared with 4.7), and the **Edges that are not flat** line of the output format |

The local skill `pr-streak/references/plan.md` has the same rule in § _Step 2 — analysis_, after the size paragraph, and
needs no pointer.

## Binary size — the operator's rule

Every changeset records the debug (`fastbuild`) sizes of the binaries and test binaries of the packages it touches: _Before_
at the PR's first build of them, _After_ in the Wrap, both with `tools/flat-dependencies/binary_sizes.py`
(`docs/architecture/flat-dependencies.md` § _Size_, _The size of a binary_, and planning rule 13, of 2026-12-26). There is no
threshold yet; the operator will add one as a split indicator. Each edit ends with a `(Local edit — binary size: …)` pointer,
but for the two short lines of `pr-wrap.md` named last.

| Files | Edit (anchor) |
| --- | --- |
| `pr-lifecycle/references/changeset.md` | § _7.7. Binary size_ after § _7.6_, before § _8. Technical Changes_ |
| `pr-lifecycle/references/restructure.md` | `## Binary size` in the skeleton, after `## Edges that are not flat` |
| `planning/references/plan-red.md` | **7c. Record the binary sizes** in Step 7, after the paragraph on pre-existing test failures |
| `pr-stack/references/plan-pr-stack-pass2.md` | a paragraph ending § _6c — Verify build and baseline_ |
| `code-cleaning/references/pr-wrap.md` | § _4.7 Binary size → measure_ after § _4.6_; without a pointer: the _binary sizes measured_ entry in the _Always_ list of the row TODOs, and the **Binary size** line of the output format |

## Rust tests — the vendored `fluent-tests-rust` references

`.agents/skills/fluent-tests-rust/references/` is vendored from the `tddy-coder` repository, not from
a qape-skills pack: `.agents/vendored-skills.lock.json` records the repository, the commit, and each
file's upstream path and hash. `qape-skills update` does not touch these files. To take a newer
upstream: copy the upstream file over the local one, re-apply the edits below at the same anchors with
the same wording, and update the commit and both hashes in the lock. Each edit ends with a
`(Local edit — Bazel-only Rust tests: …)` pointer.

| Files | Edit (anchor) |
| --- | --- |
| `fluent-tests-rust/references/std-test.md` | § _Test Names as a Specification_: `cargo test` / `cargo nextest` replaced by the Bazel command; § _Custom Assertions via Extension Traits_: a paragraph after the `pretty_assertions` one on adding a dev-dependency through `crate_universe`; § _Parameterized Tests with `rstest`_: a note that `rstest` is not a dependency yet, pointing at the profile's case-table rule; § _Keeping Tests Fast_: `cargo nextest run` replaced by `bazel test` and the repository's test-target layout |
| `fluent-tests-rust/references/test-names.md` | an excerpt — upstream `fluent-tests/references/generic-guidelines.md` § _Naming Convention_, whole — under a new title and a paragraph saying so; a closing paragraph on Bazel `<name>_test` target names |

## Local skills and commands

`.agents/skills/pr-streak/`, `.agents/skills/pr-coordination/` and
`.agents/commands/{plan-pr-streak,yolo-pr-streak,merge-pr-streak}.md` belong to this repository,
not to a pack: `qape-skills update` only touches the files in the lock, so it never changes or
deletes them. `.agents/skills/fluent-tests/` is installed by `aicm` (`aicm.json`, `aicm.lock`).
`.agents/skills/fluent-tests-rust/SKILL.md` belongs to this repository; its `references/` are
vendored from `tddy-coder` (above).
