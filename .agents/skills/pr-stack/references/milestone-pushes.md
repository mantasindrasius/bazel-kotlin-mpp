# Pushing at every milestone

## Push at every milestone — successors are waiting on your commits

The end of `/green` is the **latest** a stack branch may be pushed, not the cadence. A successor
inherits its predecessors' branch, so **behaviour that is not pushed does not exist for the PRs above
you**. Hold a day's work locally and every successor keeps building against a stub it could already
have been building against for real.

**A milestone is production code that already passes its tests** — a finished slice of this PR's
owned surface, not a checkpoint of work in progress. That is the whole point: a successor inherits
whatever you push, so what you hand them must be behaviour they can build on and trust, verified by
the tests that specify it.

**Commit and push each such milestone as it lands**, rather than batching:

| Milestone                                                               | Why a successor cares                                                                                                   |
| ----------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| An owned symbol goes stub → real, **its tests green**                   | a successor blocked on it in the green order can start against real behaviour                                           |
| A **signature** of an owned symbol changes                              | successors compile against it — a late signature change breaks them long after the decision, in someone else's worktree |
| A test group goes green                                                 | the behaviour it pins is now safe to depend on                                                                          |
| A Post-Green TODO / wiring task completes and is verified               | integration points become real                                                                                          |
| A fix that clears a declared `Greenable independently? no — needs PR N` | that PR's implementer can be told to go                                                                                 |

A signature change is the urgent one. Push it on its own, immediately, ahead of the implementation
behind it — the compile-level contract is what the whole stack is built on.

**Two preconditions, both hard:**

1. **The slice's own tests pass.** Run them; do not push production code you have not seen go green.
   Other tests in this PR may still be red — the ones covering parts you have not implemented yet —
   but never the ones covering what you just pushed.
2. **The branch builds.** The affected package's `type-check` / `build` before every push. Successors inherit
   the tree; a broken compile stops every worktree above you.

**Never push half-finished implementation to "share progress."** Scaffolding, commented-out branches,
a function that works for one case, code whose tests you have not run — all of it is worse for a
successor than the stub it replaces. A stub is honestly unimplemented and the green order accounts for
it; half-working behaviour silently misleads every PR above you and shows up as _their_ bug. If a
slice is not finished and green, leave the stub in place and push when it is.

**Tell the people above you.** When a milestone unblocks a successor whose changeset says it is
blocked, say so in the push report — that PR's own `## Stack Context` is theirs to update, not yours
to edit from here. That worktree then runs
`/pr-stack-rebase` to pick the behaviour up; without the message it waits on a stub that is no longer
a stub.

**Yes, this creates `⚠` rows.** Every commit you push leaves your successors on a stale parent. That
is the intended trade: frequent small rebases in each worktree (`/pr-stack-rebase`, bottom-up) beat
one enormous one at the end, and it is exactly what the per-worktree rebase path exists to make cheap.

**During planning, submit each layer immediately — without rewriting pinned predecessors.**
`/plan-pr-stack` runs in the **current worktree**, in **two passes**. Pass 1: `gh stack init --base
<trunk>` / `gh stack add` to cut the next branch, commit that PR's changeset + discovery — plus a
PRD where its kind warrants one (docs only, commit 1), `git push origin HEAD` of that layer, then
`gh stack submit --auto`. `submit` is
stack-wide and can fail if a predecessor is pinned in a `/green` worktree. On failure, stop and ask;
do not `sync` / `rebase` / `--force`. Pass 2, once every PR is on GitHub: revisit PR₁ → PRₙ **in
stack order**, and for each run single-mode `/pr-stack-rebase` (so it picks up the predecessor's
just-committed stubs), then **the red step that node's kind calls for** — the `/plan-red` step (stub
API it owns, failing tests) for a Feature node, a reproduction for a bug fix, a plain-language layout
plus a recorded baseline for a Refactor, the recorded proof for a migration or infra node (`references/node-kinds.md` § _Node kinds_) — as **commit 2**, and push. Pass 2 is the one sanctioned case of **the planner committing to a
predecessor after `gh stack add`**: every commit 2 makes the layers above `⚠`, the loop clears each
when it reaches it, and a **cascade `/pr-stack-rebase from #1 to #n`** after the original branch is
restored is the completion gate — expected to report every layer already current. Outside pass 2 the
planner must not commit to a predecessor, and it **must never edit a predecessor's changeset from a
successor branch** (own-files / wrap modify-delete). Start `/green` only after that cascade has run:
pass 2 needs to check every stack branch out in the planning worktree, and a pinned branch blocks
it. Commits to a predecessor from its own `/green` worktree are normal once the gate has passed;
they make successors `⚠` until those worktrees run `/pr-stack-rebase`.
