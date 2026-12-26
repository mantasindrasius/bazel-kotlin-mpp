# The epic issue — the DAG's home

## Epic issues — the DAG's home

Each planned stack gets one **epic GitHub issue** — the stack's whole-scope
prose plus the **DAG block**: a fenced ```yaml block in the format the
profile's stack-epic tool defines (`.agents/profile/tooling.md` § _Stack
epic_), carrying the stack's nodes, line edges, dependency edges, waves, and
positions — all in node numbers. Three writers, one discipline:

- **The planning flow creates it** — `/plan-pr-stack` opens the epic at the
  pass-1 checkpoint (every PR submitted), via the stack-epic tool's
  `issue create` command, and stamps the epic's URL into every PR
  body's `## Stack` block.
- **The stack-epic tool keeps it current** — its `issue sync` at wave boundaries
  during `/fix-pr-stack` and `/merge-pr-stack`, so the block reflects reality
  during landing.
- **The tool's frontends read it** — whatever views the profile's stack-epic
  tool ships discover a stack's DAG from the epic (plus `gh stack`/PR bases for
  topology).

Rules:

- **GitHub stays the source of truth** — the stack object + PR bases for
  topology, the epic for the DAG/waves; the tool's model is a projection,
  never a second registry that can drift.
- **The DAG block is machine-managed** — updates replace only the fenced
  block and preserve the surrounding human prose byte-for-byte.
- **The epic is born current** — emitted from the settled plan (waves, line,
  edges), not reconstructed after the fact.

### The epic must be correct, and every command that changes the stack revises it

An epic with only `kind: line` edges **renders as a linear chain with no waves**: the stack-epic tool derives
waves from `kind: dependency` edges alone (`assign_waves` — a node with no incoming dependency edge
is wave 1), and the line edges only record the branch bases. Wave and dependency text in the epic
prose or in PR bodies is not read by the tool. So "the epic is correct" is a checkable property:

- **Every dependency edge in the plan is a `kind: dependency` edge in the block**, one per
  `n_a → n_b` that the plan says gates a wave. A stub-level dependency (compile only) is **not**
  written as a dependency edge: `assign_waves` ignores `level` and would push the node a wave up. A stack with more than one wave and **zero** dependency edges is wrong.
- **Deriving the waves from the block reproduces the plan**: the same wave count, the same members,
  the same line, matching every PR body's `Wave k of m`.
- **Nodes carry the PR's current number, title and kind**; line edges match the PR bases.

**Known tooling gap:** the stack-epic tool's `issue create` and `issue sync` build the graph from the open PRs
(line edges only) and `sync` merely carries over dependency edges already in the block. Neither can
_originate_ a dependency edge. Until the tool accepts them, add them by editing **only the fenced
block** of the epic body (prose untouched), then run its `issue sync <slug>` (`.agents/profile/tooling.md` § _Stack epic_ names the command) so the serializer
normalises the block, then check the three properties above — the tool's view of `<slug>` prints the waves it derives. State in the report that this was done
by hand and why. A repo whose profile names no stack-epic tool (`None`) keeps the epic's prose and
the PR bodies' wave lines as the only record, and every command below revises the epic body by hand
in the same run.

**Commands that change the stack must revise the epic in the same run, and verify it before they
report done** — not leave it to the next wave-boundary sync:

| Command                                      | What changes in the epic                                                                                                                         |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `/plan-pr-stack`                             | Created at the pass-1 checkpoint; **revised at the completion gate** — pass 2 can move PRs between waves, retitle, or add ground-softening nodes |
| `/add-to-pr-stack`                           | A new node, its line edge from the tail, its dependency edges, every title's `N`                                                                 |
| `/split-pr-to-stack`                         | A new node B2, B1/B2's line edges, dependency edges of B moved to the right slice, every title's `N`                                             |
| `/repoint`, `/squash-pr` (successor repoint) | Line edges (new base)                                                                                                                            |
| `/fix-pr-stack`, `/merge-pr-stack`           | Merged nodes dropped / marked, at each wave boundary (`issue sync`)                                                                              |

`/pr-stack-rebase` and `/follow-up-branch` change no topology and leave the epic alone.
