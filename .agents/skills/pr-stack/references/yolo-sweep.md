# `/yolo-pr-stack` — the sweep node

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## The sweep node — no new code issue leaves this stack

Planning, implementing and wrapping a stack leaves debris: `docs/code-issues/` records that
`/pr-wrap` added or reopened, stack-shared files it declined to split (`references/yolo-pipeline-stages.md` § _Stage W — the Wrap row_), and TODOs recorded
under `<package-dir>/docs/todo/`. `/yolo-pr-stack` ends by planning **one extra node at the tail**
whose job is to pay all of it down. **No code issue the stack added or reopened may exit the stack.**
A TODO may, but only by the developer's decision.

The node's scope cannot be known in pass 1, so it is **reserved** at the decomposition question and
**planned after the pipelines drain** (`references/yolo-completion.md` § _The completion gate, with pipelines running_, step 3, after the cascade).

### Collect

From the orchestrator, against the stack's tail, once every other ledger row is `done`:

```bash
mb="$(git merge-base origin/master origin/pr-<N>-<slug>)"
git diff --name-only --diff-filter=AM "$mb"..origin/pr-<N>-<slug> -- '*/docs/todo/*.md' '*/docs/code-issues/*.md'
```

Then run `/analyze-code-issues` on every package the stack touched and diff its findings against the
records at `$mb`: a finding that is not in the base records, or whose measurement got worse, is
**added or reopened by this stack** even if no `/pr-wrap` recorded it. Pre-existing records the stack
did not touch are out of scope. The list is the sweep's backlog; put it in the ledger.

**Every target that passed the size limit is in the backlog too**: one with over 10,000 production lines at the tail
that was below at `$mb` (`docs/architecture/flat-dependencies.md` § _Size_). The sweep splits it, one part for each PR. (Local edit — size of a target: `.agents/profile/local-edits.md`.)

**Every edge that is not flat that a node worked in without cutting it first is in the backlog too**: the rows
`sweep` of the `## Edges that are not flat` sections of the stack's changesets, and an edge of the allowlist, or an edge to
the implementation of a deep module where its `:api` belongs, that a node's diff changed code with
(`docs/architecture/flat-dependencies.md` § _Edges that are not flat_). The sweep cuts it, one edge for each PR, right after
the work, and deletes its line of the allowlist and of `MAY_STAY`. (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)

**`Missed migration step` TODOs are in the backlog too** — each one a step of a migration plan
that a node's `/pr-wrap` step 7.4 scored ⚠️ Missed
(`.agents/skills/planning/references/migration-plan.md` § _Missed steps go to the sweep_). The
sweep **does** the step; the TODO is deleted by the commit that does it, and the plan step is
marked ✅ with the sweep node's PR number when it is a plan step.

**`non-fluent-tests` records are in the backlog too** — the legacy suites the stack's nodes added
fluent tests to, which each `/pr-wrap` attributed pre-existing and left for the sweep. This is the Boy
Scout rule at the tail: the sweep closes every one of them, and it **may rewrite any other test file
the stack touched** — whole files, not only the suites a record names — where that file shares
builders, matchers or drivers with one being migrated, or scores below 8 on the rubric
(`.agents/skills/testing/references/fluent-style.md`). List those extra files in the ledger with
their before-score. **Oversized test files go first** — every `**Priority:** 1` record, and any
test file the stack touched that is ≥ 1000 lines and below 8: the sweep migrates them before anything
else in its backlog, and migrates before it splits (`fluent-style.md` § _Oversized test files come
first_). A stack-shared test file `[W]` declined to split is one of these.

If any node is `stopped`, `blocked` or `halted`, the backlog is incomplete. The stack **halts at the
sweep**: end the turn with the summary, and under **⛔ Needs you** the options — a) sweep what exists
now, b) wait for the halted nodes. Never sweep silently over a partial stack. The answer arrives as a
re-invocation (resume mode).

### Plan

A tail node via `/add-to-pr-stack`, kind **Refactor** (`refactor(...)`), planned like any Refactor
node: changeset (with its `Complexity` score — scored from the backlog's size, since it sizes the sweep's own implementer) with `## Verification` (V2, a recorded baseline of the suites covering the touched
code — green before and after), `## Stack Context` naming every other node as an inherited
dependency, the plain-language layout, callers and hand seams per `code-restructuring` Steps 1–4,
discovery, **no PRD**, and **no `plan.jsonl`**. The changeset lists each backlog item by record path
and the move that closes it. It also takes every
stack-shared file `[W]` declined to split — safe now, since nothing downstream shares it. Its
`## Workflow` is the **restructure** preset. 6e verifies its guardrail, as for any node; the red
commit is the layout and baseline. Its Restructure row (`/code-restructuring`, the `[G]` stage)
writes `plan.jsonl` from the layout, checks and dry-runs it, corrects it, applies it, and deletes it
in the same commit (`code-restructuring` steps 5–8).

**`non-fluent-tests` records are never in that node.** A Refactor node expects a restructure layout, and a
fluent migration is a different kind (`.agents/skills/testing/references/fluent-style.md` §
_Migrating a suite_). They go to a **second tail node**, a **Test-style migration**
(`Type: Test Style` · `Behaviour: preserves`, `test(...)`, preset **test-style**), appended
**before** the restructure sweep node — a non-fluent test file is migrated before it is split, and
that node splits stack-shared files — or the only sweep node when the backlog holds nothing else. Its changeset's
V2 `## Verification` carries each suite's before-state (titles, count, coverage, fluent score with
per-test rows); it has **no `plan.jsonl`**; its pass-2 commit is that before-state (6c-quater); and
its implementation row is **Migrate** via `/green` (`/green` step 0.9) — test files only, whatever
toolkit fits. Run, `[W]` and the TODO gate below apply to both nodes.

**`Missed migration step` TODOs go to the restructure sweep node** when `restructure` intents can
do the step (a move, a rename, an extracted module). A step that needs new files the intents cannot
write — a guard test, a new package — goes to a **migration sweep node** appended **before** the
restructure sweep node, planned as the kind its diff is (`migration-plan.md` § _Choosing the
step_). **Each sweep node that does a missed step — the restructure sweep node and the migration
sweep node alike — carries the `**Migration**` header line** (advance, the step id) and a
`## Migration` section, so its own `[W]` runs `/pr-wrap` step 7.4: the compliance check, the plan
step marked ✅, and the history entry. A missed step never goes to the TODO gate unless its plan step is blocked by a step that is not ✅ — then the gate shows it,
with that reason.

A backlog item that **no restructure can close** is not forced into the plan: a TODO that is really
deferred feature work, a behaviour change, or something blocked on a named external. It goes to the
**TODO gate** below instead. A code issue is never one of those; if a code issue seems to need new
behaviour, split that behaviour out as its own TODO and still fix the issue.

### Run

The ordinary pipeline over its rows: `[G]` `/code-restructuring`, `[W]` `/pr-wrap`, `[F]` `/fix-pr`
and Approve, with the model rubric (`references/yolo-sizing.md`). Two additions:

- `[G]` for the Migrate row runs `/green` on the test-style contract: same tests green, every
  behaviour still asserted, coverage not lower, each migrated suite ≥ 8.
- `[W]` re-measures with `/analyze-code-issues`. The sweep node must add **no** code issue and must
  close **every** code issue in its backlog (record deleted by the commit that resolves it, per
  `deferred-work`). Anything left over halts the Wrap row ⛔, not a TODO. Splitting a file is not an escape:
  the sweep node is where stack-shared files get split.
- Resolved TODOs are deleted by the commit that resolves them. TODOs the sweep node itself would
  add are not allowed; it either does the work or halts.

### TODO gate — a halt, and the developer decides

After the sweep node is green, collect the TODOs **still open that the stack added** (the same diff
as above, minus what the sweep deleted). Each Wrap row already decided a disposition per TODO and
listed it in its summary; this is the one place the stack's deferrals are shown whole, and the
decision that lets a TODO leave the stack is the developer's:

```
### TODOs this stack leaves open
| # | TODO file | Packages | Why it was not done | Recommendation |
|---|-----------|----------|---------------------|----------------|
| 1 | <package-dir>/docs/todo/2026-…-….md | … | … | continue the stack / defer |
```

A non-empty table **halts the stack**: the final summary carries it under **⛔ Needs you**, each row
with two options — **continue** (add a node for it via `/add-to-pr-stack` — plan it as the kind it
really is — and run it through the pipeline, then show the gate again for whatever remains) or
**defer** (record the consent in the TODO file per `deferred-work`, and leave it) — and the turn
ends. The developer answers by invoking `/yolo-pr-stack` again on the stack with a decision per row;
resume mode applies them. An empty table is stated in one line: _"This stack leaves no open TODOs."_
Never defer on the developer's behalf, and never report the stack finished with the table
unanswered.
