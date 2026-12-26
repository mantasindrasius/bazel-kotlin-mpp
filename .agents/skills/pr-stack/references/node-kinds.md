# Node kinds

## Node kinds — the family decides the shape, the kind picks the workflow

Not every node in a stack adds behaviour. A stack that softens a seam, migrates a call site, fixes a
bug and then builds a feature on top has four nodes from **three different families** — and planning
all four as features gives three of them a PRD nobody needs and acceptance tests that accept nothing
new. The kind is settled per node **at planning time**, before any branch is cut, because it decides
which artifacts that node's pass 1 writes and what its pass-2 commit contains.

**The changeset is never what varies.** Every node of every kind carries its own changeset, because
a stacked PR is picked up by whoever — or whatever — has none of this conversation's context: the
changeset is the only place the background, State A, State B, the boundary, the inherited
dependencies and the verification method are written down. What the kind changes is whether a **PRD**
is warranted (a product-requirements document for a behaviour-preserving move is fiction), which
changeset **template** the node fills, and what its pass-2 commit contains. A node with no changeset
is not a node — it is a diff somebody will have to reverse-engineer.

**Layer 1 — the family.** One question about the node's diff: _what does it do to observable
behaviour?_

| Family                   | The diff                                                                     | Kinds in it                                                                                               |
| ------------------------ | ---------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| **behaviour-adding**     | behaviour that does not exist yet                                            | Feature                                                                                                   |
| **behaviour-changing**   | behaviour that exists and is wrong, or exists and must become something else | Bug fix · **contract change** (behaviour-changing migration, deprecation, removal)                        |
| **behaviour-preserving** | nothing observable changes; only the code that produces it moves             | Refactor / restructure · mechanical migration · infra & toolchain · test rebalance · test-style migration |

The **family** decides the artifacts and the verification shape. The **kind** decides which
procedure plans it and which `## Workflow` preset its changeset gets
(`.agents/skills/pr-lifecycle/SKILL.md` § _Presets_). `/plan-pr-stack` does not
re-specify those procedures — it uses the one that owns each kind, states what that node's commit
must contain, and copies the preset; the preset's rows after the guardrail say what implements the
node.

| Kind                                                                     | Family     | PRD                    | Changeset template                                                                 | Pass-2 commit — the node's "red" step                                                                                                                                                | Planned by                                                                                                                                  | `## Workflow` preset      |
| ------------------------------------------------------------------------ | ---------- | ---------------------- | ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------- |
| **Feature**                                                              | adding     | required               | `pr-lifecycle/references/changeset.md`                                             | owned stubs + failing acceptance tests + failing unit/it tests                                                                                                                       | `/plan-red` (Steps 7–9)                                                                                                                     | feature                   |
| **Bug fix**                                                              | changing   | only when user-visible | `pr-lifecycle/references/changeset.md`, `Type: Bug Fix`                            | the **reproduction test** — red _for the bug_, not for a missing symbol — plus any stub it needs                                                                                     | `/reproduce`                                                                                                                                | bugfix                    |
| **Contract change** (behaviour-changing migration, deprecation, removal) | changing   | only when user-visible | `pr-lifecycle/references/changeset.md`, `Type: Migration` · `Behaviour: changes`   | tests asserting the **new** contract, plus preservation tests for the parts that must survive. **No reproduction** — an intentional change has no defect to reproduce                | `/plan-red`'s behaviour-changing path for the new contract, borrowing `/plan-tdd-migration`'s preservation-test technique for what survives | feature (contract change) |
| **Refactor / restructure**                                               | preserving | none                   | `pr-lifecycle/references/restructure.md`                                           | the plain-language layout, callers and hand seams + the recorded baseline; **no** `plan.jsonl` (the Restructure row writes it), **no** acceptance tests                              | `/code-restructuring` (Steps 1–4)                                                                                                           | restructure               |
| **Mechanical migration**                                                 | preserving | none                   | `pr-lifecycle/references/changeset.md`, `Type: Migration` · `Behaviour: preserves` | the recorded baseline + behaviour-preservation tests wherever the baseline does not already cover what moves                                                                         | `/plan-tdd-migration`                                                                                                                       | migration                 |
| **Infra / toolchain**                                                    | preserving | none                   | `pr-lifecycle/references/changeset.md`, `Type: Infra`                              | the verification command and its recorded before-state                                                                                                                               | `/plan-ft-dev` (changeset, no PRD) over the planning phase's Steps 1–3                                                                      | infra                     |
| **Test rebalance**                                                       | preserving | none                   | `pr-lifecycle/references/changeset.md`, `Type: Test Rebalance`                     | the lower-tier tests that must exist **first** (V1-characterisation), plus the **V3** equivalence measurement — `cov-acc unique --tier e2e`, before and after                        | `/plan-test-rebalance`                                                                                                                      | rebalance                 |
| **Test-style migration** — suites rewritten to fluent; test files only   | preserving | none                   | `pr-lifecycle/references/changeset.md`, `Type: Test Style`                         | the **V2** before-state per suite — test titles, count, coverage of what they exercise, fluent score with per-test rows (`testing/references/fluent-style.md` § _Migrating a suite_) | `/plan-ft-dev` (changeset, no PRD)                                                                                                          | test-style                |

**Classify by the family question, never by the label.** The boundary cases are where stacks go
wrong:

- **A refactor that also fixes a bug is two nodes.** The moment a behaviour-preserving diff changes
  an output, its baseline stops being a guardrail — it becomes the thing that has to be edited, and
  nothing is left proving the move was safe.
- **A migration is behaviour-preserving only where it is proven to be.** If the target API's
  semantics differ anywhere — error type, ordering, null handling, timezone — that part is
  behaviour-changing and needs a test asserting the new contract, whatever the rest of the node is.
- **A dependency or toolchain upgrade is preserving until it is not.** Verify it against the
  behaviour the repo actually depends on, not against the changelog.
- **Performance work preserves the contract and changes the measurement.** Its verification is the
  measurement (rung V3), with the before-state recorded; a test that only asserts correctness proves
  nothing about why the node exists.
- **A node whose kind you cannot settle is a node whose boundary is wrong.** Two families in one diff
  is the signal to split it, and splitting is free at planning time.

A **deprecation or removal** is a contract change like any other, and its red step has the same
shape: a test asserting the new contract (the symbol is gone, the callers moved, the deprecation
warning fires) plus preservation tests for the behaviour that stays. It is not a refactor —
something observable changed for a caller.

The kind is the header's **`(Type, Behaviour)` pair** (`pr-lifecycle/references/changeset.md` §1), never `Type` alone:
`Type: Migration` is a contract change when `Behaviour: changes` and a mechanical migration when it
`preserves`, and those two get opposite red steps. A stack node mirrors the resolved kind and its
preset into `## Stack Context → Kind` / `Workflow` — the lines the pass-2 router reads — and into
the PR description's `## Stack` block, which is a GitHub view rather than a committed file. What
implements the node is its `[wf]` rows. The kind also drives the conventional-commit `<type>` in the PR title
(`feat` · `fix` · `refactor` · `chore` · `test` — `references/pr-titles.md` § _PR titles_).

## The matrix is a default, not a gate

The kinds matrix is what applies **when nobody said otherwise**. The developer is in charge of the
code, so a workflow they name for a node wins — and a node the taxonomy does not cover (a spike, a
revert, a docs-only node, a proto definition, a dependency bump, a generated-code refresh) resolves
by the family question, or by a workflow the planner **proposes** and they approve.

What the planner owes them before they choose is the **mechanical consequence** — which artifact
goes missing, which gate disappears, what a later command will not find — plus a recommendation with
the recommended option first, the shape `/skip-tests` uses. Then their decision stands, and it is
recorded in that node's `## Decisions & Trade-offs` so the absent artifact reads as a choice rather
than an omission (and so `/validate-changes` does not report it as a defect). Overrides are **per
node**: one on n3 says nothing about n4.

**A recorded override is not enough on its own — it has to reach the dispatch.** Write it into that
node's `## Stack Context → Workflow override` (the line the pass-2 router reads) **and** into its
`[wf]` rows (what every later row's runner reads). An override living only in
`## Decisions & Trade-offs` leaves the node getting its kind's default red step and its preset's
default implementer — precisely the workflow the developer declined.

The exception is the section below. A workflow swap changes **how** a node is proven, never
**whether** — a node with no proof at all does not get a branch, which is this repo's rule rather
than the planner's preference.
