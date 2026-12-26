# `/yolo-pr-streak` — plan a streak and implement every ready node while pass 2 keeps going

## YOLO PR Streak — `/plan-pr-streak`, with `/yolo-pr-stack`'s pipeline over every unit

`/yolo-pr-streak` is `/plan-pr-streak` (`references/plan.md`) with `/yolo-pr-stack`'s
implementation pipeline bolted onto pass 2 (`.agents/commands/yolo-pr-stack.md`, all its sections in
`.agents/skills/pr-stack/references/yolo-*.md`). Run `/yolo-pr-stack`'s procedure end to end —
the one interview and `#yolo` after it, resume mode, sizing and announcing every subagent, the hooks
into pass 2, dispatch, the ledger, the per-node pipeline (`[G]` Green row, `[W]` Wrap row,
`[F]` `/fix-pr` and Approve), the Cursor offload, the completion gate, the sweep, landing, the
reports — with `/plan-pr-streak` in place of `/plan-pr-stack` and the changes below. Nothing is
skipped, shortened or relaxed. The model is `.agents/skills/pr-streak/SKILL.md`.

The pipeline treats every node alike, stacked or one-off. What differs is only **lineage**: a
stacked node has a predecessor whose head it must contain; a one-off node has none.


`/yolo-pr-streak` implies **`#yolo`** from the moment the developer accepts the interview's answers,
as `/yolo-pr-stack` does (`behaviour-modifiers` § _Commands that imply a modifier_). With
**`#automerge`** (merge intent) it lands every node of the streak as it goes green (_Landing_, below).

## The interview

`/yolo-pr-stack` § _What stays interactive_, over `/plan-pr-streak` Step 1: the streak map (edges,
placement, letters, waves, numbering) is part of the one interview, together with the concurrency
cap, and the size-split sweep reserved at the tail of **each stack** (none for one-off nodes). A
6h-streak revision that would join two units or move a node out of a registered stack is a halt ⛔,
not a decision `#yolo` may take — the interview can pre-approve it only by naming the node.

## Resume mode

`/yolo-pr-stack` § _Resume mode_, with Step R1 reading a **streak**:

- **Nodes**: the candidates from `pr-streak` § _Membership — which PRs belong to the streak_'s
  discovery query, each checked against its four conditions (same repository, matching `**Streak**`
  metadata, a known author, in the ledger). Under `#yolo` there is no one to confirm a PR that is not
  in the ledger: it is excluded and reported, never dispatched, approved or merged.
- **Units**: each node's changeset `**Streak**` header line and `## Stack Context` (at its branch
  head), confirmed by GitHub — a chain of PRs based on each other is a stack, and `gh stack view`
  (after `gh stack checkout <PR#>`) confirms it is registered; a node based on the trunk with nothing
  based on it is one-off. A chain that is **not registered** is a gap: adopt it
  (`gh stack init --base "$TRUNK" <its branches, bottom-up>`, then `gh stack sync` — the adopt path for PRs that already exist, `pr-stack/references/gh-stack.md`; `sync` rebases and pushes, so every branch of the chain must be free) before dispatching, and say so. A
  disagreement between a changeset and GitHub is reported; GitHub's topology wins.
- **Edges**: each node's `### Green wave`, as `/yolo-pr-stack` reads them.

R2 and R3 are unchanged; the status table carries a **unit** column (`stack b`, `one-off`).

## Dispatch — over the whole streak

`/yolo-pr-stack` § _Dispatch_, with these changes:

- **Readiness comes from the behaviour needs, never from a line.** Wave 1 — every one-off node and
  every stack root without needs — is ready as soon as its planning rows are ✅. A node whose needs
  are all in another node's `[G]` waits for that `[G]`, whatever its unit.
- **Lineage, stacked nodes only.** Before dispatching a stacked node, every delivered dependency's
  pushed head must be an ancestor of its branch. Read both branch names from GitHub (each PR's
  `headRefName`) — never build them from node numbers, which a renumber moves
  (`pr-streak` § _Branches_):
  ```bash
  dep=$(gh pr view <dep-PR> --json headRefName --jq .headRefName)
  node=$(gh pr view <node-PR> --json headRefName --jq .headRefName)
  git merge-base --is-ancestor "origin/$dep" "origin/$node" || echo STALE
  ```
  On `STALE` mark the row `blocked:lineage` and cascade `/pr-stack-rebase` from the lowest stale
  layer of **that stack** up to this node, naming the branches, when none of them is pinned or holds
  unpushed work; otherwise wait for its pipeline. A **one-off** node has no lineage: its base is the
  trunk, and a moving trunk is not a reason to hold it.
- **The cap is shared by the whole streak** (`3`, or the number the developer set): one queue in
  streak order, blockers first, whichever unit a node is in.
- **Re-check the links after every `[G]` report** (`/plan-pr-streak` Step 7b-streak). A failure stops
  dispatch above the affected layer of that stack (or for that one-off node) until its pipelines
  drain; other units carry on.

**Ledger**: `yolo-pr-streak-<slug>.md` in the scratchpad, `/yolo-pr-stack`'s rows plus a **unit**
column (`stack b · 2 of 3`, `one-off`).

## The pipeline, per node

`/yolo-pr-stack`'s, unchanged, with two differences on a **one-off** node:

- **No `/pr-stack-rebase`.** Its rows run as on an ordinary PR — the in-stack obligations
  (`pr-stack/references/in-stack-obligations.md`) do not apply, and Stage W's step 0 (stack rebase
  and leak check) is ➖.
- **No stack-shared exception in Stage W.** A one-off node has no tail to defer a split to: its
  `[W]` splits every file this PR crossed or grew over a size gate, itself.

Every subagent report names the node with its unit: `## [G] — n6 (stack b) #<PR>: ✅ done`.

Every stage, on every node, refreshes its PR body's living sections before it reports (`.agents/skills/pr-coordination/references/pr-body.md`);
the orchestrator checks that `## Progress` names the row the stage closed before it dispatches the
next stage.

## The completion gate

`/yolo-pr-stack` § _The completion gate, with pipelines running_, per unit:

1. Restore `ORIGINAL_BRANCH` (`/plan-pr-streak` Step 7) and run Step 7b-streak.
2. Wait for every pipeline of the streak to drain.
3. **Cascade per stack**, from that stack's lowest stale layer, naming its branches bottom-up; one-off
   nodes are not cascaded. Reopen every rebased layer at `[F]`, bottom-up, as written.
4. **Sweep, per stack**: `/yolo-pr-stack` § _The sweep node_ runs once **per stack**, at that stack's tail, appended
   with `/add-to-pr-stack` on that stack. It takes the next node number and the stack's letter
   (`(#<slug> 10b/10)`), and every open PR of the streak is retitled for the new `N`
   (`pr-streak` § _Renumbering a streak_). A one-off node never gets a sweep node: debris its `[W]`
   left means that `[W]` missed it — the node is reopened at `[W]` (a halt ⛔ when it is
   already `done`: reopening a ready PR is the developer's call).
5. **The TODO gate, once for the whole streak**: the TODOs the streak added — per unit, the diff of
   `*/docs/todo/*.md` from the merge base to the stack's top branch or the one-off node's branch —
   in one table with a **Unit** column. Each row is **continue** (a new node: on top of the stack
   whose surface it extends, via `/add-to-pr-stack`, or a new one-off PR on the trunk when it depends
   on nothing unmerged — placed by the placement rules, numbered `N + 1`, retitling the streak) or
   **defer**. A non-empty table halts the streak, as `/yolo-pr-stack`'s gate halts a stack.

## Landing

**With merge intent** (`#automerge`, `behaviour-modifiers` § _`#automerge` — merge intent_ — it
covers every node of the streak), each node's `[F]` ends with `/yolo`'s **Land** for that node
(`pr-lifecycle/references/yolo-approve-land.md` § _Land_):

- a **stacked** node through `merge-async`, once every predecessor **in its stack** has merged;
- a **one-off** node through Land's `#automerge` comment after its Approve — it has no predecessor
  and lands as soon as its own gates hold.

**One landing lane for the whole streak.** Units may land in any order — the streak makes no
streak-order landing promise (`pr-streak` § _Landing_) — but never two merges at once. The
orchestrator holds the lane: a node's Land starts only when no other node of the streak is between
starting its `#automerge` / `merge-async` and reaching `MERGED`; a node that is ready while
the lane is busy waits as `landing:queued`, first come first served. Every merge moves the trunk, so
each node re-proves its tip (Land step 2) when the lane reaches it.

**Without merge intent**, nothing merges: once the TODO gate has an answer for every row, report the
streak ready and point at `/merge-pr-streak`.

## What invoking `/yolo-pr-streak` decides

Everything `/yolo-pr-stack` § _What invoking `/yolo-pr-stack` decides_ lists, for every node of the
streak, plus: opening each one-off node's draft PR with `gh pr create --draft`, registering and
extending each stack with `gh stack init` / `add` / `submit`, appending a sweep node per stack, and
retitling every open PR of the streak for a renumber. Not decided: `gh stack unstack`, joining two
units, moving a node out of a registered stack, reopening a `done` node, deferring a TODO.

## Final report

`/yolo-pr-stack`'s, with the pipeline table **grouped by unit**:

```
stack a
  n1 #31  ✅ done      G haiku·low   W sonnet·low   (1 fix round)
  n5 #35  ✅ done      G sonnet·low  W sonnet·med   (2 fix rounds)
  n7 #37  ✅ done      …
  n8 #38  ✅ done      …
stack b
  n2 #32  ✅ done      …
  n6 #36  🔴 halted:F  …  — F: `test:it` red on the head
  n9 #39  ⏸ blocked:n6 (needs n6's behaviour)
one-off
  n3 #33  ✅ merged    via #automerge
  n4 #34  ✅ done      …
```

Then the streak map with final titles, every halt and what unblocks it, every link a red step or a
green moved, the cascade verdict per stack and per layer, each sweep node, and the TODO gate's table.
