# Plan TDD Migration — planning a code migration without feature changes

A complete, actionable plan for code migrations, refactoring and architecture changes that
**do not modify features**: technical improvements that keep existing behavior.

**Use it for**: refactoring without changing features · migrating to new architecture patterns ·
updating dependencies or frameworks · improving code quality or performance · changing
implementation without changing behavior.

**Prerequisites**: the user has described the migration; context about the affected code and
packages; a clear understanding that **features must remain unchanged**.

## Workflow row

The command follows the step contract in `.agents/skills/pr-lifecycle/SKILL.md`. It writes the
changeset's `## Workflow` from the **migration** preset and owns its rows 1–3, run in order, each
closed before the next starts:

| Row | Step               | Procedure                                                                                                                           | Result it records                                |
| --- | ------------------ | ----------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| 1   | Plan               | Steps 1–3 below, `## Plan Template Format`                                                                                          | changeset path + per-package baseline counts     |
| 2   | Preservation tests | `.agents/skills/planning/references/migration-execution.md` § _Row 2 — Create Behavior Preservation Tests_                          | `<n> tests, green on State A @ <sha>`            |
| 3   | Migrate            | `.agents/skills/planning/references/migration-execution.md` § _Row 3 — Implement the Migration_ through _Run the Migration's Tests_ | `migrated, <n> preservation tests green @ <sha>` |

The Wrap row (`/pr-wrap`) works through `.agents/skills/planning/references/migration-execution.md` § _Wrap detail_.
What the former checkpoints showed goes into the summary under **Decided without review**.

Writing the rows, nest the plan-derived TODOs under the row that does them: migration milestones
under Migrate; under Wrap the wrap obligations (always `Verification executed — result recorded`)
plus the optional `/pr-wrap` steps this migration needs (`.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, _Row TODOs_), which `/pr-wrap` may extend if scope grows.

### Row TODOs

Seeded under each row when it starts; a re-run resumes at the first open one:

- Plan: `Migration context and per-package baseline recorded` · `Initial discovery written` ·
  `Changeset with State A/B, strategy, preservation plan, rollback` · `Rows and their TODOs written`
- Preservation tests: `Preservation tests written against State A` · `All green on State A` ·
  `Committed with the changeset`
- Migrate: `Migration implemented, preservation tests green throughout` · `The migration's tests
  green (test-scope.md), full suite green in CI` · `Committed with the changeset`

### Halts

Beyond the skill's: the baseline cannot be established — a broken build or an unexplained failure in a
package being migrated (row 1); a preservation test cannot pass on State A without changing it
(row 2 — the "preserved" behaviour is not what the code does, so the plan is wrong); a preservation
test turns red and cannot be made green without changing its assertion, i.e. the migration changes
behaviour (row 3 — options _fix the migration_, _re-plan as a contract change under `/plan-red`_).

## Step 1: Gather Migration Context

**Before switching to Plan mode**, gather information about the migration.

1. **MANDATORY**: use the structured-question tool — `AskQuestion` on Cursor, `AskUserQuestion` on
   Claude Code — for requirements gathering. Never skip it and never assume the migration's details.
   Ask about: what code/architecture changes · the motivation · the affected packages/components ·
   technical constraints · the target architecture/pattern · breaking changes to internal APIs.
   Present organized multi-select widgets when appropriate. Wait for the answers before
   proceeding — this is the planning interview, which stays.

2. **MANDATORY**: run the tests of the affected code to establish the pre-existing baseline:

   ```bash
   # The tests of the code being migrated — not the package's whole suite, and never the root
   # `yarn test` (.agents/skills/testing/references/test-scope.md § Baselines)
   the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*) over the files being migrated
   ```

   A migration across many modules or packages is an exceptional change: its full run is CI's
   (`.agents/skills/testing/references/test-scope.md`), recorded as `full suite — pending CI @ <sha>`.

   Document results **per affected package**: package names tested · total test count (passing /
   failing / skipped) · pre-existing failures in the packages being migrated · execution time ·
   pre-existing warnings or issues. This separates clean baseline from new issues, prevents "did the
   migration break this?", enables accurate validation, tells the user about existing issues in the
   areas being modified, is critical for behavior-preservation verification, runs faster (minutes,
   not hours) and sets clear scope boundaries for the migration.

3. Document the initial migration context: what is changing (code/architecture, not features) ·
   motivation (performance, maintainability, modernization) · affected packages and components ·
   high-level technical approach.

**Outcome**: clear understanding of the migration scope and approach + the pre-existing test baseline.

Example baseline:

```
Pre-existing test baseline (packages being migrated):
- @acme/old-parser: 123 passing, 3 failing
- @acme/new-parser: 89 passing, 0 failing ✅

Pre-existing failures in @acme/old-parser:
1. "should handle malformed input gracefully"
   - Error: TypeError: Cannot read property 'length' of undefined
   - Location: test/parser.test.ts:67
   - Cause: Known bug in legacy code
   - Tracking: Issue #234

Note: Migration should preserve these test results (failing tests
should still fail for same reasons after migration).
```

## Step 2: Switch to Plan Mode

**After gathering context**, switch to Plan mode for collaborative technical planning — discuss the
migration strategy, explore several refactoring approaches and their trade-offs, let the user guide
technical decisions, design the changeset and milestones together, and make the behavior
preservation strategy clear.

- **On Cursor**: use the `SwitchMode` tool with `target_mode_id: "plan"` and the explanation
  "Migration context gathered, switching to Plan mode for collaborative technical planning and
  changeset creation".
- **On other harnesses**: enter the harness's plan mode (in Claude Code, `/plan`), or ask the user to
  switch to it before continuing.

Plan mode is the planning interview, held **before** the changeset is written. Once the changeset
exists, nothing in rows 1–3 waits for the developer except a halt.

## Step 3: Create Migration Changeset

**In Plan mode**, work with the user to:

1. **Discuss the migration strategy**: approaches, trade-offs, implementation steps.
2. **Create the changeset**: run `/plan-ft-dev`, which starts it per
   `.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_ with the **migration** preset.
3. **Section order — CRITICAL**: put the entire Plan-mode discussion/document **after**
   `## Initial Discovery`, never as the first section. It preserves the collaborative planning
   context, why approaches were chosen over others, and the technical decisions and constraints.
4. **Document the pre-existing baseline** in a "Pre-existing Baseline" section: the Step 1 results
   per affected package (not the full suite) · each pre-existing failure with name, error and cause ·
   pre-existing warnings or issues · a note that only the migrated packages were tested (scope
   boundary) · the statement that these issues existed BEFORE the migration. Report it in the summary
   so the developer sees the existing issues; the same tests are verified after migration.
5. **Generate a detailed TODO list** covering planning through production readiness.
6. **Define the behavior preservation tests** that keep existing features unchanged.
7. **Deliver the plan** once it is fully formed (overview, State A/B, affected packages, strategy,
   preservation approach, detailed TODOs, success criteria): **on Cursor** call the `CreatePlan`
   tool — it hands a Plan-mode plan over to be written — and never finalize the plan as plain text;
   **on other harnesses** present it inline in the template's order as the last step of the
   planning interview.
8. **Close row 1** ✅ with the changeset path and baseline counts, and start row 2.

The changeset includes: **Affected Packages** (ALL being migrated) · **State A (Current)** ·
**State B (Target)** · **Migration Strategy** · **Behavior Preservation** · **Implementation
Milestones** (TODOs nested under the Migrate row) · **Testing Plan** · **Rollback Strategy** ·
**Technical Decisions** · **Row TODOs** (the `[wf]` rows with their TODOs nested — the only
checkboxes in the changeset). No feature documentation: this is internal refactoring only.

## Plan Template Format

The template shows the markdown **body structure**. The plan's frontmatter `todos:` array holds
**granular** workflow steps (planning → migration → production readiness), not only phases. Either
way the changeset written from it carries `[wf]` rows (the migration preset), and the plan's TODOs
are those rows' detail.

```markdown
# Migration Implementation Plan: [Migration Name]

## Overview

[Brief description of what we're migrating and why]

## Affected Packages

- `@acme/package-name` - [what's changing technically]

## Pre-existing Test Baseline

[Per-package baseline from Step 1 — pass/fail counts, known failures, scope]

## Workflow

[The migration preset from the `pr-lifecycle` skill § _Presets_, with the plan's TODOs nested under
the row that does them — the only checkboxes in the document:]

- [wf 1] ⏳ `/plan-tdd-migration` Plan — changeset, recorded baseline, initial discovery ·
  - [ ] Write `{slug}-initial-discovery.md`
  - [ ] Create migration changeset — first content section is `## Initial Discovery`; Plan-mode discussion after that
- [wf 2] ⬜ `/plan-tdd-migration` Preservation tests — green against the baseline, committed ·
- [wf 3] ⬜ `/plan-tdd-migration` Migrate — preservation tests still green ·
  - [ ] Milestone 1: [migration step] (the `/green` procedure; `/red` for new tests if needed)
  - [ ] Run the migration's tests (`.agents/skills/testing/references/test-scope.md`); the full suite is CI's
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] Validate tests (`/validate-tests`)
  - [ ] Validate production readiness (`/validate-prod-ready`)
  - [ ] Analyze code quality (`/analyze-clean-code`)

## Migration Strategy

### State A (Current)

### State B (Target)

### Migration Approach

[High-level steps and key technical decisions]

### Behavior Preservation Strategy

[How to ensure features remain unchanged]

## Workflow Summary (Detailed in TODOs)

- Phase 1 Planning: gather context and per-package baseline; create the changeset (`/plan-ft-dev`) in `docs/<area>/1-WIP/`
- Phase 2 Implementation: preservation tests (row 2) pass on State A; migration cycle (row 3) —
  implement (the `/green` procedure), keep tests passing, optional new tests (`/red`), update docs
  (`/update-context-docs`); run the migration's tests, the full suite is CI's
- Phase 3 Production Readiness (ALL MANDATORY — row 4, `/pr-wrap`): validate changes → validate
  tests → validate production readiness → analyze code quality (each fixed through `code-cleaning`)
  → final validation → lint and type-check → wrap documentation (`/wrap-context-docs`); open the PR
  ready — the wrap's last act, not a TODO

## Technical Decisions

## Risks and Mitigations

## Rollback Strategy

## Success Criteria

[What "done" looks like — all tests pass, behavior preserved, code quality improved]
```

Frontmatter `todos:` — one item per step, each with `id`, `content` and `status`
(`pending` / `in_progress` / `completed`): `planning-context` (Step 1 + baseline) ·
`planning-discovery` (write `{slug}-initial-discovery.md` before the changeset) · `planning-changeset`
(opens with `## Initial Discovery`; Plan-mode discussion after it) · `dev-behavior-tests` (row 2:
passing on State A, committed) · `dev-migrate` (row 3: the `/green` procedure, `/update-context-docs`) ·
`dev-run-all-tests` (the migration's tests; full suite green in CI) · `prod-validate-changes` ·
`prod-refactor-changes` · `prod-validate-tests` · `prod-refactor-tests` · `prod-validate-ready` ·
`prod-refactor-ready` · `prod-analyze-quality` · `prod-refactor-quality` · `prod-final-validation` ·
`prod-lint-typecheck` (the profile's changed-files lint (`.agents/profile/commands.md` § _Lint changed files_); the profile's type-check command (`.agents/profile/commands.md` § _Type check_) for every affected
package) · `prod-wrap-docs` (`/wrap-context-docs`, when the PR is set ready for review). Mark the
validation items MANDATORY; expand or merge TODOs as needed, keeping validation steps separate. The
`## Workflow` rows are the sequence; the TODOs are their detail.

## Best Practices

- **Context gathering**: always use the structured-question tool; understand State A, define State B,
  list every affected package, clarify constraints (technical limits, backward compatibility).
- **Technical planning**: ask questions to clarify technical ambiguities; explore several migration
  paths and their trade-offs; plan incrementally in safe, testable steps; capture the rationale for
  technical choices; define the rollback; define the behavior preservation strategy.
- **Execution**: test first (preservation tests before changing code); keep tests passing throughout;
  migrate incrementally, verifying each step; close each row by recording its evidence in its `[wf]`
  row and putting what a reviewer would want to see in the summary — never pause for it; update the
  changeset as the migration proceeds; use the migration to improve code quality.
- **Behavior preservation**: write tests against current code to lock in existing behavior; test
  external behavior (what, not how); if tests fail, fix the implementation; add integration tests
  for end-to-end behavior; the user tests the critical paths manually after the migration.

## Key Differences from Feature Development

- No feature documentation — features do not change.
- Behavior preservation tests are written against current code first, and they **pass** before implementation.
- The focus is refactoring: improve code without changing behavior; State A → State B describes a
  code/architecture transition, not a feature transition.
- The same as feature development: Plan-mode collaboration, changeset tracking, a TDD cycle
  (preservation tests first, then the Migrate row keeps them green), mandatory validation steps, and
  `[wf]` rows under the same step contract; only the preset differs.

## What the Summary Carries Instead of Checkpoints

The two former review checkpoints are gone. Their content is reported, not asked about; a
developer who wants to look before migrating edits the `[wf]` rows (an extra row, a different
command) and the command follows it.

- **After row 2**, under **Decided without review**: every test title with its file link, what
  behaviour each preserves, how complete the coverage is against the changeset's preserve list, and
  confirmation that each is PASSING on State A. This is the safety net the migration relies on, so it
  is never left out.
- **After row 3**, under **Decided without review**: the migrated code structure, the preservation
  tests still green, the milestones completed and the technical decisions made. A behaviour change
  discovered here is a ⛔ halt (`.agents/skills/planning/references/plan-tdd-migration.md` § _Halts_), not a summary line.

## Migration Plan Success Criteria

A successful migration plan: gathers the migration context with the structured-question tool
(Step 1) · switches to Plan mode (Step 2) · creates a comprehensive changeset in Plan mode (Step 3) ·
includes all phases (Planning → Migration → Production) · has detailed TODOs with clear actions and
commands · defines the behavior preservation strategy · writes `## Workflow` from the migration
preset and closes rows 1–3 with evidence · references the correct commands and skills · includes
every PR wrap step as an individual TODO · emphasizes behavior preservation throughout · is
actionable and easy to follow.

## Related

Commands: `/plan-ft-dev` (technical planning and changeset creation) · `/red` (optional additional
tests) · `/green` (the procedure row 3 uses) · `/update-context-docs` · `/validate-changes` ·
`/validate-tests` · `/validate-prod-ready` · `/analyze-clean-code` · `/wrap-context-docs` · `/pr`
(opens a ready-for-review PR; runs the Wrap row first).

`.agents/skills/pr-lifecycle/SKILL.md` (the migration preset and the step contract) ·
`.agents/skills/tdd/references/tdd.md` · `.agents/skills/tdd/references/testing-practices.md` ·
`.agents/skills/coding/references/coding-practices.md` ·
`.agents/skills/planning/references/dev-doc.md` · `.agents/skills/pr-lifecycle/references/changeset.md` ·
skills `tdd` (`.agents/skills/tdd/SKILL.md`) and `code-cleaning` (`.agents/skills/code-cleaning/SKILL.md`).
