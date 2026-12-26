# `/green` — Green Phase: Implement Quality Code

## Overview

Implement production-quality code to make failing tests pass. **Code quality > Test passage.** Never compromise code to force tests to pass.

**For the complete workflow, use the `tdd` skill (`.agents/skills/tdd/SKILL.md`).**
**For testing standards, read `.agents/skills/tdd/references/testing-practices.md`.**

## Workflow row

Follows the `pr-lifecycle` skill (`.agents/skills/pr-lifecycle/SKILL.md`). Owns
**Green** (feature, bugfix, story, plan-page presets), **Implement** (infra) and **Migrate** (test-style).
Result: `<n>/<n> green @ <sha>`; for Implement, that the `## Verification` command now produces the
planned after-output; for Migrate, the after-state against the recorded before-state — same tests
green, every behaviour still asserted, coverage not lower, each suite's fluent score ≥ 8. Migrate
has no red tests: it rewrites test files only, with whatever toolkit fits (`restructure` operations,
a codemod, by hand — `testing/references/fluent-style.md` § _The toolkit is the implementer's choice_), and touches no production
file. Halts,
beyond the skill's: the ancestor-functionality gate (0b), a restructure prerequisite that cannot
run cleanly (0.5), a test failure you cannot classify (1), a red test this row owns still failing
with no quality fix (2 — **Result** names the tests). The row closes ✅ only when every red test it
owns passes.

**Row TODOs** — seeded under the planner's implementation milestones:

- Stack rebased, ancestor-functionality gate passed (step 0 — stack branch only)
- Restructure prerequisite executed in its own commit (0.5 — only when the changeset has one)
- Red verified, failing tests reviewed (1)
- Every red test this row owns passes with production-quality code (2)
- Planner's milestones and wiring TODOs done or deferred with a record (3)
- Prerequisites Outcomes and deferred-work records reconciled (3.5)
- Committed and pushed with the row (4)

## Prerequisites

1. **Failing tests must exist, failing for the right reasons** — missing implementation, not test
   bugs (an Implement row has no red tests; its input is the `## Verification` command still
   producing the recorded before-output). Step 1 verifies this by running them.
2. **On a stack branch, step 0 comes first**; **a restructure prerequisite, step 0.5**.

## Workflow

The steps run in this order. Each one that has its own file is read from there:

- Step 0 (with 0a and 0b), stack branches only: `.agents/skills/tdd/references/green-stack-gate.md`
- Step 0.5, only when the changeset has a restructure prerequisite: `.agents/skills/tdd/references/green-restructure-prerequisite.md`
- Step 0.9, only on a Migrate row: `.agents/skills/tdd/references/green-migrate-row.md`
- Steps 1 to 3 and 4: below
- Step 3.5 runs between step 3 and step 4: `.agents/skills/tdd/references/green-deferred-work.md`

### Step 1 — Verify Red, Then Review the Failing Tests

**Run the tests first — never take "there are failing tests" on faith.** Run the suites the
changeset scopes this work to:

```bash
# one test file through the runner — `yarn test <file>` runs whole tiers (testing/references/test-scope.md)
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```

**If nothing is red: halt the row ⛔. The green phase does not run.** Record what you found in
Result and end the turn — do not implement, refactor, or hunt for other work to justify continuing.
Say which of these it is:

- **The planned tests don't exist** — the Red row's work is not on this branch (its commit is
  missing). Result names the Red row as incomplete.
- **All the planned tests already pass** — green was already done here, or (on a stack branch)
  step 0's rebase pulled in an ancestor implementation that satisfies them. Run the
  `/validate-tests` analysis on them and put its verdict in Result; the options are a) the passing
  implementation is the intended one — re-invoke and the row closes ✅ citing the commit that
  satisfied them; b) the tests were weakened into vacuity — the Red row is incomplete.
- **Tests fail to _run_** (build/import/harness errors) — that is not red-for-the-right-reasons;
  fix the harness problem and re-run. When the fault is in the tests themselves, halt and name the
  Red row in Result — do not treat it as license to implement.

**Then confirm each red test is red for the right reason — missing implementation, nothing else.**
Read the actual failure output per test before treating it as work. The right reason looks like an
assertion failing against behaviour that does not exist yet, or a planning stub firing
(`NotImplementedError`, `TODO(pr-<k>)` placeholder). An **environment failure wearing a red suit**
looks like:

- module-not-found / cannot-resolve on a **workspace dependency** — its `dist/` was never built.
  Fresh worktrees hit this constantly: build that dependency first (the profile's build command, `.agents/profile/commands.md` § _Build a package_),
  it is a prerequisite, not a finding.
- missing generated code (`src/protogen`, WASM artifacts) after a branch switch — regenerate
  (`gen:protos`, `yarn build:rust`), don't implement around it.
- ports in use, timeouts, stale caches/venvs, wrong toolchain — infrastructure, not requirements.
- a failure in tests **outside this changeset's scope** — somebody else's problem to triage, not
  this green phase's input.

Fix the environment and **re-run**; only what is still red afterwards is the green phase's input.
Implementing against an environment failure builds the wrong thing to a broken signal — and
"fixing" it by touching the test or the harness config to change the failure shape is the same
mistake. If a test fails for a reason you cannot classify as either, halt the row ⛔ with the failure
output in Result rather than guess.

With red tests confirmed — red for the right reasons — understand what needs to be implemented:

- Which tests are failing?
- What functionality do they require?
- What API do tests expect?

### Step 2 — Implement Production-Quality Code

**On Cursor**: delegate this step to the `tdd-implementer` subagent
(`.cursor/agents/tdd-implementer.md`), giving it the failing tests' location and names, any context
about the feature, and the expected API. It reports back when done — tests may or may not pass, and
quality is still the priority.

**On other harnesses**: implement directly; the `tdd` skill folds in the same behaviour.

Either way:

- Analyze failing tests to understand requirements
- Implement production-quality code
- Focus on correct, quality implementation
- Verify each step with test runs
- Use minimal but proper implementation
- Keep tests unchanged (unless absolutely necessary)

**IMPORTANT**: If implementation is correct but tests still fail:

- DO NOT compromise code quality to force passage — never hack a test green
- May indicate test issues or incomplete understanding
- Better to have quality code with failing tests than bad code with passing tests — but the row
  then halts ⛔, naming the tests, instead of closing ✅

### Step 3 — Complete the Planner's TODOs Under the Green Row

Some work can only be done **after** the implementation exists and tests pass — most commonly
wiring the **live demos / examples** that a feature ships with so they actually exercise the new
capability at runtime (not just flipping a documentation flag). The originating skill records these
in the active changeset as TODOs under the Green row.

This is a **generic contract** any planning skill can rely on:

1. Locate the active changeset for this work in `docs/<area>/1-WIP/` (the one whose **Related
   Documentation** / scope matches the tests you just made pass).
2. Read the open TODOs under its Green row (an older changeset may still carry them in a
   `## TODOs After the Green Phase` / `## Post-Green TODOs` section). If there are none, skip this step.
3. Execute **every** open one as part of the green phase — these are real
   implementation/wiring tasks, held until now only because they depend on the finished code.
4. Verify each one actually works (e.g. a wired demo must render with no console errors in both its
   panels and any toggles), then tick it `[ ]` → `[x]` in the changeset.
5. If a task genuinely cannot be completed, it is a **deferral**, and a deferral is governed by
   **step 3.5** below. Leave the TODO open, annotate **why** inline, and write the
   `<package-dir>/docs/todo/` file. Never silently drop it.

Do this before declaring the green phase done. The TODOs under the Wrap row (status flags,
changelog entries) are doc bookkeeping for `/wrap-context-docs` and are **not** part of this step.

### Step 4 — Commit, Push, Close the Row

Every branch: close the row and commit it **with** the green work — the relevant files only, never
`--no-verify`, never amend — then push. 4a and the milestone cadence in 4b apply only on a stack
branch, after step 0.

**4a. Stack branch — stay inside this PR's boundary**

- Implement **only the symbols this PR owns** — the `TODO(pr-<this-k>)` stubs planning left for you.
- **Never implement a predecessor-owned symbol**, however small the stub looks. The changeset's
  `## Inherited Dependencies — do not implement here` table lists them; they stay stubs in this
  branch. Two PRs implementing the same symbol is a guaranteed conflict, and the owning PR's tests
  are the ones specifying it.
- **Never implement successor behaviour**, and never make a test here assert it.

**4b. Commit and push**

Work sitting unpushed in one worktree is invisible to reviewers — and, on a stack branch, which is a
successor's **base** and a row in a registered stack, to every successor. So when green finishes:

```bash
git add <the green work> docs/<area>/1-WIP/<changeset>.md
git commit                        # never --no-verify, never amend
git push origin HEAD              # pushes the current branch without trusting its name
gh stack view                     # stack branch: confirm no ⚠ on this branch
```

On a stack branch the cadence below applies.

**Do not save it all for the end.** The end of green is the _latest_ a stack branch may be pushed, not
the cadence: push **each milestone** as it lands — an owned symbol going stub → real, a test group
going green, a Green-row TODO wired, and above all a **signature change to an owned symbol**, which
goes out on its own immediately because successors compile against it. Successors only get behaviour
you have pushed; anything held locally keeps them building against a stub.

**A milestone is production code that already passes its tests** — a finished slice, not a progress
checkpoint. Two hard preconditions: the slice's own tests are green (run them), and the branch still
**builds**. Other tests in this PR may still be red for parts you have not implemented yet; never the
ones covering what you just pushed. **Never push half-finished implementation to "share progress"** —
scaffolding or code that works for one case is worse for a successor than the stub it replaces, because
a stub is honestly unimplemented while half-working behaviour surfaces as _their_ bug. Not finished and
green? Leave the stub and push when it is.

When a milestone clears a successor that a later green wave was waiting on, **say so** and update that row in
so that worktree knows to run `/pr-stack-rebase` and pick it up. Its `## Stack Context` is theirs to
update, not yours to edit from here.

If the push is rejected because the base moved, **do not** run `gh stack sync` / `gh stack rebase`
from this worktree — they cascade over the whole stack and will fail on (or clobber) branches pinned
by other worktrees. Run **`/pr-stack-rebase`**, which rebases and force-pushes this branch only.

**4c. Summary** — the commits and the step 3.5d report under **Done**; tests touched and why, and
deviations from the changeset's design, under **Decided without review**. On a stack branch, keep
this worktree: the changeset's remaining rows run here too.

## What NOT to Do

- ❌ Don't add workarounds to make tests pass
- ❌ Don't add a test that is not fluent — a test green adds (a missed edge, a coverage gap) meets
  the same bar as the red ones (`.agents/skills/testing/references/fluent-style.md`)
- ❌ Don't use environment detection to force passage
- ❌ Don't ignore errors indicating real problems
- ❌ Don't hardcode values just to pass tests
- ❌ Don't add `process.env.NODE_ENV === 'test'` branches
- ❌ Don't add try/catch blocks just to swallow errors
- ❌ Don't refactor existing code (unless necessary)
- ❌ Don't add extra features not covered by tests
- ❌ Don't focus on optimization or performance
- ❌ Don't make significant test structure changes
- ❌ Don't leave a gap with no record — an open TODO, an unwired demo, or a `TODO` in code with
  nothing in `<package-dir>/docs/todo/` explaining it

**CRITICAL**: If tests fail, fix the implementation, not the test.

## Implementation Quality Principles

**CRITICAL**: Never compromise these for test passage:

### ✅ Acceptable - Quality Production Code

```typescript
// ✅ Real production implementation
export function processData(input: Data): Result {
  if (!input || !input.value) {
    throw new Error('Invalid input');
  }

  return {
    processed: transformValue(input.value),
    timestamp: Date.now(),
  };
}
```

**If tests fail with this quality code:**

- Document why they fail
- Investigate test vs. implementation mismatch
- DO NOT add workarounds

### ❌ NOT Acceptable - Compromised Code

```typescript
// ❌ Hardcoded for tests
export function processData(input: Data): Result {
  if (input.value === 'test-value') {
    return { processed: 'expected-output', timestamp: 123 };
  }
  return { processed: '', timestamp: 0 };
}

// ❌ Test-specific branch
if (process.env.NODE_ENV === 'test') {
  return mockData;
}

// ❌ Workaround to force passage
try {
  return realImplementation();
} catch {
  return fakeResult; // Just to make test pass
}
```

**These are NEVER acceptable** - even if tests fail without them.

## Keep It Clean

Never put "red phase" or "green phase" in code comments, test descriptions, or production code.

## Update Documentation

**If a changeset or dev doc exists**: update it with implementation status, and record any
`FIXME`/`TODO` markers the implementation introduced (`file:line`) so they are not lost. A marker
that stands for **deferred planned scope** also needs its `<package-dir>/docs/todo/` file (step 3.5) — the
marker says where, the file says why and who agreed.

## Success Criteria

- ✅ Quality implementation complete (production-quality, not fake)
- ✅ Minimal implementation (no over-engineering)
- ✅ Tests remain largely unchanged
- ✅ No workarounds added
- ✅ Code quality NOT compromised
- ✅ Every red test the row owns passes — else the row is ⛔, never ✅
- ✅ Steps 0–3.5 done as written: the Green row's TODOs, the restructure prerequisite, every
  `## Prerequisites` Outcome cell, and the deferred-work records reconciled

**See also**: `/green-attack` (exploratory alternative), `/green-100` (the coverage-gated variant),
`/validate-changes` (checks the implementation against the plan), the `code-cleaning` skill
(refactor; on Cursor, the `refactor` subagent).
