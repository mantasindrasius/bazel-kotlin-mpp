## PR Wrap - Prepare Changes for Pull Request

Orchestrate comprehensive PR preparation through validation and refactoring cycles.

**Goal**: Ensure code is clean, maintainable, tested, and production ready.

## Workflow row

Follows the `pr-lifecycle` skill (`.agents/skills/pr-lifecycle/SKILL.md`). Owns
**Wrap**. Result: the wrap commit SHA, the file-split and code-issue counts, `docs wrapped`; the
wrap deletes the changeset, so step 8 carries the `[wf]` rows forward. Halts, beyond the skill's: gaps
against the plan (steps 1, 6 — **Result** names the incomplete implementation row, e.g. _row 3
Green: 2 acceptance criteria unimplemented_); a file split that cannot reach the same green, or a
failed split cascade (step 4); an
Outcome nobody can determine or an unrecorded deferral (7.5a,
7.5b, 7.6); a code issue this PR added that will not close after two attempts (7.6); a move
against a migration plan that will not close after two attempts (7.4); tests or type-check still
red with no quality fix (step 7). An oversized, non-fluent test file this PR grew is no longer a
halt: the Wrap bound decides whether this PR migrates it (step 2). (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

**Row TODOs — which steps run is planned in the changeset.** The planner writes the Wrap row's
TODOs from this catalogue; a small UI fix does not need production-readiness or test-quality review.

- **Always** — seeded when missing, after the planner's wrap obligations: rebased, leak check passed
  (0 — stack only) · changes validated against the plan (1) · file-length gate passed (4) ·
  target size measured, a sweep planned for a target over the limit (4.5) ·
  edges that are not flat checked, a sweep planned for each one left (4.6) · binary sizes measured (4.7) ·
  Review-bar self-review (5.5) · final validation (6 — only when steps 1–5.5 changed code) ·
  lint, type-check and tests green (7) ·
  migration scored (7.4 — with a `**Migration**` header line, or a plan-file edit) ·
  prerequisites reconciled (7.5 — only with `## Prerequisites`) · every TODO row decided (7.6b) ·
  `REVIEW.md`, `RISK.md` and `.review-bot/config.json` reviewed (7.7) ·
  docs wrapped, rows and TODOs carried into the wrap commit and PR body (8) · stack readiness gate
  passed (9 — stack only)

Opening the PR ready, or readying the draft (step 9), is the row's closing act, not a TODO. Neither
is anything that runs after it (`.agents/skills/pr-lifecycle/references/runners.md` § _Post-wrap_): never seed or carry a TODO for
the PR, its checks or its review.

- **Always when the diff adds or edits a test file**: test quality and fluent readability
  validated, and the touched suites within the bound migrated (2) — the fluent bar is not optional
  for tests this PR wrote. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)
- **Optional, planned per change**: test quality validated (2, when no test file changed) ·
  production readiness validated (3)
  · clean-code fixes applied (5) · code issues measured and solved in place (7.6a — PR-scoped, no
  test run)
- **Planned only — never seeded, never added by this row**: full coverage and missing-tests analysis
  (7.6a — full mode). The planner writes it only for a PR that adds a significant surface of new
  behaviour (`.agents/skills/pr-lifecycle/references/changeset-wrap.md` §17); a small incremental PR never carries it.
  It runs every coverage tier of each touched package, so it is a whole-suite run
  (`.agents/skills/testing/references/test-scope.md`)

An optional step is planned one of two ways: as a plain TODO, which runs, or marked
`(optional)`, which this row decides at run time from the diff it wraps —
`  - [ ] (optional) Production readiness validated (3) — run if the diff reaches server code`.

The row runs the TODOs under it in order. It **skips an optional step nobody planned**; an
`(optional)` one it either runs and ticks, or ticks as `— skipped: <reason>`. When the change's scope
grew during the run — the diff touches production code or tests the plan did not cover, or a new
package — it may **add** an optional step as a new TODO, except the full coverage analysis, which
only the planner or the developer adds. Every skip and addition is listed under
**Decided without review** with the reason. It never removes a planned TODO.

## Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

With `#cursor-subagent` (or `#composer`), `#glm`, or `#coder` in the request, this command's work is done by the Cursor
agent (`agent -p`), driven by the smallest allowed subagent (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred) — the
profile's offload skill (`.agents/profile/tooling.md` § _Implementation offload_), stage W, with the
skill's **row consent**. `#composer` uses `COMPOSER_MODEL`; `#glm` uses `glm-5p3-flash`; `#coder` runs on a Coder workspace (`coder-remote` skill) and implies `#glm`. The main agent readies the host (guiding the user through a missing Cursor agent
CLI or login), runs the preflight, briefs the driver, reports a halt — the row's ⛔, written, committed and pushed by the Cursor agent — in its
end-of-turn summary, and verifies the result. Every TODO under the row still runs; only who types changes. Step 7.6 decides without review here too, and a halt comes back as the Wrap row's ⛔.
Only on request — never chosen on the agent's own initiative. Every modifier this command honours,
`#yolo` included, is defined once in the `behaviour-modifiers` skill
(`.agents/skills/behaviour-modifiers/SKILL.md`).

## Stack Branches — read first

If this branch is part of a PR stack (`gh stack view` succeeds, or its changeset carries a
`## Stack Context` section that
lists it), the rules below apply on top of the steps.

- **Step 0 — always run `/pr-stack-rebase` first** (`.agents/commands/pr-stack-rebase.md`, this
  branch only), before any validation that reads a code diff. A ⚠-free `gh stack view` is **not** a
  skip; an already-current branch is verify-and-publish, which still counts. **No code diff may run
  while there is any risk of leaked ancestor commits** — including the nested `/validate-changes`
  in steps 1 and 6, which rebase again (cheap when current); do not skip either.
- The nested `/validate-changes` runs execute in **stack mode**: they commit and push the branch
  and return a verdict; a gap, leak or unplanned deletion halts this row (steps 1, 6).
- **Never `gh stack sync` / `gh stack rebase` from this worktree** — they cascade over the whole
  stack. `/pr-stack-rebase` is the only rebase path from here.
- **Wrapping covers this PR's stack documentation too** — its changeset, its PRD, and the shared stack
  `## Stack Context` section — all of it inside this PR's own changeset. See step 9.
- **A stacked PR goes up for review only with no WIP of its own left** — own docs wrapped, own boxes
  ticked, own `TODO(pr-<this-k>)` stubs implemented. Inherited stubs owned by
  another PR are not WIP and stay untouched — **do not delete them**.
- **Mark ready per-PR** (`gh pr ready <N>`), never `gh stack submit --open`, which flips every PR in
  the stack — including drafts still being implemented.
- **The worktree stays** — the post-wrap procedures (`/fix-pr`, `/yolo`'s Approve and Land) run
  in it. It is removed only once they are done (by `/yolo-pr-stack`'s own removal step, or by the developer), never by the Wrap row, and
  never the branch (a successor bases on it). See the worktree rules in the `pr-stack` skill
  (`.agents/skills/pr-stack/SKILL.md`).

## Prerequisites

- Current changes committed (never with `--no-verify`, never amended)
- Changeset document in context (if applicable): `docs/<area>/1-WIP/YYYY-MM-DD-*.md`
- PRD document in context (if applicable): `docs/*/1-WIP/PRD-YYYY-MM-DD-*.md`

## Steps (Execute in Order)

Run the steps in numeric order. This file holds steps 0–3 and 5–7. Step 4 is in
`.agents/skills/code-cleaning/references/pr-wrap-file-length.md`, steps 7.4–7.6 in
`.agents/skills/code-cleaning/references/pr-wrap-reconcile.md`, step 7.7 in
`.agents/skills/code-cleaning/references/pr-wrap-review-bot-policy.md`, and steps 8–10 (with the title
correction and the readiness check 9.5) in
`.agents/skills/code-cleaning/references/pr-wrap-docs-and-ready.md`.

### 0. Stack rebase — HARD GATE (stack branches only)

Detect a stack the same way `/validate-changes` does (`gh stack view`, this branch in a changeset,
`Inherited Dependencies`). Ordinary branch → skip to step 1.

Stack branch → **required, not optional**:

1. Load the `pr-stack` skill (`.agents/skills/pr-stack/SKILL.md`).
2. Run `/pr-stack-rebase` (this branch only) — always, before step 1. Tree must be clean
   (prerequisites: current changes committed).
3. Confirm the leak check passed: `git log --oneline origin/<base>..HEAD` is **only this PR's
   commits**. If it is not, **halt the row ⛔** (leak). Do not start `/validate-changes`, do not run
   `git diff`, and do not delete extra files to shrink the diff.
4. Confirm the rebased state is **on the remote** (`git rev-parse HEAD origin/<branch>` match —
   `/pr-stack-rebase` Step 4b pushes it). If it could not be published, **halt the row ⛔**.
5. Do not proceed to step 1 until this gate passes.

### 1. Validate Changes → Refactor

Run `/validate-changes` → Fix issues found. On a stack branch this nested run rebases again before
it diffs. If it reports a leak, unplanned deletions or gaps against the plan, **halt the row ⛔** —
the repair is restoring predecessor code / rebasing (never deleting extra files), or finishing the
implementation row the gap belongs to. Name it in **Result**.

Fix **every** issue the validators in steps 1–3 report, Minor included. There is no "deferred with a
reason" escape for a cleanup.

### 2. Validate Tests → Refactor

Run `/validate-tests` → Fix test issues

**Fluent readability** (`.agents/skills/testing/references/validate-tests.md` § _Fluent Readability Score_,
`.agents/skills/testing/references/fluent-style.md`). Every test this PR wrote or edited reaches
**≥ 8** with checks 3 and 9 passing, and every suite it created reaches a suite score of 8 — rewrite
until they do, at the same tier, asserting the same behaviour; there is no deferral for a test this PR
wrote.

**Then migrate the touched suites within the bound**
(`.agents/skills/testing/references/fluent-style.md` § _Migrating in Wrap and refactor PRs_). For
every pre-existing test file this PR touched (not a mechanical edit) whose score without this PR's
tests is below its bar, measure the file at `$mb` and the PR's share of it. Within the bound — the
PR's share is at least a third of the file, or the file is a small suite under the per-PR cap —
rewrite the whole suite to a score of 8, one commit per suite with no production file in it, and add
its proof block to the PR body's `## Test-style migration`. Beyond the bound, leave the rest of the
suite: it goes to step 7.6a as a `non-fluent-tests` finding, attributed pre-existing. Migrate before
step 4 splits anything. Report the PR's minimum score, every suite migrated (lines at `$mb`, share,
score before → after) and every suite left beyond the bound in the summary. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

**A finding is persisted, whatever was planned.** When step 2 finds a suite below 7 (or step 4
hands an oversized test file off), step 7.6a runs even if the planner did not plan it: add it to the
row as a TODO, list the addition under **Decided without review**, and let `/analyze-code-issues`
write the `non-fluent-tests` record. A finding that never becomes a record never reaches a migration.

### 3. Production Readiness → Refactor

Run `/validate-prod-ready` → Fix production readiness issues. A silent clamp it reports is fixed
by refusing the over-cap input, not by raising the cap.

### 4.5 Target size → plan the split

Measure every target the PR adds production code to (`python3 tools/flat-dependencies/lines.py <package>`) and put the numbers
in the changeset's `## Target size`. **A target that this PR took over 10,000 production lines** gets a **sweep**: open the plan
PR of its split now, and name it in the table. Do not split the target in this PR: moved code hides what the PR changes. A target
that was over the limit before keeps its place in the order of `docs/architecture/flat-dependencies.md` § _Size_. (Local edit — size of a target: `.agents/profile/local-edits.md`.)

### 4.6 Edges that are not flat → plan the sweep

Check the diff against the changeset's `## Edges that are not flat`: every edge that is not flat in the code this PR changed
— a line of the allowlist, or an edge from a target that implements something to the implementation of a deep module where
its `:api` or `-interface` belongs — has a row. A row `ground-softening` names the PR that cut the edge and is on the base. A
row `sweep`, and an edge the plan did not see, gets a **sweep**: open the plan PR of its cut now, and name it in the table. Do
not cut the edge in this PR: moved code hides what the PR changes (`docs/architecture/flat-dependencies.md` § _Edges that are not flat_). (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)

### 4.7 Binary size → measure

Measure the binaries again (`python3 tools/flat-dependencies/binary_sizes.py --before <changeset> <package>...`, over the
packages of the changeset's `## Binary size`, and those this PR touched beyond them) and paste the table it prints over the
changeset's. Nothing is decided by the numbers: there is no threshold yet (`docs/architecture/flat-dependencies.md` § _Size_,
_The size of a binary_). With no _Before_ recorded, measure it at the merge base only when that is cheap; otherwise write
`not measured` in the column and say so in the summary. (Local edit — binary size: `.agents/profile/local-edits.md`.)

### 5. Code Quality → **MUST Refactor**

Run `/analyze-clean-code` → **Immediately apply every fix identified** before moving to step 6.
Do NOT just report findings and continue. Every issue MUST be resolved in code — Critical, Major
**and Minor**. List the fixes applied under **Decided without review** in the summary.

**Cleanups preserve behaviour.** Every fix in this step is a refactor: behaviour stays the same, and
step 7's tests must stay green. A real bug found while cleaning is a separate finding — fix it in its
own commit and name it in the summary; never fold it into a cleanup. Keep each edit minimal and
limited to lines this PR added. Slop in pre-existing code goes in a `<package-dir>/docs/code-issues/`
record, not into a step-5 fix.
**On a stack branch: do not apply a cleanup that deletes predecessor-owned files, inherited stubs,
or any path this PR does not own.** Those are not dead code; they belong to another PR.

### 5.5 Review Bar Self-Review → Fix

Run `.agents/skills/coding/references/review-bar.md` on this PR's diff → fix every hit in code
before step 6, Minor (P2) included; record instead only what the PR must not fix, where `REVIEW.md`
tells the review bot to look. Skip only a diff with no production code, test, skill or doc change.

### 6. Final Validation

Re-run `/validate-changes` — ensure no new issues introduced. On a stack branch this nested run
invokes `/pr-stack-rebase` again before it diffs (verify-and-publish when already current). If it
reports a leak, unplanned deletions, or new gaps vs the plan, **halt the row ⛔** (as in step 1).

Tests or type-check still red after this step and step 7, with no quality fix available, is a
**⛔ halt** too. The answer is never a workaround.

### 7. Linting & Type Checking

Targeted runs only — lint is already changed-files scoped, type-check runs in the affected packages,
and the tests are **this PR's tests**: the test files it added or changed and the tests that exercise
the files it changed, in every tier (`.agents/skills/testing/references/test-scope.md`). Never a
package's whole `test` script, never the root `yarn test` — CI runs the full suite on push:

```bash
the profile's changed-files lint (`.agents/profile/commands.md` § *Lint changed files*)
the profile's type-check command (`.agents/profile/commands.md` § *Type check*)
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```

`--changed` follows imports only: also run the it and e2e files that reach the changed code by
endpoint, tool or RPC name (`exec <runner> <files…>`). Name the selection in the summary.

## Output Format

```markdown
## /pr-wrap — <changeset basename>

**Row <k> Wrap**: ✅ wrapped @ <sha> · <N> files split · <M> code issues solved | ⛔ <reason>

### Done

| Step | Action                                                                    | Status                                                                                                                               |
| ---- | ------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| 0    | /pr-stack-rebase (stack: always, before any diff)                         | ✅ / n/a                                                                                                                             |
| 1    | /validate-changes → code-cleaning                                         | ✅                                                                                                                                   |
| 2    | /validate-tests (incl. fluent score) → code-cleaning → touched suites migrated within the bound | ✅ N suites migrated / ➖ not planned (no test file changed)                                                                        |
| 3    | /validate-prod-ready → code-cleaning                                      | ✅ / ➖ not planned                                                                                                                  |
| 4    | file length gate → code-restructuring                                     | ✅ / 🔴 N files over the limit (split)                                                                                               |
| 5    | /analyze-clean-code → code-cleaning                                       | ✅ / ➖ not planned                                                                                                                  |
| 5.5  | Review-bar self-review (`review-bar.md`) → fix                           | ✅ N hits fixed · M recorded / no hits                                                                                               |
| 6    | /validate-changes (final)                                                 | ✅                                                                                                                                   |
| 7    | lint:fix + type-check                                                     | ✅                                                                                                                                   |
| 7.4  | migration score (`#<name>`)                                               | advance: ⬆️ Advanced <step> / ➖ Held / ⚠️ Missed → TODO · hold: ✅ Compliant · ✅ Compliant (plan-file edit) · ➖ no migration plan |
| 7.5  | reconcile deferred-work prerequisites                                     | ✅                                                                                                                                   |
| 7.6  | code issues solved in place; TODO rows decided                            | ✅ empty / ⚠️ N open (decisions below)                                                                                               |
| 7.7  | Review `REVIEW.md`, `RISK.md`, `.review-bot/config.json`                     | ✅ current / ✏️ N entries updated                                                                                                    |
| 8    | /wrap-context-docs + `[wf]` rows carried                                  | ✅                                                                                                                                   |
| 9    | stack: readiness gate → title corrected → PR opened ready / `gh pr ready` | ✅ #<N>                                                                                                                              |

- **File Length**: ✅ none over the limit (500 production / 1000 test) / 🔴 `<file>`: was → now (decomposed)
- **Target size**: ✅ none over 10,000 production lines / 🔴 `<target>`: was → now, sweep planned in #<PR>
- **Edges that are not flat**: ✅ none worked in / ✅ cut first in #<PR> / 🔴 `<from>` → `<to>`: sweep planned in #<PR>
- **Binary size**: `<target>` was → now, … (debug build; no threshold yet) / ➖ no binary in the touched packages
- **Code Quality**: X/10 ⭐
- **Tests**: All passing ✅
- **Test readability**: PR's tests min X/10 (fluent ≥ 8 ✅) · suites migrated within the bound: `<path>` (<lines at $mb>, share <n>, <before> → <after>) / none · suites beyond the bound recorded: `<paths>` / none
- **Production Ready**: ✅ Yes
- **Documentation**: ✅ Wrapped

### Decided without review

- Migration score (step 7.4, under a migration plan or a plan-file edit) — the outcome, the step,
  the compliance
  rules checked and their evidence
- Unresolved TODOs and code issues this PR added — the step 7.6 table with its decisions
  _(If empty: "This PR added no open TODOs or code issues.")_
- Cleanups applied (steps 1–3, 5), Minor included
- Review-bar hits recorded instead of fixed (step 5.5), each with where it is recorded
- Files split (step 4), with module layout and before → after line counts
```

## Rules

- Follow the row's TODOs in order; wait for each to complete; never skip a planned or always-run step
- Don't wrap incomplete changesets
- Don't proceed with failing tests
- **Never delete predecessor-owned files or inherited stubs** to shrink a stacked diff. Extra files
  mean leaked ancestor commits; rebase, do not `git rm`.
