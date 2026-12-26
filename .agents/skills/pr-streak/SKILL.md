---
name: pr-streak
description: >-
  The PR STREAK model — one effort planned, implemented and landed as a single set of PRs that mixes
  ONE-OFF PRs (based on the trunk, in no stack) with one or more registered PR STACKS (`gh stack`,
  each linear, each governed by the `pr-stack` skill). Defines the streak: node numbers n1..nN across
  the WHOLE streak, derived exactly as `pr-stack` derives them (green waves concatenated, blockers
  leading each wave); the PLACEMENT rules that decide which nodes share a stack (every unmerged
  dependency is an ancestor in the same stack; join only what depends; one connected group, one
  linear stack) and which are one-off; the STACK LETTER (a, b, c, …) each stack of the streak
  carries, so a node reads `n4 (stack b)` while a one-off node carries no letter; the streak slug;
  where the letter and the slug are recorded — the changeset header's `**Streak**` line, the
  `## Stack Context`, the PR title group `(#<streak-slug> 4b/9)` and the PR body's `## Streak`
  block; renumbering a streak; and how the units land (each stack bottom-up through
  `/merge-pr-stack`, each one-off PR on its own). The `/plan-pr-streak`, `/yolo-pr-streak` and
  `/merge-pr-streak` commands are its entry points. Triggers: PR streak, streak, a mix of one-off
  PRs and stacks, several stacks for one feature, independent PRs plus a stack, `n4 (stack b)`,
  stack letter, streak slug, plan / run / land a streak.
---

# pr-streak — one effort, several units

> **Local skill — PR streaks.** Not part of a `qape-skills` pack: `qape-skills update` never touches
> this directory or the `/plan-pr-streak`, `/yolo-pr-streak` and `/merge-pr-streak` commands. The
> vendored skills that point here are listed in `.agents/profile/local-edits.md`.

A **streak** is one body of work, split into several PRs that are planned together, implemented
together and landed together — but that are **not all one stack**. Some of its PRs depend on each
other and are joined into registered `gh stack` stacks; the rest depend on nothing else in the
streak and are **one-off PRs**, based on the trunk, registered in no stack.

This skill is the model the streak commands follow. It **never contradicts** the `pr-stack` skill
(`.agents/skills/pr-stack/SKILL.md`): every stack inside a streak is a stack exactly as that skill
defines it, and its boundary contract, node kinds, `## Verification`, changeset rules and title rules
apply to **every** node of the streak, stacked or one-off. What this skill adds is the layer above
the stacks: one numbering for the whole streak, a letter per stack, and the placement rules that
decide which nodes are stacked at all.

Load `pr-stack` first; then this file; then the reference for the work in hand.

## One PR, a stack, or a streak — plan the fewest PRs that do the job

**One PR is a perfectly good outcome, and it is the default.** No planning command — `/plan-red`,
`/plan-ft-dev`, `/plan-pr-stack`, `/plan-pr-streak`, `/yolo-pr-stack`, `/yolo-pr-streak`, the
`planning` skill — forces a streak, a stack or a split. The planner judges the work, and when one PR
does the job it plans **one PR**, says so with the reason, and hands over to the single-PR path (the
planning command of that PR's kind — `/plan-red` for a feature). A streak or a stack is used only
when the work genuinely needs several PRs. This section is the one definition of that choice; the
other planning files point here.

**Step 1 — does the work need more than one PR?** It does only when at least one of these holds, and
the plan names which:

| Reason to split                    | It holds when                                                                                                                                                                                                                   |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Two families in one diff**       | Part of the work adds or changes behaviour and part only moves code (`pr-stack/references/node-kinds.md`): their proofs contradict each other, so they are two changesets (`pr-lifecycle/references/changeset.md` § _Header Metadata_) |
| **Too large to review as one**     | One diff would be more than a reviewer can judge in one sitting — as a rule of thumb, well past ~1000 changed production lines or several packages, **and** it has a seam along which each part ships a working capability   |
| **Must land in steps**             | A part has to be on `master` before another can be built or deployed safely: a contract or proto its consumers compile against in another release, a data migration, a ground-softening restructure                          |
| **Worth implementing in parallel** | Independent parts that separate implementers (or `/yolo-pr-*` pipelines) would finish sooner apart, and each is reviewable on its own                                                                                         |

None of them holds → **one PR**. "It is big" without a seam, "it reads tidier", "a stack looks more
organised" and "the command I was invoked as plans stacks" are not reasons. A split by layer (proto
in one PR, its implementation in another) is never a reason — `pr-stack`'s boundary contract forbids
it. Invoked as `/plan-pr-stack` or `/plan-pr-streak` for work that fits one PR, the planner says so at
the decomposition question and plans the one PR; the developer can still insist on a split.

**Step 2 — several PRs: which shape?** Read it off the real dependency edges (_Placement_, below):

| The slices                                                                   | Plan                                                                                      |
| ---------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| One slice                                                                    | **One PR** — Step 1 said no after all                                                     |
| Every slice connected to the others by a chain of edges                      | **A stack** — `/plan-pr-stack` (`/yolo-pr-stack`)                                         |
| Some slices connected, at least one independent of all the rest              | **A streak** — `/plan-pr-streak` (`/yolo-pr-streak`): its stacks plus its one-off PRs   |
| No slice depends on another                                                  | **A streak of one-off PRs** — one slug, one numbering, one landing report, no stack     |
| Two unconnected chains                                                       | **A streak with two stacks** (`a`, `b`) — never one stack holding both                  |

Fewer is better at every step: the fewest PRs that keep each one independently reviewable and
mergeable, and no stack where a one-off PR would do. The plan states its choice and the reason in one
line — `one PR — one feature, one package, ~300 lines` · `stack of 3 — proto contract must land
before its two consumers` · `streak: stack a (3) + 2 one-off — the CLI flag and the docs fix need
nothing from the store`.

## The model

| Term          | Meaning                                                                                                                                                                                                       |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Streak**    | The planned set of PRs for one effort. Identified by its **streak slug** `#<streak-slug>`.                                                                                                                    |
| **Node**      | One planned PR of the streak, `n1 … nN`. A vertical slice under `pr-stack`'s boundary contract, of one kind (`pr-stack/references/node-kinds.md`).                                                           |
| **Unit**      | Where a node is placed: a **stack** of the streak, or **one-off**.                                                                                                                                           |
| **Stack**     | A registered `gh stack` inside the streak: linear, based on the trunk at its bottom, named by its **letter** — `stack a`, `stack b`, … A one-node "stack" does not exist: that node is one-off.             |
| **One-off**   | A node with no dependency on, and no dependent in, the unmerged rest of the streak. Its branch is cut from the trunk, its PR is based on the trunk, and no stack registers it. It carries **no letter**.       |
| **Edge**      | `nⱼ → nₖ`: `nₖ` consumes something `nⱼ` delivers — a surface it compiles against, or a behaviour its tests exercise (a **behaviour need**). Behaviour needs, and only they, decide the green waves.           |

### Node numbers — exactly as `pr-stack` numbers them, across the whole streak

The numbering is `pr-stack`'s (§ _Node numbers_ and `pr-stack/references/green-waves.md` § _Order
inside a green wave_), applied to **every node of the streak at once**:

1. Group **all** nodes into green waves from the behaviour needs: wave 1 is every node that needs no
   other node's behaviour (every one-off node is wave 1 by construction), wave _k_ every node whose
   unmet needs are all in earlier waves.
2. The **streak order** is the waves concatenated.
3. Inside a wave, **blockers lead**: most transitive dependents first, nodes nothing waits on last
   (the one-off nodes among them); a tie goes to the node whose dependencies are earliest, then to the
   most foundational.
4. **Label**: `n<k>` is the `k`-th node in the streak order. Never carry interview-order labels.

**Each stack's line is the streak order restricted to its members.** It is therefore a valid
topological sort, its node numbers ascend along it **with gaps** where other units' nodes sit, and
its waves never step back (read bottom to top, a stack's wave numbers never decrease — `1 1 2 3`,
never `1 2 1`). A one-off node has no line.

The worked example every section of this skill uses — a nine-node streak, slug `agent-tools`:

```
edges    n1 → n5 → n7, n8          n2 → n6 → n9          (n3, n4: none)
waves    1: n1, n2, n3, n4          2: n5, n6          3: n7, n8, n9
         wave 1 led by n1 (3 transitive dependents), then n2 (2), then the one-off nodes (0)
         wave 2: n5 (2 dependents) before n6 (1) · wave 3: n7, n8 (need n5) before n9 (needs n6)

units    stack a: n1 · n5 · n7 · n8      waves 1 2 3 3   n8 waits on n7 only because a stack is a line
         stack b: n2 · n6 · n9           waves 1 2 3
         one-off: n3, n4

titles   1a/9  2b/9  3/9  4/9  5a/9  6b/9  7a/9  8a/9  9b/9

✗ one stack   n1 · n2 · n3 · …   n3 and n4 depend on nothing, yet would wait on n1 and n2 to merge
```

### Placement — which nodes share a stack

The units are decided by the dependency graph, never by grouping or reading order. Three rules,
checked when the plan is made and again whenever pass 2 or a green changes an edge:

1. **Every unmerged dependency is an ancestor.** If `nₖ` depends on `nⱼ`, then `nⱼ` sits below `nₖ`
   in the **same stack**, so `nₖ`'s branch contains `nⱼ`'s code. A branch cannot compile against, or
   test, code it does not contain.
2. **Join only what depends.** Two nodes share a stack only when a chain of edges connects them. A
   node with no dependency and no dependent in the streak is **one-off**. Never put an independent PR
   into a stack for grouping — the streak slug in its title already groups it, and a stack would make
   it wait on merges it does not need.
3. **One connected group, one stack.** The nodes a chain of edges connects form one stack, which is
   linear (`gh stack` models a line). Where the group branches, **flatten** it into the streak order
   and say what that serialises, or **take the subtree out** of the streak into a later streak or PR
   that starts once its root has merged, recorded as a `<package-dir>/docs/todo/` entry naming the node that
   releases it. A stack is never based on another stack's branch, and no streak branch is based on a
   streak node that is not its predecessor in a registered stack.

So a chain becomes one stack, a set of independent changes becomes one-off PRs, and anything in
between becomes several stacks plus one-off PRs. A single node is just a PR, and a streak with a
single stack and no one-off node is just a stack — plan it with `/plan-pr-stack` (_One PR, a stack,
or a streak_, above). A streak with no stack at all is a set of one-off PRs
that still share one slug, one numbering and one landing report.

### Stack letters

Each stack of the streak carries a **letter**, `a`, `b`, `c`, … — its identity inside the streak.

- **Assigned at planning, in the order of each stack's lowest node number**: the stack holding the
  smallest `n<k>` among stacked nodes is `a`, the next `b`, and so on.
- **Stable afterwards.** A renumber changes node numbers, never a letter. A stack added later (a
  subtree that grew, a node a TODO gate added as a new stack) takes the **next unused** letter. A
  stack that dissolves (its nodes become one-off after an edge is disproved) **retires** its letter;
  a letter is never reused inside one streak.
- **A one-off node carries no letter.** In prose it is `n3`, or `n3 (one-off)` where the unit
  matters.
- **Notation**: a stacked node is written **`n4 (stack b)`** wherever a node is named with its unit —
  `## Stack Context`, `### Green wave`, PR bodies, ledgers, reports. In a PR title the letter rides
  on the number: **`4b/9`** (_Titles_ below).

### The streak slug

One slug for the whole streak, chosen once at planning and never changed, under `pr-stack`'s slug
rules (`pr-stack/references/pr-titles.md` § _The format_): short, kebab-case, associative. Every node
of the streak — in any stack, or one-off — carries it. The stacks do not get slugs of their own: a
stack is `#<streak-slug>` stack `b`.

## Where the streak is recorded

There is no streak document — no `STREAK-*.md`, for the same reasons `pr-stack` has no `STACK-*.md`
(`pr-stack/references/stack-context.md` § _Why per-changeset rather than one manifest_). Each node
records its own row; the whole map is read off the open PRs.

### Branches

`pr-<k>-<streak-slug>` for **every** node, stacked or one-off, where `k` is the node's number **when
its branch is cut** — as `pr-stack` names branches. Along a stack the numbers have gaps (stack `b`:
`pr-2-agent-tools` → `pr-6-agent-tools` → `pr-9-agent-tools`).

**The branch name is an identity, not the node's current number.** It is fixed when the branch is cut
and never renamed — a branch cannot be renamed under an open PR. A renumber or a link revision changes
`n<k>`, the title and the `**Streak**` line, never the branch: after an insert, `n7` may live on
`pr-6-agent-tools`. So **no command builds a branch name from a node number**. Each node's branch is
read from GitHub — its PR's `headRefName`, its predecessor's from `baseRefName` — or from its
changeset's `## Stack Context` `**Branch**` / `**Base**` lines, which always name the real branches.
The letter is not in the branch name either; `gh stack view` and the PR base say which stack a branch
is in.

### Titles

`pr-stack`'s format (`pr-stack/references/pr-titles.md` § _PR titles_), with the letter on `K`:

```
<type>(<package>): <what this PR delivers> (#<streak-slug> <K><letter>/<N>)   ← a node of stack <letter>
<type>(<package>): <what this PR delivers> (#<streak-slug> <K>/<N>)           ← a one-off node
```

`K` is the node number, `N` the streak's node count (all units together). `feat(chat): stream tool
results (#agent-tools 6b/9)` is node `n6`, in stack `b`, of a nine-node streak. Along stack `b` the
`K`s ascend with gaps; that, and the letter, tell a reviewer the PR belongs to a larger streak. Every
other title rule holds: the subject states the delivery as shipped, `<type>` follows the node's kind,
everything after `: ` is ≤ 100 characters including the group, titles are set with `gh api -X PATCH`.

### The changeset header — the `**Streak**` line

Every node's changeset — whichever template it follows (`pr-lifecycle/references/changeset.md`,
`pr-lifecycle/references/restructure.md`) — carries one header line, directly under `**Complexity**`:

```markdown
**Streak**: `#<streak-slug>` · n<k> · stack `<letter>`
**Streak**: `#<streak-slug>` · n<k> · one-off
```

It is the one place a context-free implementer, or a `grep '^\*\*Streak' docs/*/1-WIP/*.md`, learns
the streak, the node and its unit. Its absence means the changeset is not part of a streak. The
field is documented in `pr-lifecycle/references/changeset.md` § _Header Metadata_.

### `## Stack Context` — every node, one-off included

Every node keeps `pr-stack`'s `## Stack Context` (`pr-stack/references/stack-context.md`), so every
`pr-stack`-aware command finds what it reads there. A streak changes its first lines:

```markdown
## Stack Context

**Streak**: `#<streak-slug>` — node **n6 (stack b)** of 9 · [#<pr>](https://github.com/<org>/<repo>/pull/<pr>)
**Stack**: `b` — n2 · **n6** · n9 (position 2 of 3)
**Branch**: `pr-6-<streak-slug>` · **Base**: `pr-2-<streak-slug>`
**Successor**: `pr-9-<streak-slug>` — or `none — top of stack b`
**Placement**: stacked — <the edge that puts it here: `its tests exercise n2's ToolRegistry.register`>
```

```markdown
## Stack Context

**Streak**: `#<streak-slug>` — node **n3** of 9, one-off · [#<pr>](…)
**Stack**: none — one-off
**Branch**: `pr-3-<streak-slug>` · **Base**: `master`
**Successor**: none
**Placement**: one-off — depends on no node of the streak, and no node depends on it
```

The `**Kind**`, `**Workflow**`, `### Owned API surface`, `### Green wave`, `### Greenable
independently?` and `### Trunk-merge safety` parts are unchanged. In `### Green wave`, name nodes
**with their unit**: `**Concurrent with:** n5 (stack a)`, `**Blocks:** n9 (stack b)`, and the edges
line shows the whole streak's edges, units marked:

    stack a: n1 → n5 → n7, n8      stack b: n2 → n6 → n9      one-off: n3, n4

`**Epic**` follows the profile (`.agents/profile/tooling.md` § _Stack epic_); with an epic tool, a
streak has **one** epic whose DAG block covers every unit.

### The PR body — the `## Streak` block

In place of `pr-stack`'s `## Stack` block (`pr-stack/references/plan-pr-stack-pass1-submit.md` § _4d_),
near the top of every node's PR body:

```markdown
## Streak

`#<streak-slug>` — node **n6 (stack b)**, **6b of 9** · stack b: n2 · **n6** · n9 · base `pr-2-<streak-slug>` · [stack on GitHub](url)
<or, one-off:> `#<streak-slug>` — node **n3**, **3 of 9** · one-off · base `master`

**Kind:** … · **Verification:** V<n> — …           ← as pr-stack's block
**Wave 2 of 3** — waits on n2 (stack b) · **Concurrent with:** n5 (stack a) · **Blocks:** n9 (stack b)

    units   stack a: n1 · n5 · n7 · n8    stack b: n2 · n6 · n9    one-off: n3, n4
    edges   n1 → n5 → n7, n8      n2 → n6 → n9      (n3, n4: none)
```

The units line is the streak map. It lives in PR bodies only — never in a committed document — and a
renumber or link revision updates it in every open PR of the streak.

## Renumbering a streak

`N` is the whole streak's count, so **adding or removing a node anywhere retitles every open PR of
the streak**, in every unit; inserting a node renumbers every node after it. The command that changes
the shape owns the renumber, in the same run (`pr-stack/references/pr-titles.md` § _Renumbering when
the stack changes shape_): every open PR's title and `## Streak` block, and — as a commit on each
renumbered node's **own** branch — its `**Streak**` header line and `## Stack Context`. Letters do not
change. Merged PRs are not renumbered. A sweep node or a TODO-gate node appended at the end takes the
next number, so only `N` moves for the others: their titles change, their changesets do not.

## Landing

The units of a streak are independent of each other by the placement rules, so they land
independently:

- **A stack** lands bottom-up through `/merge-pr-stack` — `merge-async`, never `gh pr merge` — and
  every `pr-stack` landing rule holds (`pr-stack/references/landing.md` § _Golden rules for landing_).
  Two stacks never wait on each other.
- **A one-off PR** lands on its own, whenever it is green and approved, like any ordinary PR —
  `/yolo`'s Land with merge intent (`#automerge`).
- **Units may land in any order, but never two merges at once.** Nothing in the placement rules
  orders one unit after another, so a streak makes **no** streak-order landing promise. What it does
  require is one landing lane: every merge moves the trunk, so the next merge — in whichever unit —
  starts only after the previous one is `MERGED`, and re-proves its tip on the new trunk first
  (`pr-lifecycle/references/yolo-approve-land.md` § _Land_, step 2).

`/merge-pr-streak` lands a whole streak this way, taking the units in streak order as its default
walk (`references/land.md`); `/yolo-pr-streak` lands each node as it goes green, through the same
single lane (`references/yolo.md` § _Landing_).

## Membership — which PRs belong to the streak

A branch name is not proof of membership: anyone can open a PR whose head matches `pr-<k>-<slug>`,
from a fork or from this repository. Before a command dispatches, approves or merges a PR as a node of
the streak, **every** one of these holds, and a PR that fails one is excluded and reported, never
acted on:

1. **Same repository** — `isCrossRepository` is `false` (the head branch lives in this repository,
   not a fork).
2. **The streak's metadata matches** — the title carries the `(#<streak-slug> …)` group, and the
   changeset at the PR's **recorded head SHA** carries ``**Streak**: `#<streak-slug>` `` with the same
   node number and unit the title shows. Read it by SHA, never by branch: a merged PR's branch may be
   deleted, and its SHA still resolves —
   `sha=$(gh pr view <N> --json headRefOid --jq .headRefOid)`, then
   `gh api "repos/{owner}/{repo}/contents/<changeset path>?ref=$sha" --jq .content | base64 -d`
   (the path from `gh pr view <N> --json files`). A merged PR whose changeset was already wrapped
   away is checked on its title, author and plan alone — it is still a member, so its successors
   keep their unit.
3. **A known author** — the PR's author is the developer running the command (`gh api user --jq
   .login`) or a login the developer named for this streak.
4. **In the plan** — the PR is in the ledger the planning run wrote (`/yolo-pr-streak`), or in the
   list the developer confirmed by PR number (`/merge-pr-streak` Step 0, resume mode's status table).

The discovery query that lists candidates:

```bash
gh pr list --state all --limit 200 \
  --json number,title,headRefName,baseRefName,isDraft,state,isCrossRepository,author \
  --jq '.[] | select(.isCrossRepository | not) | select(.title | contains("(#<streak-slug> "))'
```

## Commands — read and run the reference for the work in hand

| When                                                                       | Read and run                                                                                 |
| -------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| `/plan-pr-streak` — plan a streak from requirements, two passes            | `references/plan.md`, over `/plan-pr-stack`'s procedure (`.agents/commands/plan-pr-stack.md`) |
| `/yolo-pr-streak` — plan it and implement every ready node while planning | `references/yolo.md`, over `/yolo-pr-stack`'s procedure (`.agents/commands/yolo-pr-stack.md`) |
| `/merge-pr-streak` — prepare and land every unit of a streak               | `references/land.md`, over `/fix-pr-stack` + `/merge-pr-stack` per stack, `/fix-pr` + Land per one-off |
| Adding a node to a streak's stack, or splitting one                        | `/add-to-pr-stack`, `/split-pr-to-stack` on that stack, then _Renumbering a streak_ above     |
| Any single node's `[wf]` rows                                              | that node's changeset; on a stacked node, `pr-stack`'s in-stack obligations                  |
