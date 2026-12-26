# Migration execution — rows 2 and 3 of `/plan-tdd-migration`, and the wrap detail

The detail of the migration preset's development rows (Phase 2) and of the Wrap row (Phase 3).
The planning that precedes them is `.agents/skills/planning/references/plan-tdd-migration.md`.

## Row 2 — Create Behavior Preservation Tests

**Row**: 2 — Preservation tests (`/plan-tdd-migration`). **Purpose**: write tests that verify the
existing behavior before the migration.

**CRITICAL PRINCIPLE**: write tests against the **current implementation** to lock in behavior.

- [ ] Review the changeset's list of behaviors to preserve.
- [ ] Verify the work is on the correct branch (not master/main).
- [ ] For each component being migrated: write tests against the current implementation (State A) that
      capture all existing behavior, focus on **external behavior** rather than implementation details,
      and all **PASS** with the current code. Follow `.agents/skills/tdd/references/testing-practices.md`.
- [ ] Run the tests to confirm they pass with the current code.
- [ ] Commit the tests with the changeset and close row 2 ✅.
- [ ] **CRITICAL** — record for the summary's **Decided without review** (this replaces the former
      test-coverage review, so it is never skipped): the total number of tests and their categories ·
      every test title · clickable links to the test files (`path/to/file.test.ts#LX`) · what behavior
      each test preserves · confirmation that all tests are PASSING (locking in State A).

**Outcome**: comprehensive tests that pass with current code, locking in behavior.
**Quality Gate**: every behaviour the changeset lists to preserve has a test, and every test is green on State A.

## Row 3 — Implement the Migration

**Row**: 3 — Migrate (`/plan-tdd-migration`, using the `/green` procedure). **Skill**: `tdd`
(`.agents/skills/tdd/SKILL.md`) — on Cursor, the `tdd-implementer` subagent. **Uses**:
`.agents/skills/tdd/references/tdd.md`.

**Migration TDD pattern**: the tests already pass (behavior preserved) → refactor the code (change the
implementation) → the tests still pass → if a test fails, the implementation change broke behavior:
fix it.

### Migration Cycle — Implement Changes

- [ ] Implement the migration changes incrementally.
- [ ] **CRITICAL**: keep all tests passing throughout; if tests fail, fix the implementation
      (behavior must be preserved).
- [ ] Focus on code quality and maintainability.
- [ ] Update the changeset with migration progress and tick the Migrate row's completed milestone TODOs.

**Quality Gate**: all tests pass after each migration step (behavior preserved).

### Add New Tests for Improved Implementation

**Command**: `/red` (optional) — only when the migration introduces new testable behaviors.

- [ ] Write tests for new implementation patterns and new internal APIs (if exposed), verify they
      fail before implementation, implement to make them pass, and update the changeset with the test additions.

### Update Documentation

**Command**: `/update-context-docs`.

- [ ] Update the changeset docs with migration progress and tick the Migrate row's completed milestone TODOs.
- [ ] Document the technical decisions made during implementation; track any technical debt discovered.
- [ ] Update the dev docs with new architecture patterns.

**Repeat the migration cycle**: implement, test, document until the migration is complete.

### Run the Migration's Tests

- [ ] Run the migration's tests — the preservation tests and the tests of every migrated file, in every
      tier (`.agents/skills/testing/references/test-scope.md`) — and ensure they pass; CI's full run is
      green on the pushed SHA.
- [ ] **CRITICAL**: verify the behavior preservation tests still pass.
- [ ] Fix any broken tests in unrelated code; verify no test anti-patterns were introduced.

**Quality Gate**: all tests pass, 100% success rate, behavior preserved.

### Close the Migrate Row

- [ ] Commit the migration with the changeset and close row 3 ✅.
- [ ] Record for the summary's **Decided without review** (this replaces the former migration-complete
      review): all behavior preservation tests passing · migration milestones completed · code quality
      improvements achieved · key technical decisions made.

**Quality Gate**: row 3 closed with the green preservation-test count as its evidence.

## Wrap detail

The **Wrap** row's detail, run by `/pr-wrap`; listed here so the plan's TODOs cover the whole lifecycle.

**🚨 VALIDATION STEPS ARE MANDATORY — ALL of them run, NO EXCEPTIONS, and none is skipped regardless
of test/lint status.** In order, to ensure the code is production-ready (each refactor step applies
`.agents/skills/code-cleaning/SKILL.md` — on Cursor, the `refactor` subagent — fixes what the
validation found, keeps the tests passing, and updates the changeset with the fixes applied):

| Validate                    | Checks                                                                                                                                                                                                  | Then refactor                                                                                                             | Quality gate                              |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------- |
| `/validate-changes`         | production threats · testing-infrastructure risks · security vulnerabilities · unsafe code patterns; update the changeset's "Validation Results"                                                        | issues from change validation (production threats, unsafe patterns)                                                       | all critical risks resolved               |
| `/validate-tests`           | test anti-patterns (conditional logic, fallbacks, try/catch) · deterministic behavior · test-specific branches in production code · test quality standards; passing tests do not guarantee test quality | test issues (remove anti-patterns, ensure deterministic behavior)                                                         | all tests meet quality standards          |
| `/validate-prod-ready`      | mock code in production · silent clamps · TODO/FIXME markers · unused code and imports · test-specific branches · fallback logic without consent                                                        | production readiness issues (remove mocks and workarounds, refuse over-cap inputs, address markers, clean up unused code) | production-ready, no mocks or workarounds |
| `/analyze-clean-code`       | function length and complexity · nesting depth · parameter count · magic numbers · duplication                                                                                                          | code quality issues (apply clean code principles, reduce complexity)                                                      | code meets clean code standards           |
| `/validate-changes` (final) | re-run after all refactoring: no new issues introduced, every previous issue resolved; update the changeset with the final validation status                                                            | —                                                                                                                         | clean final validation, ready for PR      |

Each validation's results go into the changeset's "Validation Results" section.

### Linting and Type Checking

- [ ] Run the profile's changed-files lint (`.agents/profile/commands.md` § _Lint changed files_); run the profile's type-check command (`.agents/profile/commands.md` § _Type check_) for every affected package.
- [ ] Run the migration's tests (`.agents/skills/testing/references/test-scope.md`) to confirm they still pass; fix any issue.

**Quality Gate**: no linting errors, no type errors, all tests pass.

### Update and Wrap Documentation

**Command**: `/wrap-context-docs`.

- [ ] Update the changeset with the final migration status; confirm no TODO is open under the rows before Wrap.
- [ ] If the migration is complete, wrap the changeset into the dev docs: apply it to the affected
      package READMEs and dev docs; delete the changeset from `docs/<area>/1-WIP/` once wrapped (not
      archived); delete `{slug}-initial-discovery.md` with it (not archived, not merged into package
      docs); write `{package}/docs/changesets/YYYY-MM-DD-short-description.md`.
- [ ] Update the dev docs to reflect the State B architecture.

**Quality Gate**: documentation reflects the migrated state accurately. `/pr` opens a ready-for-review
PR (it runs the Wrap row first).
