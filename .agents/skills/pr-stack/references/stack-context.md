# Stack context in each changeset

## Stack context lives in each changeset

There is **no shared stack document**. Every PR's changeset carries its own stack context, in a
`## Stack Context` section sitting beside the `## Inherited Dependencies — do not implement here`
table it already has. The section describes **this PR only**: where it sits, what it owns, and
whether it can go green yet.

This is a companion to the registered stack, never a substitute. The **stack object on GitHub is the
source of truth for topology** — branch, base, order, what has landed. The changeset carries only
what GitHub cannot hold: the owned API surface, the seam the split follows, and greenability.

Location: nothing new. It is part of `docs/<area>/1-WIP/YYYY-MM-DD-<changeset-slug>.md`.

Structure:

```markdown
## Stack Context

**Stack**: <stack name> · slug **`#<stack-slug>`** — this PR is **k of n** ·
[#<pr>](https://github.com/<org>/<repo>/pull/<pr>)
**Branch**: `pr-k-<slug>` · **Base**: `pr-<k-1>-<slug>` (or `origin/master` for the bottom PR)
**Epic**: [#<epic>](https://github.com/<org>/<repo>/issues/<epic>) — the stack's DAG home; this node is
`n<k>` in its block. `#pending` until `/plan-pr-stack` opens the epic (Step 5's 3b), back-filled in
pass 2 (Step 6g). A changeset without it is incomplete: a later command that changes the stack
finds the epic here.
**Successor**: `pr-<k+1>-<slug>` — or `none — top of stack`. This PR's own GitHub URL is recorded
here after submit. Do **not** stamp a successor URL by editing a predecessor's changeset.
**Kind**: <kind> · behaviour-<adds|changes|preserves> — the `(Type, Behaviour)` pair from the header
**Workflow**: preset `<feature|bugfix|restructure|migration|rebalance|infra>` · planned by `<command>` · pass-2 = <the red step> — the rows themselves are this changeset's `## Workflow`
<and, when the developer chose something other than the kind's default:>
**Workflow override**: `<what they chose>` instead of `<the default>` — <what it trades>,
approved <who>, <date>. See `## Decisions & Trade-offs`.

Why the boundary falls here: <one or two sentences on the seam this PR's surface follows>

### Owned API surface

<the modules and symbols this PR owns. No other PR in the stack may implement these; this PR must
finish all of them.>

### Green wave

**Wave:** <k> of <m>
**Node:** n<k> — this PR's position in the stack, the identity the rest of this section uses
**Concurrent with:** <the other nodes of this wave — `n4, n5` — or `none — this node is alone in its wave`>
**Blocks:** <the nodes that wait on this one, with what each needs — `n6 (its add-key test needs
this node's agent client to actually perform the add)` — or `nothing`>

Real dependency edges, as opposed to the branch line:

    n1 → n2, n4, n5      n2 → n3      n5 → n6

### Greenable independently?

**yes** — it owns everything its tests drive.

<or>

**no — blocked by n<j>** (`pr-<j>-<slug>`): <which of this PR's tests drive which of n<j>'s stubs>.
A test still red for that reason is blocked-on-n<j>, not a failure.

### Trunk-merge safety

**When this PR merges alone:** production deploy/runtime and local dev workflows stay working
(name the commands or surfaces checked — e.g. `yarn dev`, Falcon smoke). **Local dev data:** may
break / require reset — <yes, what to reset | no>. **Production data:** <none | requires explicit
approval — link to `## Decisions & Trade-offs` or the Step 1 note>.
```

**A node of a PR streak** — stacked or one-off — keeps this section and opens it with the streak
lines (`.agents/skills/pr-streak/SKILL.md` § _`## Stack Context` — every node, one-off included_):
`**Streak**` (slug, node `n<k> (stack <letter>)` or `n<k>` for a one-off), `**Stack**` (the letter
and the stack's line, or `none — one-off`) and `**Placement**` (the edge that stacks it, or why it is
one-off); `### Green wave` names nodes with their unit. (Local edit — PR streaks: `.agents/profile/local-edits.md`.)

**`Kind` and `Workflow` are the dispatch, and they are written down rather than derived.** The
pass-2 router picks this node's red step from them, and the `[wf]` rows they name say
whether the node is implemented by `/green` or `/code-restructuring`. Deriving either from `Type`
alone is wrong twice over — `Type: Migration` is two different kinds, and a workflow the developer chose over the
kind's default would be invisible.

Everything in `### Green wave` is written in **node numbers** (`n1 … nN`), which exist from the
moment the decomposition is settled — see the `pr-stack` skill § _Node numbers_. Do **not** leave PR-number slots here
to be back-filled after submit; the grouping is decided before any PR exists and must be readable
then. A PR number belongs in this section only when the dependency is on the **composition of an
already-open PR**, and then it rides along with the node: `n3 (#2403)`.

The one place a PR number is unavoidable is the header's own `[#<pr>](…)` link — that is this PR's
identity on GitHub, filled in after its submit, not a reference to a sibling.

`### Green wave` and `### Greenable independently?` are **two views of one fact, and they may not
disagree**: `**Wave:** 1 of m` means _greenable now_, so it forces `Greenable independently? yes`;
any wave above 1 forces a `no` naming the PR whose behaviour is missing. Whichever of the two you
correct, correct the other in the same commit.

The wave is also the **same decision as the `K/N` in the title** — the line is the green waves
concatenated, blockers leading each wave (_Order inside a green wave_). A changeset whose wave and
whose position contradict each other means the line was never derived from the waves; fix the line,
not the number.

The **slug** is recorded here because there is no shared manifest and PR titles are built from it
(`references/pr-titles.md` § _PR titles_). A command adding or splitting a layer reads it from any changeset in the stack
rather than inventing a second one.

Only the **base** and **successor** are named, never the predecessor: a predecessor wraps and deletes
its changeset first, so a back-reference would dangle (see § _Document linking rule_ below). The
base is a branch name, which stays valid after that branch's docs are gone.

### Why per-changeset rather than one manifest

A shared `STACK-*.md` had to outlive every individual PR, and that single fact caused all of its
problems:

- It could not be wrapped, because it had no State B and its lifetime was the whole stack — so it had
  to be **handed from each wrapping PR up to the next open one**, a cross-branch push during what
  should be a self-contained wrap.
- Every PR edited the same file to update its own row, so every rebase produced a **union conflict**
  on it, and each wrap produced a **modify/delete** conflict on top.
- Its status column was a hand-maintained copy of what `gh pr list` already knew, and went stale
  between the moment a PR landed and the moment somebody remembered to edit the table.

Embedding removes all three. Each changeset is **created with its PR, wrapped with its PR, deleted
with its PR**. Nothing outlives one PR, so nothing has to move between branches, and no two PRs ever
edit the same planning file.

### What replaced the manifest's global views

| The manifest used to hold                    | Where to get it now                                                                                                                                                                              |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| stack order, branches, bases                 | `gh stack view`, or `gh pr view <N> --json baseRefName`                                                                                                                                          |
| which PRs have landed                        | `gh pr list`, `gh stack view`                                                                                                                                                                    |
| per-PR owned API surface                     | that PR's changeset, `## Stack Context → Owned API surface`                                                                                                                                      |
| per-PR greenability                          | that PR's changeset, `## Stack Context → Greenable independently?`                                                                                                                               |
| per-PR green wave, and who it runs alongside | that PR's changeset, `## Stack Context → Green wave`, and the PR description — **each PR states its own row only**                                                                               |
| per-PR trunk-merge safety                    | that PR's changeset, `## Stack Context → Trunk-merge safety` — prod + local dev workflows when merged alone; local dev data may break; prod data only with Step 1 consent                        |
| the whole-stack wave grouping                | reconstructed by reading the `**Wave:**` line of the open PRs (`gh stack view` for the line, each PR body for its wave). `/plan-pr-stack` also reports the grouping to the user at planning time |
| why the work was split this way              | each changeset states its own seam; the durable whole-stack rationale lands in the package docs when the bottom PR wraps                                                                         |

**The wave grouping is committed per PR, never as one table.** A PR states its own wave, who it can
be greened alongside, and what it blocks — that is its own row, and it wraps and disappears with it.
A committed whole-stack wave _table_ is the manifest under another name: it would live in the bottom
PR, which wraps **first**, so it would vanish exactly when the PRs above still wanted it. If the
grouping is needed as a whole, read it off the open PR bodies.

### Rules that follow

- **No `docs/<area>/1-WIP/STACK-*.md`.** If you find one, it predates this model; fold each row into the
  matching changeset's `## Stack Context` and delete it.
- **A changeset states its own row and nothing else.** Never record a sibling's status — that is the
  stale-copy problem returning, and it puts two PRs back in one file.
- **Nothing hands off at wrap.** `/wrap-context-docs` transfers this PR's changeset and PRD and
  deletes them. There is no third document, no cross-branch push, and no "action required" notice.
- **When `gh stack view` disagrees with a changeset, the stack object is right.** Fix the changeset.
- **A node's `## Prerequisites` is its own too.** The deferred-work items
  (`<package-dir>/docs/todo/` and `<package-dir>/docs/code-issues/`)
  _that node_ runs into, with a verdict each — never a sibling's list.
- **A node above a restructure node declares the rewrite it will inherit**, and repairs it in a new
  commit after its own `/pr-stack-rebase`.
- **Every node carries its own changeset, whatever its kind.** The PRD is what varies; the changeset
  is how a context-free implementer learns the background at all.
- **Every node's changeset states its kind** as the header's `(Type, Behaviour)` pair — never
  `Type` alone, which cannot tell a contract change from a mechanical migration — mirrors it in
  `## Stack Context → Kind`, names the commands in `Workflow`, and states its proof in
  `## Verification`. A node planned as a feature because nobody asked what kind it was is the
  commonest defect this model has: it spends a PRD on a move and accepts nothing.
- **No node without verification.** The method is the highest rung of the V1–V4 ladder the node can
  reach; V4 carries the developer's recorded consent; V5 means the node is not planned.

## Document linking rule (forward-only)

Each PR carries its **own** PRD + changeset. Because a stacked branch inherits its predecessors'
docs, a successor's tree contains its predecessors' docs — but the reverse is not true, and PRs are
**wrapped when they are set ready for review**, bottom-up, so a predecessor's docs leave
`docs/<area>/1-WIP/` before its successors'.

To avoid dangling links in `1-WIP` as PRs land, references flow **predecessor → successor only**:

- ✅ A predecessor's PRD/changeset MAY link forward to its successor's PRD/changeset
  (add a `## Successor PRs` section listing the next PR's docs).
- ❌ A successor's PRD/changeset MUST NOT link back to a predecessor's docs.

Rationale: the predecessor is wrapped and removed from `1-WIP` first. A backward link from a
still-open successor would immediately dangle. A forward link lives only in the doc that is itself
about to be wrapped, so nothing left in `1-WIP` ever points at a removed file.

**This is why readying a stack bottom-up matters.** Wrapping is triggered by setting a PR ready for
review (see `/wrap-context-docs`), so the ready order _is_ the wrap order. Ready a successor before
its predecessor and the successor's docs leave `1-WIP` first, which is exactly the case the
forward-only rule cannot survive — the predecessor's forward link would then point at a removed file.
