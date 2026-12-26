# `/yolo-pr-stack` — hooks into pass 2, dispatch, ledger

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## Hooks into pass 2

**Hook 1 — after 6g, once the planning worktree has left PRₖ.** The branch is pinned only while it
is checked out here, so the order is: finish 6g for PRₖ → `git checkout` PRₖ₊₁ (its 6a), or, for the
last node, Step 7's restore of `$ORIGINAL_BRANCH` → _then_ run the **dispatch** below (this file). Never create
the worktree for PRₖ while this worktree still has it checked out; `git worktree add` refuses, and
the workaround (`--force`, detaching) is the pinning problem `/plan-pr-stack` Step 4a exists to avoid.

**Hook 2 — whenever a pipeline's `[G]` stage reports green.** That can unblock nodes whose red commit
is already pushed. Run the dispatch again. It also re-runs after every pipeline finishes, to refill
the concurrency cap.

### Dispatch — which nodes start

A node is **ready** when all of these hold:

1. Its planning `[wf]` rows are ✅ and commit 2 is pushed.
2. It has no **started** pipeline: its ledger row is absent, `queued` or `blocked:n<j>`. A row in
   `G`, `W`, `F`, `done` or `stopped` is excluded. (In resume mode a row is created at the node's
   derived stage — `references/yolo-resume.md` § _Step R3_.) `queued` and `blocked` rows are **re-evaluated by
   every dispatch** and move to `G` the moment rules 1 and 3–5 hold, which is how a node waiting for a
   free slot or a resumed blocker ever starts.
3. **Every node it depends on has delivered its Green row.** The dependencies are the edges its
   changeset's `### Green wave` lists under what it waits on, in node numbers — the committed source,
   current after 6g (6f can add or drop one). **Before each dispatch, compare them with the epic's
   `kind: dependency` edges.** On a mismatch, correct the epic's fenced block now and run
   `issue sync <slug>` (`.agents/skills/pr-stack/references/epic.md` § _The epic must be correct, and every command that changes the stack revises it_), instead of waiting for Step 6h. Branch-line
   neighbours that are not dependencies do not count. A dependency has delivered when its Green row
   is ✅ in its committed changeset with the head pushed. **While any dependency's `[G]` is queued, in progress, or being
   retried, this node waits, even with a free slot and a pushed red commit.** Its worktree is not
   created, and no subagent starts. Wave 1 nodes have no dependencies. `/green` would stop at its
   ancestor-functionality gate (`.agents/skills/tdd/references/green-stack-gate.md` § _Step 0b_) anyway, so an early start is only a wasted worktree.
4. No node it needs is halted (⛔ row, 🔴 report). Mark it **blocked**, not failed, and say which
   node blocks it.
5. The running count is below the **concurrency cap**.

**Concurrency cap: 3**, unless the user set another number in this request. Each worktree is ~7 GB
once `yarn install` and the package builds have run, and every green PR that lands makes the layers
above it stale (`references/plan-pr-stack-completion.md` § _Step 10_). Say the cap in the Step 1 decomposition question so the
user can change it before anything is created — it is part of that interview question. Say there too that a **sweep node** will be appended
at the tail (`references/yolo-sweep.md` § _The sweep node_), with its scope unknown until the stack has been implemented. Nodes that are ready beyond the cap queue in
stack order, blockers first.

**Every kind runs the pipeline; its rows say what that means.** A Feature or Bug fix node's Green
row is `/green`, a Refactor node's is `/code-restructuring`'s Restructure row (which writes the
`plan.jsonl` from the changeset's layout, checks it, dry-runs it and applies it), a mechanical migration's is
`/plan-tdd-migration`'s Migrate row, an infra node's `/green` against its V3 command, a rebalance's
`/green-100` — whatever the preset wrote and any override replaced. The row's own command decides
whether it can run, and halts ⛔ when it cannot (nothing red, an ancestor stub); the pipeline does
not second-guess it. Its dependents then wait as `blocked:n<j>`, and the final summary says so.

### Ledger

Keep one file in the scratchpad: `yolo-pr-stack-<slug>.md`, one row per node — branch, PR number,
worktree path, stage (`queued · G · W · F · done · stopped:<stage> · blocked:n<j>`), the
`[wf]` row it is on, the complexity
score, **model · effort used per stage with the reason** (both attempts, when retried), head SHA at the
last report. Update it on every report. It is the orchestrator's memory
across a context reset: after one, re-derive stages from `git worktree list`, the branches' pushed
state, each node's `[wf]` rows and each PR's checks, never restart a node whose row is past `queued`/`blocked`. The ledger is not committed.
