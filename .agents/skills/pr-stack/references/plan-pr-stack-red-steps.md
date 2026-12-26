# `/plan-pr-stack` — pass 2: the red step each kind calls for

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

## Red steps by kind — 6c-bis to 6f

Every step below ends at 6e (the guardrail verified) and 6g (the single commit, `references/plan-pr-stack-pass2.md` § _Step 6g_).

#### 6c-bis — A Refactor node's pass 2 is a layout in plain language, not stubs

Follow
`.agents/skills/code-restructuring/SKILL.md` steps 1–4: record the baseline **once, with coverage on** (green except any
known-red tests it inherits), run `/analyze-code-issues` on the target from that run's coverage,
analyse the seams, and write the restructure changeset's State B, Delta (every file and symbol that
moves, from where to where, in dependency order), Callers per package (attribute-style and
dotted-string references included) and Hand seams. **Write no `plan.jsonl`, and run no
`restructure check --deep`, no dry run and no separate coverage run here** — this node's `/green`
(the Restructure row; `[G]` under `/yolo-pr-stack`) writes the plan from the layout, checks and
dry-runs it, corrects it, and applies it (`.agents/skills/code-restructuring/references/workflow-row.md` § _Workflow row_ has the reason and the
trade-off). Its commit 2 is the baseline and the changeset updates. It has **no acceptance tests and
no failing unit tests**; say so in the report rather than inventing some. **Before it moves on: does
the recorded baseline actually execute the code that moves?** The baseline's coverage answers it.
Where it does not, write the missing test (V1) now, in this same commit — an untested file's green
baseline verifies nothing, and this is the last point at which that is cheap to fix. Then 6e (the
baseline and any gap-filling test are what it verifies and records) and 6g.

#### 6c-ter — A behaviour-changing node's pass 2: two branches, and they are not the same

- **A Bug fix reproduces the defect.** Follow `/reproduce`: find the existing suite that covers the
  affected code (a new suite only when nothing does), and write a test that fails **because of the
  defect** — not because a symbol is missing. Verify the failure mode is the reported one, at the
  tier the rhombus rule picks rather than the tier that is easiest to reach. If the fix needs a
  symbol this node owns that does not exist yet, add that stub per 6d; otherwise skip 6d.
- **A Contract change has no defect to reproduce.** Nothing is wrong today — the contract is being
  _changed on purpose_, so demanding a reproduction is asking for a test of a bug that does not
  exist. Its red step is instead: tests asserting the **new** contract (failing, because the new
  behaviour is not implemented), plus **preservation tests for every part of the old contract that
  must survive** — the technique from `/plan-tdd-migration`, used for the surviving half only.
  `/plan-tdd-migration` alone is **not** the whole owner here: that command requires features to
  remain unchanged, which is exactly what this node does not do. Take the new-contract half from
  `/plan-red`'s behaviour-changing path and continue into 6f for it. A deprecation or removal is
  this branch too: the new contract is that the symbol is gone, the callers moved, or the warning
  fires.

Then 6e and 6g.

#### 6c-quater — A mechanical-migration, infra or test-style node's pass 2 is the recorded proof

There is no new
behaviour to accept and nothing red to write against a missing implementation, so the commit records
the guardrail instead:

- **the baseline** — the suites this node's `## Verification` names, run now, with their pass/fail
  counts written into the changeset as the before-state;
- **the gap-filling tests** — wherever the baseline does not cover what the migration moves, the
  behaviour-preservation test that makes it cover it (V1 before V2, per `/plan-tdd-migration`). This
  is the substance of the commit for most migration nodes;
- **the deterministic command** — for an infra or toolchain node, the V3 command with its full
  before-output recorded (a build, a type-check, a generated-artifact diff, an analyzer count). A
  reviewer must be able to re-run it and compare.

An infra node that can reach **no** executable guardrail at all is the V4 case, and it was approved
in Step 1 — write the numbered procedure and the evidence to be captured, and do not discover the
need for consent here. Then 6e and 6g.

#### 6c-quinquies — A test-rebalance node's pass 2 is the replacement tests, never a deletion

Follow
`/plan-test-rebalance`: the lower-tier tests that must exist **first** are written and green in this
commit, with the equivalence proof that they cover the same code as the tests above them. Those
replacements are **V1-characterisation**, not fail→pass — they are green the moment they are written,
because the behaviour they pin already exists — so the equivalence claim needs its own **V3**
measurement: record `cov-acc unique --tier e2e` before, and the same command after, with the gate
being that every line the plan promised to move down is gone from the after-list. **Nothing is
deleted in pass 2** — the deletion is this node's `/green`, and only after the replacements are
proven. A commit that deletes an e2e test here is a coverage cut with a tidy name. Then 6e and 6g.

#### 6d — Write the compile-only stub API this PR owns

For a node that owns new public symbols
(every Feature node; a bug fix or migration node only where the fix introduces a surface this node
owns). A Refactor or test-rebalance node owns no new surface and skips this step.

- Create the public symbols this PR owns with correct signatures/types; body throws
  `NotImplementedError` (or returns a typed placeholder) and is annotated `// TODO(pr-<k>): implement`.
- Ensure the branch **type-checks and builds** (the profile's build command (`.agents/profile/commands.md` § _Build a package_)) with only stubs —
  this is what lets successors compile against it and every `/green` run concurrently.
- **Never touch a predecessor-owned stub**, however small the change looks. If this PR needs a
  different signature from a predecessor, that is a plan change: stop and raise it.

#### 6e — The guardrail, verified and recorded: every kind, no exception

`/plan-red` Step 8 for a
Feature node.

The verification never changes; what it covers changes with the kind. This is what will catch this
node being wrong, and it is **per PR** — one layer's guardrail says nothing about the next. There is
no review gate here: pass 2 carries on to 6f / 6g, and what each bullet below lists goes into
Step 9's summary under **Decided without review**, one block per node, so the developer sees every
guardrail at the end of the turn rather than one at a time in the middle of it. A guardrail that
cannot be made to hold (a test that will not fail for the right reason, a baseline that does not
execute what moves) is a **halt**: write the node's guardrail row ⛔ with the evidence and the
options (the `pr-lifecycle` skill § _Halts_), stop pass 2 at this layer, and end the turn with the summary.

- **Feature** — for each acceptance test in this PR's changeset, write a fully implemented test (not
  a placeholder) that fails because **this PR's** implementation is missing. Verify each fails for
  that reason. Record the test titles, file paths with line numbers, what each validates, and
  confirmation all are failing.
- **Bug fix / behaviour-changing migration** — record the reproduction test and **the failure
  message it produces**, which is the evidence it reproduces the reported defect rather than a
  missing symbol. For a migration, record the new-contract tests beside the preservation tests.
- **Refactor / mechanical migration** — record the **baseline**: the suites, their pass/fail counts,
  and the evidence they execute the code that will move (for a Refactor, the coverage of the one
  baseline run; there is no plan to verify yet). Name any gap found and the test written to
  close it. There are no acceptance tests here; say that plainly rather than presenting the baseline
  as though it were one.
- **Infra / toolchain** — record the V3 command and its before-output, or the V4 procedure and the
  evidence it captures (with the Step 1 consent line quoted).
- **Test rebalance** — record the replacement tests, green, and the equivalence proof. State
  explicitly that nothing was deleted.
- **Test-style migration** — record each suite's before-state (titles, count, coverage, fluent score
  with per-test rows). There is nothing to be red about; say so.
- **Every kind** — any test this commit writes is fluent (`fluent-tests` skill, ≥ 8 on
  `.agents/skills/testing/references/fluent-style.md`), whatever style the suite it lands in has.

Tick the Red row's `Create failing acceptance tests` and `Run acceptance tests (verify they fail)`
TODOs in this PR's changeset — or, for a node with no acceptance tests, the equivalent items its own template
carries (`Baseline recorded`, `Reproduction verified`, `Verification method executed`).

#### 6f — Failing unit/integration tests

`/plan-red` Step 9, for a node whose commit has an
implementation to be red against: every Feature node, and the new-contract half of a
behaviour-changing migration. A behaviour-preserving node has nothing to be red about; its
equivalent work was 6c-bis / 6c-quater / 6c-quinquies.

- Write comprehensive failing tests for **this PR's own API surface** — main functionality, edge
  cases, error scenarios, API boundaries. Define the public API through test usage. Tests must fail
  for the right reason (missing implementation, not bugs) and must **not** depend on any successor PR
  being green.
- **Check each test against the predecessors' stubs.** A test that drives a predecessor-owned symbol
  still marked `TODO(pr-<earlier>)` cannot pass until that PR is green. For each such test, either:
  - **inject a double** at the seam, when the predecessor is incidental to what the test asserts; or
  - **keep the real object** when the integration _is_ the point — and record the sequencing in this
    changeset's `## Stack Context` → `Greenable independently?` answer **and its `### Green wave`**.
    Keeping the real object is what moves this PR out of wave 1: it is now in the wave above the PR
    whose behaviour the test needs. The waves were planned from intended edges; this step is where
    the _actual_ edges are decided, so this is the moment the grouping becomes true.

  **A wave change here does not re-cut the branches.** The line was derived from the waves in Step 1
  question 8 and the branches exist; re-deriving it now would mean rebuilding the stack. Record the
  corrected wave, fix the PRs this one now blocks or no longer blocks (own changeset only — a
  sibling's row is theirs to fix), and **report the drift in Step 9**: say which PR moved wave, and
  whether the line still leads each wave with its blockers, under **Decided without review**.
  Reordering is the developer's to do, by editing the stack, before any node's Green row runs.

  Do not silently leave it: a test blocked on a predecessor looks identical to a broken test.

- A quick way to find them — every `TODO(pr-N)` for an **earlier** N that this PR's tests reach:
  ```bash
  grep -rn "TODO(pr-" <pkg>/src | grep -v "TODO(pr-<this-k>)"
  ```
- Verify: build passes (stubs), tests fail correctly, **and each failure is attributable to this PR's
  own missing implementation** rather than a predecessor's. Tick the Red row's `TDD Red — write failing
  unit/integration tests` TODO.
- If this step needed more exploration, append it to this PR's `{slug}-initial-discovery.md` as a
  new `## Exploration N` section.
