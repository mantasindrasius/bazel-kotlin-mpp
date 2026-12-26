# `/plan-pr-stack` — Step 2: analysis and the deferred-work cross-check

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

### Step 2: Analyze Existing Code

Pick a **whole-work discovery slug** before launching Explore — there is no per-PR slug yet, but the dump must exist as soon as the first pass returns (rejected PRD / stop before 4b must not lose it):

```
docs/<area>/1-WIP/{YYYY-MM-DD}-{stack-work-name}-whole-work-initial-discovery.md
```

`{stack-work-name}` is a short kebab name for the whole stack (from the interview), not a PR changeset slug. Create that file **before** the first Explore / Grep / Glob / Read, then persist each pass into it per `.agents/skills/pr-lifecycle/references/initial-discovery.md` (combined conclusions at the top; each pass as `## Exploration N` at the tail).

Then run `.agents/skills/planning/references/planning-phase.md` **Step 2** (code analysis → State A),
**Step 2b** (deferred-work cross-check, below) and **Step 3** (product area), once for the whole body
of work. Record which packages each PR touches. Then run § _Step 2c_ (the open PRs, end of this file).

### Step 2b: Cross-check the deferred-work records — MANDATORY, and it matters more here

Follow `.agents/skills/deferred-work/references/planning-cross-check.md` — the scan commands, the
verdict table, the right-sizing rules, the restructure-prerequisite contract, and the
systemic-restructure section all live there. The bar for _writing_ to either record is in
`.agents/skills/deferred-work/SKILL.md`.

**Step 2b matters more for a stack than for a single PR, because a stack has somewhere to put the
answer.** Classify each hit, then decide its **shape** — and for a stack there is one shape a single
PR does not have:

| Size and location of the fix                                       | Shape                                                                                                                                                                                                                                                                                 |
| ------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Small, inside one node's own files                                 | do it in that node; record it in that node's `## Prerequisites`                                                                                                                                                                                                                       |
| Small, in shared code more than one node touches                   | **its own stack node** (typically PR₁, or immediately before the first node that needs it), with the **kind the fix actually is** — a bug fix is a Bug fix node, a tidy-up is a Refactor node. Name it in every affected node's `## Prerequisites`. **Never a PR outside this stack** |
| Large, or `Restructure: required`, inside **one** node's files     | that node's own **Restructure Prerequisite** — its own `Type: Refactor` changeset, executed by that node's `/green` before implementation                                                                                                                                             |
| Large, or `Restructure: required`, spanning **more than one** node | **its own stack node** — `references/plan-pr-stack-kinds.md` § _A systemic restructure / ground-softening node_                                                                                                                                                                       |

⚠ **`/plan-pr-stack` only creates PRs that are members of this stack.** A ground-softening or
code-improvement change the user approved is a stack node like any other — not a sibling PR off
`$TRUNK`. Landing it first is merge order, not a separate stack. A PR opened with bare `gh pr create`
is an unregistered chain and a defect of this command.

**Placement is creation order, not insertion.** `gh stack add` only appends to the **top**. Pass 1
creates layers bottom-up in the settled order, so a node that belongs immediately before the first
dependent node is simply that position in the `init` / `add` sequence — typically PR₁ when it is
the ground the whole stack builds on, otherwise PRₖ when PR₁…PRₖ₋₁ do not need it. Do **not**
create the feature layers first and then try to `gh stack add` the softening node: that puts it
on top, after the nodes that need it.

If the stack **already exists** and the node must sit under an existing successor, `gh stack add`
cannot place it. Do not move it to the bottom as a shortcut. Reconstruction is `gh stack unstack`
(explicit consent — it deletes the GitHub stack object) then `gh stack init` with the explicit
bottom-to-top branch list, or `/split-pr-to-stack` when the work is splitting an existing layer.
Agents do not drive `gh stack modify`'s TUI.

⚠ **Do not absorb a large restructure into a feature node.** It buries a reviewable change under a
mechanical one and breaks the boundary contract's promise that a node is independently reviewable.

Carry the verdicts into Step 4b: each node's `## Prerequisites` lists the items **that node** runs
into, and a blocking one also earns a TODO under the row that clears it. Record the ones you decide not
to fix too. Name any in-scope package with **no** `<package-dir>/docs/code-issues/` directory; that means
nobody has analyzed it, not that it is clean.

### Softening the ground — restructures you propose, not ones a record asked for

The scan finds debt somebody recorded. Your own reading of the code in Step 2 is the other source:
where the structure as it stands would make the nodes you are about to plan harder or riskier. Full
guidance and the presentation format are in
`.agents/skills/deferred-work/references/planning-cross-check.md` § _Softening the ground_.

**Suggest; do not decide.** A preparatory restructure spends review budget before any feature has
earned it. Present the difficulty it removes, the operations, the measured blast radius, the cost,
and what skipping it costs — then ask. The bar is a named difficulty in _this work_, not general
tidiness, and a restructure larger than what it enables has stopped being preparation.

Two things are specific to a stack:

- **Do it once, for the whole body of work**, alongside the decomposition — not per node later. A
  seam softened before pass 1 shapes every node's owned surface; the same seam softened after pass 2
  rewrites every node above it.
- **The decomposition is itself a signal.** If a slice can only be cut by splitting a layer rather
  than a capability, or two candidate nodes keep wanting the same file, the structure is fighting the
  decomposition — say so, and propose the restructure that makes a vertical slice possible. That is
  the most valuable form of this suggestion, because the alternative is a stack whose boundaries are
  wrong.

Approved and scoped to one node → that node's **Restructure Prerequisite**, with
`**Source:** planner judgment`. Approved and spanning nodes, or a small shared-code fix more than
one node would touch → **a stack node** (`references/plan-pr-stack-kinds.md` § _A systemic restructure / ground-softening node_), never a PR off `$TRUNK`.
Declined → file the observation (a code issue if measurable, else a `Future enhancement` TODO) and
record it in the affected nodes' `## Decisions & Trade-offs`.

**Non-fluent suites the stack's tests will land in** (an open `non-fluent-tests` code issue, or a
quick score below 7 — `.agents/skills/testing/references/fluent-style.md`) are softening candidates
of their own kind. Every node writes its new tests fluent regardless; the proposal is to migrate the
suite first. An **oversized** one (≥ 1000 lines, `**Priority:** 1`) is proposed before any other
softening node, recommended _do it_. Approved → a **Test-style migration** node placed immediately below the first node that
writes into the suite — never a Restructure Prerequisite, since it must not hold up any node's green.
It needs nothing from its neighbours, so it is **wave 1**; the nodes above are red-tested against the
suite as it is today and rebase over the migration when it greens. Declined → the record stands, and
the sweep (`/yolo-pr-stack`) or `/fix-pr-stack` takes it with the rest of the stack's code issues.

**A target that the stack takes over the size limit** (10,000 production lines: `docs/architecture/flat-dependencies.md` § _Size_).
For each target a node adds code to, measure it (`python3 tools/flat-dependencies/lines.py <package>`) and add what the
nodes will bring, all of them together. Over the limit → **ground-softening**: a split of that target is a Refactor node
of its own, placed immediately below the first node that would pass the limit, and it is not optional. If the limit is
passed all the same during the work, the split is a **sweep** (`references/yolo-sweep.md` § _Collect_). (Local edit — size of a target: `.agents/profile/local-edits.md`.)

**An edge that is not flat in the code a node changes** (`docs/architecture/flat-dependencies.md` § _Edges that are not flat_): a line of the
allowlist, or an edge from a target that implements something to the implementation of a deep module where its `:api` or
`-interface` belongs. For each node, list such edges in the code it changes. Found → **ground-softening**: the cut is a Refactor node of its own,
placed immediately below the first node that works in the edge, and it is not optional. Only when the cut needs what the
nodes bring, or the edge comes to light during the work, is it a **sweep** node right after the work, planned in the node
that worked in the edge (`references/yolo-sweep.md` § _Collect_). (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)

### Step 2c: Check the open PRs — MANDATORY

Run the concurrent-PR check (`.agents/skills/pr-coordination/references/concurrent-prs.md`) once for the whole stack, over the scope Step 2 recorded per PR.
Exclude the stack's own PRs. Each risky PR is recorded in the `## Concurrent PRs` section of **every
node it overlaps** (`pr-lifecycle/references/changeset.md` §2.6); a _sequence after it_ mitigation
is an external dependency of that node, stated in its `## Stack Context`, and moves the node to a
later wave. Double-work rows are asked in the decomposition question. (Local edit — concurrent PRs and living PR descriptions: `.agents/profile/local-edits.md`.)
