# `/plan-pr-stack` — the completion gate, the summary, the hand-off

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

## Completion gate

### Step 6h: Revise the epic — MANDATORY

Pass 2 can change what the epic recorded at pass 1: a PR moved between waves (6f), a node added or
split, a title corrected, a dependency found or dropped. Re-read the epic body and reconcile it with
the final state **before** the gate reports: nodes (number, title, kind), line edges against the PR
bases (`gh stack view`), **dependency edges against every changeset's `### Green wave` and each PR
body's `Wave k of m`**, and the derived waves and line. Correct the fenced block only
(`pr-stack/references/epic.md` § _The epic must be correct, and every command that changes the stack revises it_), run `issue sync <slug>`, and re-verify. Report in
Step 9 either "epic matches the plan" or each edge changed and why.

### Step 7: Restore the original branch — MANDATORY

Every PR now carries its plan and its red step. This worktree's job as planner is done; do not
leave it sitting on the top stack branch (that would pin it).

1. Confirm a clean tree and that the top branch is pushed:
   ```bash
   git status --porcelain | grep -v '^?? '        # must be empty
   git rev-list --count origin/$(git branch --show-current)..HEAD   # must be 0
   ```
2. Capture the topology while a stack branch is still checked out (it is quoted in Step 9;
   `gh stack view` errors on a non-stack branch):
   ```bash
   gh stack view
   ```
3. **Restore the starting branch — including `master`.** This worktree must end on the same named
   branch it started on, not detached and not on a stack branch:
   ```bash
   git checkout "$ORIGINAL_BRANCH"
   git branch --show-current   # must equal ORIGINAL_BRANCH
   ```
   If this worktree started on `master`, that command is `git checkout master` and
   `git branch --show-current` **must print `master`**. Leaving it on `origin/master` (detached),
   on `pr-n-<slug>`, or on any other stack branch is a defect — it pins that branch and is not a
   restore. The Step 4a detached `origin/$TRUNK` checkout is only for cutting PR₁; it is not the
   restored state.
   **Do not delete this worktree.** **Never delete the stack branches** — each is a successor's
   base, and deleting one closes that PR.

### Step 8: Cascade `/pr-stack-rebase` over the whole stack — MANDATORY

With this worktree on `$ORIGINAL_BRANCH` and every stack branch free, run the cascade from here:

```
/pr-stack-rebase from #1 to #<n>     # stack positions, bottom-up
```

Say explicitly that `#1..#n` are **stack positions**, not PR numbers. Cascade mode borrows this
worktree for each layer (nothing pins the branches), rebases bottom-up, and **restores
`$ORIGINAL_BRANCH` itself** when it finishes or stops.

**Expected result: every layer reports _already current, leak-free, no rewrite_.** Pass 2 rebased
each layer immediately before its second commit, so the cascade is the proof, not the fix. Read its
report per layer:

- **all current** → the stack is coherent; continue to Step 9.
- **a layer was STALE and got rebased** → something moved after its 6b (trunk, or a concurrent
  commit from elsewhere). The cascade brought it and everything above it current; note in Step 9
  which layer and why. Its build/test verdict per layer must be reported, never assumed.
- **the cascade stopped** (conflict, pinned worktree with unpushed work, unverifiable build) → the
  stack is **not** complete. Report which layers were done, which stopped, and which were not
  attempted, and halt the stopped layer's guardrail row ⛔.

Then confirm the restore held:

```bash
git branch --show-current   # must equal ORIGINAL_BRANCH — the cascade restores it, verify anyway
```

### Step 9: Present the Stack — the end-of-turn summary

The skill's summary (`.agents/skills/pr-lifecycle/SKILL.md` § _Summary_) for a whole stack:
one **Row** line and one **Next row** per node; under **Decided without review** every node's
guardrail as 6e recorded it, each PRD's headline decisions, wave drift from 6f, any
`Workflow override` written into a node's rows. Present a complete summary:

- **The final title of every PR**, as one list, showing the shared slug and ascending `K/N`. This is
  what Step 5's revision pass produced; re-read them now — if pass 2 shifted scope between layers,
  fix the affected title with the same `gh api -X PATCH` and report the corrected list.
- **Confirmation the stack is registered on GitHub** (quote the
  `✓ Stack created on GitHub with N PRs` line; for a single PR, quote that draft URL and note the
  stack object appears at ≥2 PRs). There is no manifest path to report — each PR's context is in
  its own changeset.
- **The Step 8 cascade verdict per layer** — already current or rebased, and each layer's build/test
  state. This is the line that says the stack is coherent.
- **This worktree is back on `$ORIGINAL_BRANCH`** (if that was `master`, it is on `master` — confirm
  `git branch --show-current`). `/green` on those PRs is unblocked now that the completion gate has
  run.
- Per PR: number + URL, branch, base (`$TRUNK` for PR₁), its **kind**, the **two commits** (plan,
  red), PRD (or `none — <kind>`), changeset, discovery companion, owned API/stubs, and **the
  guardrail its kind produced** — failing acceptance + unit/integration test titles and paths for a
  Feature node; the reproduction test and its failure message for a bug fix; the layout's move count and the
  recorded baseline for a Refactor; the preservation tests and baseline counts for a migration; the
  recorded command output for an infra node; the replacement tests and equivalence proof for a
  rebalance. Confirm the build passes and that each failure is attributable to _this_ PR.
- **The kinds and the verification rungs, as one table** — the answer to "what kind of stack is
  this", which a reader cannot get from `gh stack view`:

  ```
  n1 refactor   V2 baseline (pdf-fill it suite, 84 cases, covers all 3 moved seams)
  n2 fix        V1 reproduction — subasset-page.it.test.ts:212, fails on wrong pageNumber
  n3 feature    V1 4 acceptance + 19 unit/it
  n4 chore      V3 the profile's type-check command (`.agents/profile/commands.md` § *Type check*) — 70 errors before, 70 after
  ```

  Flag every node that is **not V1** and say what blocked V1 there; flag any **V4** with its consent
  line. A stack whose nodes are mostly V2/V3 is a legitimate stack, but the developer should see that
  shape before any Green row runs rather than at review.

- Successor **branches** named in each changeset's Stack Context, plus each PR URL (do not expect
  predecessor docs to have been edited from a successor branch).
- **The green waves** — the headline of this report, because it is what decides who does what next:

  ```
  Wave 1 (startable now)   n1 token store (3 dependents)   n2 proto   n3 config
  Wave 2                   n4 issuer  — needs n1 to really persist a token
                           n5 metrics — needs n1 to really persist a token
  Wave 3                   n6 login   — needs n4 to really issue one
  line  n1, n2, n3 · n4, n5 · n6      (· = wave boundary; bottom of the stack on the left)
        n1 → #2401   n2 → #2404   n3 → #2405   n4 → #2402   n5 → #2406   n6 → #2403
  ```

  **Report in node numbers, with the node → PR/branch mapping printed once**, as above. The waves
  were settled before any PR existed and every committed document states them that way; a report
  that silently switches to PR numbers is a second vocabulary the reader has to hold, and it will
  not match the changesets they open next.

  Give, per wave: the nodes in it, and for every node above wave 1 the predecessor **behaviour** it
  waits on — **each one named**. A node with no such reason is wave 1, however high it sits in the
  line; the commonest error in this report is padding the later waves with nodes that were merely
  described later. Above, n5 is wave 2 rather than wave 3 precisely because it waits on n1, not on
  n4 — so it runs concurrently with n4, even though it sits above it in the line.

  Then name the transitive-dependent count that put each wave-leading PR where it is in
  the line, and say what flattening cost — which same-wave PRs could have been worked in parallel
  and now sit one above the other. If pass 2 moved any PR between waves (Step 6f), say which and
  whether the line still leads each wave with its blockers; reordering is the developer's to do
  before any node's Green row runs.

- **The deferred-work verdicts**, per node: which `<package-dir>/docs/todo/` and `<package-dir>/docs/code-issues/` items each
  node runs into, which **stack node** owns each fix (including any ground-softening node this
  command added to the stack).
- **Any systemic restructure node**: its position, which nodes it will rewrite under, and — stated
  plainly, because it looks like a defect otherwise — that those nodes are planned against the
  pre-restructure structure on purpose and will need a repair commit after it greens.
- **Each node's `## Workflow` preset and its next row** — `/green` for most kinds,
  `/code-restructuring` for a Refactor node, whatever an override wrote in. The rows in the
  changeset are what runs; an implementer who runs the wrong command on a mixed stack will look for
  stubs that were never planned.
- `gh stack view` output from Step 7 (captured before restoring the original branch).
- Anything the local validator cannot prove (server-side checks, org policy), stated as a risk.

### Step 10: Where each node goes from here — its own `## Workflow`

**Do not create per-PR worktrees from this command, and do not `gh stack checkout` in this
worktree after restore** — that would pin a stack branch here again. Each branch is already on the
remote with an open draft PR; this worktree stays on `$ORIGINAL_BRANCH`. Whoever picks up a PR
creates a **different** checkout:

```bash
git worktree add <path> pr-<k>-<slug>
# or, in a worktree that is free to move:
#   gh stack checkout <PR#>
cd <path> && yarn install && the profile's build command (`.agents/profile/commands.md` § *Build a package*)
```

**What runs on a node is its changeset's `[wf]` rows, not this command.** Its next row (the
skill's next-row grep) is the next step, with that row's command (`/green`, `/code-restructuring`,
`/green-100`, `/plan-tdd-migration`, or whatever an override wrote in). Whoever advances it — the
developer by hand, `/next` for one row, `/yolo` for all of them, `/yolo-pr-stack` for every node of
the stack at once — reads it from there
(`.agents/skills/pr-lifecycle/references/runners.md` § _Runners_). **Running `/green` on a Refactor node is the wrong command** and will look for stubs
nobody planned — which is why the node's rows name its own implementer instead of leaving each
reader to derive it from `Type`.

Start only the nodes in the **current green wave** — wave 1 at first, then wave 2 once wave 1's
Green rows are ✅, and so on; the rest wait for their predecessor. Each PR's wave is on its own
description and in its changeset's `### Green wave`, so an implementer reads it without a
whole-stack document.

**A wave is a throughput knob, not an instruction to start everything in it.** Every Green row adds
commits, so finishing one PR leaves every PR above it stale: a wave of six concurrent greens is six
cascades of `/pr-stack-rebase`, and in this monorepo each concurrent PR also needs its own ~7 GB
worktree. Two batches of three is a legitimate choice — make it deliberately rather than discovering
the cost.
Each changeset's `Inherited Dependencies` section tells its implementer which symbols to leave
alone. `/green` and `/green-attack` rebase first and **halt** if required ancestor functionality is
still a stub.

**Every row's command on a stack branch runs `/pr-stack-rebase` first** — `/green` (then its
ancestor-functionality gate), `/validate-changes` inside `/pr-wrap`, `/pr-wrap` itself — and a row
that commits on a stack branch also pushes, because a stack branch is a successor's base and a row
in a registered stack: unpushed work is invisible to both. Those are procedures the row's command
uses, not steps of their own.

**To pick up a moved base, each worktree rebases itself with `/pr-stack-rebase`** — it rebases only
the branch checked out there and force-pushes only that branch. Do **not** run `gh stack sync` or
`gh stack rebase` from a per-PR worktree: they cascade over the whole stack, and git refuses to
update a branch pinned by another worktree. Rebase bottom-up — a predecessor's worktree first, then
its successors (whose `gh stack view` rows go `⚠` until they do).

**Each implementer worktree is temporary.** Remove it once every row of that node's `## Workflow`
is ✅ or ➖ — immediately, unless the user asked to keep it:

```bash
tools/worktrees/remove.sh <path>   # git worktree remove --force + prune, and the worktree's Bazel output base
```

The script takes the worktree's Bazel output base with it, never a shared cache (`references/worktrees.md` § _Delete a temporary worktree as soon as its branch is pushed_). (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)

Two reasons, and both bite in practice: a worktree costs **~7 GB** here once dependencies are
installed, most of it its Bazel output base outside the worktree, and while it exists it **pins that branch**, so any stack-wide `gh stack sync` / `rebase`
fails until it is gone. Verify nothing is unpushed first (see the `pr-stack` skill); if there is,
push, or use `/abandon-worktree`. Never delete the branch — that closes the dependent PR.

Recreating later is cheap: `gh stack checkout <PR#>` plus a fresh install.

Landing a finished stack is stack tooling, not a `## Workflow` row: **`/fix-pr-stack`** prepares it
(waits for CI and the review bot on the current SHA, sweeps comments, rebases, local-gated fixes) and
**`/merge-pr-stack`** lands it (CI-gated `merge-async`, GitHub restacks) — see the `pr-stack` skill. `/merge` and `/repoint` remain the fallback for an unregistered stack.

## Out-of-Scope Ideas

During planning and code analysis, ideas outside the stack's scope go into **a new file** in
`<package-dir>/docs/todo/` — `YYYY-MM-DD-<slug>.md`, `**Category:** Future enhancement`, `**Source:**` the
stack slug. Never add a second item to an existing file (updating an item's own file is a
different thing, and is required).

`<package-dir>/docs/todo/` is read as well as written: Step 2b scans it for items this stack runs into and
Step 4b records them per node. The two directions are complementary — what this stack defers is what
somebody's Step 2b finds next, so write entries stating **why** the work was deferred, not only what
remains. That reason is what tells the next planner whether it blocks them.

`/fix-pr-stack` reads them again before any merge: every TODO whose `**Source:**` names this stack
is reckoned with while the PRs are still open, so the _when it becomes possible_ line is worth writing
carefully — for a stack-internal deferral it is usually "when PR #NNNN lands". `/merge-pr-stack`
Wave 4 executes the disposition chosen there.
