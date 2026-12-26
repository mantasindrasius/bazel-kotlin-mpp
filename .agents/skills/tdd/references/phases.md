# The TDD phases: red, green, green-attack, refactor

## TDD Cycle

Use this skill as the single entry point for TDD execution. It replaces the narrower red/green execution prompts as a standalone skill.

The `test-writer` and `tdd-implementer` behaviours are folded into this skill. On Cursor those
subagents still exist (`.cursor/agents/`) and remain the preferred way to run the red and green
phases there; elsewhere this skill carries the same behaviour directly.

### Step 0 — Start with the right test level

Before unit-level red/green work, choose the right starting point:

- For a planned feature, begin with failing acceptance tests — the feature preset's Plan and Red rows
  (`/plan-red`, `.agents/skills/planning/references/plan-red.md`).
- For a reported bug, begin with a failing reproduction test using `.agents/commands/reproduce.md` (procedure: `.agents/skills/tdd/references/reproduce.md`).
- For a focused behavior change, begin directly with a red test.

### Red Phase — Write Failing Tests

**Before any implementation**, write comprehensive failing tests:

1. **Define the public API** through test usage
2. **Write descriptive test names** that explain behavior
3. **Set up clear assertions** for expected outcomes
4. **Verify tests fail** for the right reasons (missing implementation, not bugs)
5. **Write them fluent** — load the `fluent-tests` skill (`.agents/skills/fluent-tests/SKILL.md`)
   first. Mandatory even when the suite you add to is not fluent; leave the suite's other tests
   alone. Bar and scoring: `.agents/skills/testing/references/fluent-style.md`

**Run tests** to confirm they fail as expected.

**Purpose**: Capture requirements and desired behavior before coding begins.

### Green Phase — Make Tests Pass

**Verify red first — run the tests.** If nothing is red, the green phase does not run: halt the
row and record whether the tests are missing (the Red row is incomplete), already passing (green is
done — validate, don't re-implement), or failing to run (fix the harness). Never invent
implementation work to justify continuing.

**And verify each red test is red for the right reason** — an assertion against missing
implementation or a planning stub firing, not an environment failure (unbuilt workspace deps,
missing `protogen`/WASM artifacts after a branch switch, ports, stale caches). Fix the environment
and re-run; only what is still red afterwards is green-phase input. See `.agents/skills/tdd/references/green.md` § _Step 1_.

**Implement minimal code** to make all failing tests pass:

1. Focus on functionality over form
2. Write just enough code to satisfy tests
3. Keep test changes minimal - tests define requirements
4. Avoid over-engineering at this stage

**Run tests** to confirm they all pass.

**If tests are difficult to pass**:

- Do NOT skip the tests
- Do NOT remove assertions
- Do NOT add workarounds or false positives
- Halt the row with the challenge and the options

**Purpose**: Create working implementation with minimal code changes.

**Restructure prerequisite:** (records live in `<package-dir>/docs/{todo,code-issues}/`; the rules in `.agents/skills/deferred-work/`) if the changeset's
`## Prerequisites` names one, it runs **before** any
implementation (`.agents/skills/tdd/references/green-restructure-prerequisite.md` § _Step 0.5_). Implementing on top of a structure that is
about to move means writing the code twice. The baseline is _green except this changeset's own
planned red tests_ — those are listed as known-red; anything else red is still a stop.

**Stack branch:** before implementing, follow `.agents/skills/tdd/references/green-stack-gate.md` § _Step 0_ — run
`/pr-stack-rebase`, then halt the row ⛔ if required ancestor functionality is still a stub.

**The goal is the full planned scope.** If something cannot be finished, that is a deferral, not a
scope decision you make alone: it needs a named blocker, refuted alternatives and the developer's
recorded consent — asked for by halting the row with _finish it / defer with blocker X / re-plan_, and
recorded from their answer on re-invocation — written to a `<package-dir>/docs/todo/` file (`deferred-work/SKILL.md`,
`.agents/skills/tdd/references/green-deferred-work.md` § _Step 3.5_). "It is hard" and "the session is long" are not blockers. Silence is not
deferral.

### Green-Attack Phase — Explore without forcing passage

Use an exploratory implementation pass when the right fix is still unclear.

- Run the failing tests.
- Investigate multiple implementation approaches.
- Add diagnostics and logs if needed.
- Keep tests intact and do not skip them.
- Treat learning and narrowing the solution as success, even if tests still fail at the end.

Use `.agents/skills/tdd/references/green-attack.md` as the source workflow when you need a deeper exploratory pass.

**Stack branch:** the same pre-run as `/green` — rebase first, then the ancestor-functionality gate.

### Refactor Phase — Clean Up Code

**Improve code quality** while keeping all tests green:

1. Add proper TypeScript typing and remove `any` types
2. Follow clean code principles - small methods, reduced nesting
3. Extract duplicated logic
4. Ensure production readiness

**Run tests** after each refactoring to ensure they remain green.

**Purpose**: Polish implementation while maintaining test coverage and functionality.

## Phase Transitions

Follow this strict flow:

- **Red → Green**: Only proceed when you have comprehensive failing tests
- **Green → Refactor**: Only proceed when all tests are passing
- **Refactor → Red**: Start next feature cycle with new failing tests

**Never skip phases.** Each phase has a specific purpose in ensuring code quality.

## Quality Gates

Before closing the phase's row ✅:

**Red Phase**:

- ✓ All new tests fail initially
- ✓ Tests fail for the right reasons
- ✓ Test names clearly describe behavior
- ✓ Edge cases are covered

**Green Phase**:

- ✓ All tests pass
- ✓ No tests were skipped or removed
- ✓ No workarounds or false positives
- ✓ Implementation is minimal and focused
- ✓ Restructure prerequisite executed first, in its own commit (or the changeset named none)
- ✓ Full planned scope delivered — anything deferred has a `<package-dir>/docs/todo/` file with a named
  blocker and recorded consent, and resolved records are deleted

**Refactor Phase**:

- ✓ All tests remain green
- ✓ Code quality improved
- ✓ TypeScript types are proper
- ✓ Production ready
