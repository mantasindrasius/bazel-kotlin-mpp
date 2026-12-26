# Fluent style — the mandatory shape of every test an agent writes

Every test an agent **writes or rewrites** in this repo follows the
[`fluent-tests`](../../fluent-tests/SKILL.md) skill: three visible acts, a name that reads as a
sentence about behaviour, builders for data, matchers or drivers that state intent, one behaviour per
test. Load that skill and its framework reference **before writing the first test** — it is the
_how_. For Rust, the reference is the `fluent-tests-rust` skill
(`.agents/skills/fluent-tests-rust/SKILL.md`), with this repository's Rust rules in
`.agents/profile/tooling.md` § _Rust case tables_ and § _Rust tests under Bazel_; other languages use
the references under `.agents/skills/fluent-tests/references/`. This file is the repo's _contract_
around it: when it applies, how a test is scored, what a non-fluent suite becomes, and which suites a
Wrap or a refactor PR migrates as it passes through them. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

`fluent-tests` is installed by `aicm` (run `npx aicm install` deliberately — it is not wired to
any install hook) and an install overwrites it. **Never edit it to carry repo rules** — they go here.

## The mandate

| Situation                                                                                 | What is written                                                                                                                                                                                         |
| ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A new test file                                                                           | fluent, every test                                                                                                                                                                                      |
| A new test in an **existing, non-fluent suite**                                           | **still fluent.** The suite's style is not a precedent. Add the builder, matcher or driver the new test needs next to the suite (or in the package's testkit) rather than copying the suite's raw setup |
| A test this change **edits** (strengthened assertions, a reproduction tightened in place) | the edited test is brought to fluent as part of the edit — only that test, not its neighbours                                                                                                           |
| The **rest** of a non-fluent suite                                                        | **migrated in this PR** — by its Wrap, or in a refactor PR before the restructure — when the suite is within the bound of § _Migrating in Wrap and refactor PRs_, in commits of its own that hold no production file. Beyond the bound it is **left alone** and recorded, for a later PR or a migration PR (§ _Migrating a suite_) |

It applies to every command that writes tests — `/plan-red`, `/red`, `/reproduce`, `/plan-ft-dev`
(its testing plan), `/plan-pr-stack` 6e, `/story-red`, `/green` and `/green-100` (tests added for
coverage), `/plan-test-rebalance` (replacement tests), `/fix-tests` (a test rewritten to fix it) — and
to every tier: unit, in-memory integration, e2e, Cypress component, sled. The rhombus decides the tier;
this decides the shape.

A fluent test sitting in a non-fluent file looks inconsistent. Within the bound that lasts only until
the Wrap. Beyond it, it is accepted, and deliberate: the alternative — matching the legacy style —
adds more tests that someone has to migrate later. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

## The score

Each test is checked against ten yes/no questions. A check that cannot apply (no structured data, so
no builder needed) counts as **yes**.

| #   | Check                                                                                                                      | A "no" looks like                                                                                                 |
| --- | -------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| 1   | **Name is a behaviour sentence** — the `describe` + `it` read as one statement of what the system does                     | `should work`, `test 3`, `calls fetchAsset`, the method name                                                      |
| 2   | **Three acts are visible** — Given, When, Then are separable at a glance                                                   | setup, action and assertions interleaved; a second action after the first assertion                               |
| 3   | **Flat** — no `if`, loop, `try/catch`, or early return in the body; at most one `describe` level of nesting under the file | branching on environment or result; a `for` over cases (use `it.each`)                                            |
| 4   | **One behaviour** — one When, and the assertions describe one outcome of it                                                | three scenarios in one test; asserting unrelated side effects                                                     |
| 5   | **Data by builder or factory**, with defaults, overriding only what the test is about                                      | a 15-field literal; a fixture file whose content matters but is not shown (_mystery guest_)                       |
| 6   | **Assertions state intent** — a domain matcher, a driver query, or one structural equality                                 | a roulette of `toBeDefined` / field-by-field checks over internals; asserting a mock of our own module was called |
| 7   | **Concrete, meaningful values**                                                                                            | `Math.random()`, `Date.now()` in an expectation, `foo` / `test123` where the value carries meaning                |
| 8   | **No noise** — setup beyond a few lines lives in a helper, builder or driver; no dead setup, no commented-out code         | 30 lines of wiring above a one-line assertion                                                                     |
| 9   | **Async by event or `eventually`**, never by sleeping                                                                      | `setTimeout`, fixed `wait(500)`, polling loops                                                                    |
| 10  | **Readable cold** — from the name and the Then block alone, a reader new to the code can say what is verified              | the assertion only makes sense after reading the production code                                                  |

**Test score** = checks passed (0–10). **Suite score** = the mean over the suite's tests, one
decimal. Checks 3 and 9 are also the repo's general anti-patterns the profile's test-style section (`.agents/profile/tooling.md` § _Test style_).
so failing either is a defect on its own, not just a lost point.

### Thresholds

| What                                                          | Bar                                                                    | Below it                                                                                               |
| ------------------------------------------------------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| A test **this change wrote or edited**                        | **≥ 8**, and checks 3 and 9 pass                                       | fixed in this PR — `/validate-tests` reports it 🔴, `/pr-wrap` step 2 fixes it. Never recorded as debt |
| A **suite this change wrote** (a new file)                    | suite score **≥ 8**                                                    | as above — the whole file is this PR's                                                                 |
| A **pre-existing suite** this change touched, **within the bound** (§ _Migrating in Wrap and refactor PRs_) | migrated in this PR to a suite score **≥ 8** | the Wrap rewrites until it is. A suite that cannot get there without changing what it asserts falls to the next row, with the reason under **Decided without review** |
| A **pre-existing suite** this change touched, **beyond the bound** | suite score **≥ 7**, counting only the tests this change did not write | a `non-fluent-tests` code issue for the suite (below). Never a reason to fail this PR                  |
| An **oversized** test file (≥ 1000 lines) this change touched | suite score **≥ 8**                                                    | a `non-fluent-tests` code issue with **`Priority: 1`** — § _Oversized test files come first_           |

The two rows for a pre-existing suite replace the single "≥ 7, else a record" row the pack ships. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

Score the tests honestly against the table, one row per test, and keep the per-test rows in the
report: a suite score with no rows behind it is not reproducible, and the next run cannot tell a
real improvement from a generous reading.

## A non-fluent suite is a code issue

A pre-existing suite below 7 becomes a record in the
[code-issue record](../../deferred-work/references/code-issue-record.md) convention, category
**`non-fluent-tests`**, identity `(non-fluent-tests, <test file>, —)`:

```
<package-dir>/docs/code-issues/non-fluent-tests-<test-file-slug>.md
```

```markdown
**Location:** `src/services/pdf-edit-service.it.test.ts` — whole suite
**Category:** non-fluent-tests
**Detected:** YYYY-MM-DD by the fluent rubric (`testing/references/fluent-style.md`), via `/pr-wrap` step 2
**Metrics:** fluent score 4.6/10 · 31 tests · 24 below 8 · most-failed checks: 5 (builders) ×22, 6 (intent) ×19
**Restructure:** not required — a test-only rewrite; see _Migrating a suite_
**Priority:** 1 — oversized, 812 lines <!-- only for a file ≥ 1000 lines -->
```

`/analyze-code-issues` is the writer, as for every category (`.agents/skills/analyze-code-issues/references/targeting.md` § _5b. Judged category: non-fluent
tests_): the score is judged against a fixed rubric rather than computed by a tool, so its `Verified
by hand` section is the per-test score table itself. Everything else is the ordinary contract —
reconcile before writing, one file per suite, `Measurement history` per run, deleted by the commit that
brings the suite to its bar — ≥ 7, or ≥ 8 for a `**Priority:** 1` (oversized) record, which stays
open until then even when the suite has passed 7 — renamed with `**Moved:**` when the file moves.

**Attribution — the one rule that differs from other categories.** `/pr-wrap` 7.6a solves in place
every record a PR _added_. A `non-fluent-tests` record on a **pre-existing** suite is not the PR's,
even though the PR added tests to that file and created the record: the legacy tests it measures
were already there. It is attributed **pre-existing**, kept, and listed in the summary — that is how
it bubbles up to whatever migrates it (below). Only a record on a suite the PR **created** is the
PR's, and the threshold table above has already fixed that one. A touched suite within the Wrap
bound leaves no record to attribute: the PR migrates it, and the migration commit deletes any record
it had. Only a suite beyond the bound keeps a pre-existing record. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

## Migrating in Wrap and refactor PRs

**The operator's policy: a legacy suite becomes fluent when work passes through it.** The Wrap of
every PR migrates the pre-existing suites that PR touched, and a refactor PR migrates the suites it
touches before it restructures, so the style spreads with the work instead of waiting for a
dedicated PR. A bound keeps it proportional: a PR that adds one test to a large legacy file is not
made to rewrite the file. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

### Touched — what counts

A test file that exists at the merge base `$mb` is **touched** when this PR adds, edits or deletes a
test in it (in Rust: a `#[test]` function, or a case of a table), or edits a helper that lives in it
(a builder, an assertion, a fake, a support function its tests call).

It is **not touched** when its only change is mechanical — a `use` path, a renamed symbol, a module
path, edited by hand or by a restructure intent to keep it compiling — or when the PR only splits it
(Wrap step 4). A file of the same crate that the PR never opened is not touched. A suite the PR
**created** is the PR's own (the threshold table), not a migration.

### The bound

For each touched suite whose score, counting only the tests this PR did not write, is below its bar
(7; 8 for a file of 1000 lines or more):

| Case | When | What this PR does |
| --- | --- | --- |
| **The PR's share** | the lines this PR added or removed in the file, whichever is more, are at least **one third** of the file's lines at `$mb` | migrates the whole suite |
| **Small suite** | the file had at most **300 lines** at `$mb` | migrates the whole suite, up to **600 lines at `$mb`** in total per PR for the suites taken under this row alone; past that, the smallest first, and the rest as the next row |
| **Beyond the bound** | neither | migrates nothing beyond the tests it wrote or edited (always fluent, § _The mandate_), and puts the builders, assertions or fakes those tests needed where the rest of the suite can use them. The rest stays: its `non-fluent-tests` record is filed or updated, with a `Measurement history` row naming this PR, the file's lines at `$mb`, the PR's lines and "beyond the Wrap bound" |

The share row is the operator's bound, and it limits itself: the rewrite is at most three times what
the PR already changed in that file. The small-suite row and its two numbers are this repository's
proposal, awaiting the operator
(`docs/agents/deferred-answers/2026-12-23-small-suite-floor-of-the-wrap-bound.md`); until that is
answered, Wraps apply it as written.

```bash
mb=$(git merge-base origin/master HEAD)
# $old is the file's path at $mb and $f its path now; they differ when the PR renamed it
lines_at_mb=$(git show "$mb:$old" | wc -l | tr -d ' ')   # a failure here is a stop, never a zero
pr_share=$(git diff --numstat -M "$mb"..HEAD -- "$old" "$f" \
  | awk '{ add += $1; del += $2 } END { print (add > del ? add : del) }')
```

**What stays for later**: suites beyond the bound, suites touched only mechanically, and every suite
the PR did not touch, however near. They wait for a later PR whose share or size brings them within
the bound, or for a migration PR (§ _Migrating a suite_: ground-softening, the sweep). A file of 1000
lines or more that stays gets `**Priority:** 1` (§ _Oversized test files come first_).

### Order and proof

- **In the Wrap**, the migration is part of step 2: after the tests this PR wrote reach their bar,
  before the file-length gate (step 4). A migrated file is split afterwards, never before.
- **One commit per suite**, holding only that suite's test file and its support module —
  `test(<crate>): <file> in fluent style` — never a production file, and never inside a commit that
  changes behaviour or moves production code.
- **The proof** goes into the Wrap summary and the PR body under `## Test-style migration`, one block
  per suite: the test count before and after; each old test name mapped to its new name or names (a
  case table becomes one named test per case, `.agents/profile/tooling.md` § _Rust case tables_);
  the same Bazel target green before and after, on the same production code; the suite score before
  and after, with the per-test rows. Coverage is compared as well once the profile names a
  code-analysis tool (`.agents/profile/tooling.md` § _Code analysis_); until then the block says it
  was not measured.
- **A test that cannot be rewritten without changing what it asserts** stops that suite's migration:
  revert the suite, treat it as beyond the bound, name the test in its record, and say so under
  **Decided without review**. An assertion is never changed inside a migration.

### In a refactor PR

A refactor PR is any behaviour-preserving restructure: a `Type: Refactor` changeset run through
`/code-restructuring`, a split made at Wrap step 4, or a slice taken out of `cad-engine`
(`docs/architecture/flat-dependencies.md` § _Refactoring order_). The touched rule and the bound are
the same; what differs is **the order**:

1. **Migrate first.** The migration commits come before the restructure's green baseline
   (`code-restructuring` step 1), against the production code as it is at `$mb`. The migrated suites
   are then the restructure's proof: the same tests, green before and after the moves.
2. **Then restructure.** From the baseline on, the PR changes tests only mechanically: paths, names,
   and the moves themselves.
3. **Tests that move with the code** — a slice that takes behaviour out of `cad-engine` takes its
   tests to the new crate — count as touched whatever the size of the file they leave. They are
   migrated in place first, green, then moved. The file they leave is judged by the bound like any
   touched suite, and its share counts the lines the move took out.
4. **The Wrap of a refactor PR** finds those suites migrated already and checks their proof blocks.
   It migrates, before step 4, any suite within the bound that the restructure touched and the plan
   missed.

## Migrating a suite

A migration rewrites a suite to fluent **without changing what it verifies**: same behaviours, same
tier, same coverage, every test green before and after, suite score ≥ 8 after. It is
behaviour-preserving and test-only (no production file in its commits). Within the bound it rides in
the PR that touched the suite (§ _Migrating in Wrap and refactor PRs_). Everything the bound leaves
is migrated by **its own PR**: a stack node of kind **Test-style migration**, whose changeset says
`Type: Test Style` and `Behaviour: preserves` and uses the **test-style** preset. It is not
`Type: Refactor`, since that kind is executed through a `plan.jsonl`. A migration is never a Restructure Prerequisite inside a feature changeset, because it
must not hold up that feature's green; a Wrap migration runs after green, so it holds up nothing.
(Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

There are two shapes, and a stack may use both.

### Oversized test files come first

A test file of **1000 lines or more** that is not fluent (suite score below 8) is the **No. 1
priority** of everything in this section. Its record carries `**Priority:** 1 — oversized, <n>
lines`, is closed only at a suite score of 8, and that line decides order everywhere a migration is
chosen:

- **Planning** — it is the first migration proposed, recommended _do it_, ahead of any other
  softening candidate the change runs into.
- **The sweep and `/fix-pr-stack`** — taken before every other backlog item, and never left behind
  when the sweep closes a partial backlog.
- **Migrate before you split.** A non-fluent test file is never split as it is: the split only
  spreads the raw setup into more files, and the builders and drivers the migration introduces are
  usually most of the lines. Migrate first, then split whatever is still ≥ 1000 along its
  `describe` seams.

The file's `oversized-file` record stays as it is and closes with the same commit when the file ends
below 1000; its _What would close it_ names the fluent migration as the first step.

#### When a PR grows an oversized, non-fluent test file

When this PR takes a test file to 1000 lines or more, or adds to one already there, `/pr-wrap`
step 4 has to split it, and a non-fluent test file is migrated before any split. The bound of
§ _Migrating in Wrap and refactor PRs_ decides whether **this PR** does it, in every mode — the Wrap
row no longer halts to ask. Step 2 has usually decided it already, since a file the PR grew is a
touched suite:

- **Within the bound** (the PR's share is at least a third of the file at `$mb`) → migrated in this
  PR at step 2; step 4 then splits whatever is still 1000 lines or more.
- **Beyond it** — a small PR that happens to land in a large legacy file → **not rewritten and not
  split**: its record gets `**Priority:** 1` and a history row with the two numbers and this
  outcome — under `/yolo-pr-stack` the row names the sweep node — and a later migration PR, a
  softening node or the sweep picks it up.

Either way the decision and its two numbers go under **Decided without review**. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

### 1. Ground-softening — for a suite tests are about to be written into

At planning (`/plan-red` and `/plan-ft-dev` Step 2b, `/plan-pr-stack` Step 2b), check the suites the
change will add tests to: an open `non-fluent-tests` record, or a quick score below 7. Where the new
tests would sit among legacy ones that share setup with them — the builders and drivers the new tests
need are exactly what the migration would introduce — **propose** migrating the suite first, using
the ground-softening presentation (`deferred-work/references/planning-cross-check.md` § _Softening
the ground_). The difficulty it removes is named in this change: _"the 4 new tests need an asset
builder and a stage driver; the suite has neither and builds 20-field literals inline."_

Approved, it is a **stack node placed immediately below the first node that writes into the suite**
— for a standalone `/plan-red` change, that makes it a two-node stack. It needs nothing from the
nodes around it, so it greens in **wave 1**, in parallel. The nodes above do not wait for it: they are
planned and red-tested against the file as it is today, writing their own tests fluent, and when the
migration greens they rebase over it (`## Inherited Restructure — expect rewrite`, as for any
softening node). Declined, make sure the record exists and note the decision in `## Decisions &
Trade-offs`.

### 2. The sweep — the Boy Scout rule at the tail

Every PR's `/pr-wrap` migrates the touched suites within the bound and files or updates the
`non-fluent-tests` records of the ones beyond it. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.) Those records **bubble up**: under `/yolo-pr-stack` the **sweep node**
collects them with the rest of the stack's code issues and closes them, and `/fix-pr-stack`'s
assessment of the stack's code issues does the same for a stack landed by hand. The sweep sits at the
tail, so nothing below waits for it.

The sweep has latitude the softening node does not need: it may rewrite **whole test files the stack
touched**, not only the suites a record names, when the file shares builders or drivers with one
that is being migrated. Its bar is the same — behaviour, tier and coverage preserved, score ≥ 8 — and
it closes every `non-fluent-tests` record it took.

### The toolkit is the implementer's choice

A fluent rewrite is mostly not expressible as `/code-restructuring` intents, and it does not have to
be. Pick what fits the suite: `restructure` operations to move shared setup into a builder or driver
module, a codemod for a repetitive pattern, or a rewrite by hand. Whatever the tool, the proof is the
same and is recorded in the node's `## Verification` at **V2**:

- **Before**: the suite's test count, its test titles, its coverage of the production files it
  exercises (the tiers that ran), its fluent score with the per-test rows.
- **After**: the same tests green, every behaviour from the before-list still asserted (a renamed
  test is mapped to its old title), coverage not lower, suite score ≥ 8.

A test that cannot be rewritten without changing what it asserts was asserting something other than
behaviour — raise it; do not quietly change the assertion inside a migration.
