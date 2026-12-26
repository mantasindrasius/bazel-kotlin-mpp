# `/yolo-pr-stack` — completion gate, landing, what the invocation decides

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## The completion gate, with pipelines running

`/plan-pr-stack` Step 7 restores `$ORIGINAL_BRANCH` as usual — that is Hook 1 for the last node. Step 8
(the cascade `/pr-stack-rebase from #1 to #n`) needs **every stack branch free**, and a running
pipeline pins its own. So:

1. Restore `$ORIGINAL_BRANCH` (Step 7). Report pass 2 as finished **and the pipelines as running**.
2. **Wait for the pipelines to drain** — every ledger row `done`, `stopped` or `blocked`. The
   orchestrator is notified on each background subagent's completion; it does not poll in a loop.
3. Run Step 8's cascade over whatever has no pinned branch. Greens moved the stack, so _"every layer
   already current"_ is **not** the expected answer here, and a rebased layer is not a finding to
   alarm on — but a layer whose rebase changes its tests or build state is. Report each layer.
4. A `stopped` node keeps its worktree and therefore its branch pinned: the cascade stops **at that
   layer** and reports it. Do not `--force` around it.
5. **A rebased layer is not done until its new head is green.** Any layer whose head the cascade
   changed — or whose base moved after its own `[F]` finished, because a predecessor pushed during
   `[W]` or `[F]` — is **reopened**: set its ledger status back to `F`, re-create its worktree (`references/yolo-pipeline-stages.md` § _0 — Ephemeral worktree_), and run
   `[F]` again — `/fix-pr` and Approve, since the force-push dismissed the approval — with a fresh agent on `[W]`'s row for that node (the original one is gone with its worktree), announced like any start, until
   the green condition holds on the new head, then remove the worktree again. Cascade first, then
   reopen, bottom-up, so a layer is not re-run twice. The final report lists every reopened layer.
6. **Sweep.** With every layer green, run `references/yolo-sweep.md` § _The sweep node_: collect, plan, run its pipeline, then the
   TODO gate. The command is not finished until the gate has an answer for every open TODO; until it
   does, the stack is halted there. A `continue` answer adds nodes, which return to this gate when
   they are green.
7. **Report the stack ready** — landing is _Landing_, below.

## Landing — with merge intent, each node as it goes green

**Merge intent is `#automerge` as the `behaviour-modifiers` skill defines it** (§ _`#automerge` —
merge intent_); for this command it covers every node of the stack. Each node's `[F]`
ends with `/yolo`'s **Land** for that node, bottom-up by construction: Land step 1 waits until every
predecessor has merged, so n1 lands first and each successor follows once GitHub has restacked it.
A node that lands is `landed` in the ledger and its worktree is removed. A merge moves the trunk, so
every open node above it re-proves its tip (Land step 2) before its own merge. Landing never waits
for the sweep node or the TODO gate — those are nodes and halts of their own — but a halted or
blocked node holds every node above it, because they wait for it in Land step 1.

**Without merge intent, this command does not merge:** once the TODO gate has an answer for every
row, report the stack as ready and point at `/merge-pr-stack`, which lands it bottom-up through
`merge-async` — the only path a registered stack's PRs accept.

## What invoking `/yolo-pr-stack` decides

For every node's pipeline, on that node's branch only: run its `## Workflow` rows after the planning
rows, unattended, exactly as their commands run under the step contract; then its post-wrap `/fix-pr`; post `#skipreview` through
each node's Approve; remove the ephemeral worktree with `tools/worktrees/remove.sh` (its `git worktree remove --force`, and
the worktree's Bazel output base) once step 3's tracked-changes and unpushed checks pass — the force is for the untracked
build artifacts only, and no shared cache is touched. (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)
Every halt in `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_ still halts that node, and a halt
never blocks pass 2 — only the nodes that need the halted one.

Also decided: appending the sweep node with `/add-to-pr-stack` and running its pipeline. Not
decided: deferring a TODO (only the developer's answer to the TODO-gate halt records one) and adding
a node for a TODO without that answer.

Decided only with merge intent: each node's Land (`merge-async`, that PR only, every gate green).

Not decided, so not done: any other merge, an `#automerge` comment, `/merge-pr-stack`, `gh stack unstack`, `--force` on a push,
on `git worktree add` or on a rebase (the one exception is `git worktree remove --force`, through `tools/worktrees/remove.sh`, in `references/yolo-pipeline-stages.md` § _3 — Green: remove the worktree_),
a retrigger of a flaky check, editing another node's branch, and the cascade over pinned branches.
