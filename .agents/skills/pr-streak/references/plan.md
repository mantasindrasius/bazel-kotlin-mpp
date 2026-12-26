# `/plan-pr-streak` — plan a streak, in two passes

## Plan PR Streak — `/plan-pr-stack`, over every unit of a streak

`/plan-pr-streak` is `/plan-pr-stack` (`.agents/commands/plan-pr-stack.md`) run over a **streak**
instead of one stack. Run that procedure end to end — the interview, the kinds, the analysis and
deferred-work cross-check, pass 1, pass 2's red step per kind, the completion gate, the summary — with
the changes this file lists, step by step. A step this file does not name runs exactly as
`/plan-pr-stack` writes it, on every node, stacked or one-off. The model — numbering, placement,
letters, where they are recorded — is `.agents/skills/pr-streak/SKILL.md`; this file only says where
the procedure differs.

Use it when the work spans several PRs and **not all of them depend on each other**. Being invoked
does not oblige a streak: decide the shape first, by `pr-streak` § _One PR, a stack, or a streak —
plan the fewest PRs that do the job_. When one PR does the job, say so at the decomposition question
with the reason and plan **one PR** through the planning command of its kind (`/plan-red` for a
feature) — a perfectly good outcome. When every node ends up in one stack, the streak is a stack: say
so and continue as `/plan-pr-stack` (same steps, no letter, no `**Streak**` line).


## Step 0 — preflight

As `/plan-pr-stack` Step 0. `gh stack` is required as soon as the plan contains a stack; a streak of
one-off PRs only needs `gh`. Record `ORIGINAL_BRANCH` and `TRUNK` exactly as `/plan-pr-stack`'s
_Execution Flow_ does, and refuse a detached start.

## Step 1 — the interview: two more questions, one changed

Ask `/plan-pr-stack` Step 1 whole — decomposition, kind per slice, verification rung, trunk-merge
safety, the concurrency cap under `/yolo-pr-streak` — with these changes:

- **One PR, a stack or a streak — first** (new). Before any edge: does the work need more than one
  PR at all? Apply `pr-streak` § _One PR, a stack, or a streak_ and name the reason to split, or plan
  one PR and stop here. A streak is never chosen because this command was invoked.

- **Edges, with behaviour needs marked.** For each slice: which other slices does it consume
  something from — a surface it compiles against, or a behaviour its tests exercise? Record the real
  edges only; an invented edge makes an independent PR wait.
- **Placement** (new). Apply the three placement rules (`pr-streak` § _Placement_): each connected
  group of nodes is one stack, each unconnected node is one-off. Where a group branches, decide
  between flattening it (say which sibling becomes predecessor and what that serialises) and taking
  the subtree out of the streak (say what releases it).
- **Green waves and the streak order** (changed: over the whole streak). Waves from the behaviour
  needs, the streak order the waves concatenated, blockers leading each wave, then the labels
  `n1 … nN` and each stack's line as the streak order restricted to it (`pr-streak` § _Node numbers_).
  Check that no stack's waves step back.
- **Letters** (new). Letter each stack in the order of its lowest node number (`pr-streak` § _Stack
  letters_).

Present the **streak map** for approval before any document is written: every node with its kind,
one-line scope and owned surface; the edges with behaviour needs marked; the units — each stack's
letter and line, each one-off node; the waves and how the order inside each was sorted (the dependent
count behind each wave-leading node); every flattening and what it cost; the planned title of every
PR. Say that pass 2's red steps may disprove an edge (_Step 6h-streak_).

## Step 2 — analysis

As `/plan-pr-stack` Step 2 and 2b, once for the whole streak. A deferred-work entry that more than one
node runs into is claimed by **one** node; when the claiming node and another affected node sit in
different units, that shared fix is an edge the placement rules must see — the later node depends on
the claiming one, which joins their units or moves the fix into its own node. A restructure or
ground-softening node goes **below the nodes it softens, in their stack** — never as a one-off PR
whose dependents are stacked elsewhere.

**The size of each target**, once for the whole streak (`docs/architecture/flat-dependencies.md` § _Size_). Add up what all nodes bring to a target,
the one-off nodes too. Over 10,000 production lines → a **ground-softening** node that splits it, below the first node that would
pass the limit; when one-off nodes pass it together, the split joins them into its stack, or lands before the streak starts.
A target that passes the limit during the work gets a **sweep** node at the end.

**The edges that are not flat**, once for the whole streak (`docs/architecture/flat-dependencies.md` § _Edges that are not flat_). For each node, the
edges that are not flat in the code it changes, the one-off nodes too. Found → a **ground-softening** node that cuts the edge, below the first node
that works in it, placed as the split above is; only when the cut needs what the nodes bring, or the edge comes to light during the
work, a **sweep** node right after the work, planned in the node that worked in the edge.

**Step 2c — the open PRs**, once for the whole streak (`.agents/skills/pr-coordination/references/concurrent-prs.md`), the streak's own PRs excluded. A
_sequence after it_ mitigation is an external dependency of the node it touches: it does not join
units (the other PR is not a node), but it moves that node to a later wave. A one-off node whose whole
scope is another open PR's double work is dropped from the streak in the decomposition question.

## Step 3 — settle the plan

As `/plan-pr-stack` Step 3, plus: the **streak slug** (`pr-streak` § _The streak slug_), each stack's
**letter**, each node's **unit**, and the trunk. No streak document is written.

## Pass 1 — per node, in streak order: branch, docs, PR

Visit the nodes in **streak order** (`n1 → nN`), not unit by unit. Streak order is a topological
order, so a stacked node's predecessor always exists, with its planning commit, when the node is cut.

**4a — cut the branch, by unit:**

- **Stack root** (the lowest node of a stack) — as `/plan-pr-stack` 4a for PR₁:
  `git checkout --detach "origin/$TRUNK"`, then `gh stack init --base "$TRUNK" pr-<k>-<slug>`. Each
  stack of the streak gets its own `gh stack init`.
- **Stacked node above the root** — check out its **predecessor in its stack** (the stack's current
  top: the branch of the previous node of that stack's line, not of `n<k-1>`), then
  `gh stack add pr-<k>-<slug>`. **Switch the local stack context first**: after another stack's
  `gh stack init`, that stack is the current one, and `gh stack add` appends only to the current
  stack, on its top. So check the predecessor out through `gh stack`, and confirm it is the top:
  ```bash
  gh stack checkout "<predecessor branch>"   # restores that stack as the current local stack
  gh stack view --short                      # the predecessor must be this stack's top
  gh stack add "pr-<k>-<slug>"
  ```
  A plain `git checkout` of the predecessor is not enough.
- **One-off node** — `git checkout --detach "origin/$TRUNK"`, then `git checkout -b pr-<k>-<slug>`.
  No `gh stack` command touches it.

**4b — documents.** As `/plan-pr-stack` 4b, plus on every node: the changeset header's `**Streak**`
line, and the streak lines of `## Stack Context` — `**Streak**`, `**Stack**` (letter and line, or
`none — one-off`), `**Placement**` and the unit-marked `### Green wave` (`pr-streak` § _Where the
streak is recorded_). A one-off node keeps every other part of `## Stack Context`; its
`**Base**` is the trunk and its `**Successor**` is `none`.

**4c — commit 1**, as `/plan-pr-stack` 4c.

**4d — push and open the PR, by unit:**

- **Stacked node** — as `/plan-pr-stack` 4d: `git push -u origin HEAD`, `gh stack submit --auto`
  (never `--open`). `gh stack submit` works on the stack of the checked-out branch, so each stack is
  registered and extended separately.
- **One-off node** — `git push -u origin HEAD`, then an ordinary draft PR on the trunk:
  `gh pr create --draft --base "$TRUNK" --title "<title>" --body-file <planned-body-file>`. This is
  the one place `gh pr create` is right: `pr-stack`'s "never `gh pr create`" governs stack members, and
  a one-off node is not one.
- **Title** — `pr-streak` § _Titles_: `(#<slug> <K><letter>/<N>)` on a stacked node,
  `(#<slug> <K>/<N>)` on a one-off node, set with `gh api -X PATCH` as `/plan-pr-stack` 4d does.
- **Body** — the `## Streak` block (`pr-streak` § _The PR body_) in place of the `## Stack` block,
  then the living sections `## Purpose`, `## Changes` `(planned)`, `## Progress` (`.agents/skills/pr-coordination/references/pr-body.md`).
- **Verify** as 4d does: `draft=true`, based on its predecessor (stacked) or on `$TRUNK` (stack root,
  one-off), only its own files.

## Step 5 — pass 1 checkpoint

As `/plan-pr-stack` Step 5, per unit and for the streak as a whole:

1. Clean tree, every streak branch pushed.
2. `gh stack view` per stack (no ⚠); every one-off PR based on the trunk; no streak PR based on a
   streak branch that is not its stack predecessor. List them all at once:
   ```bash
   gh pr list --state open --limit 200 --json number,title,headRefName,baseRefName,isDraft,isCrossRepository \
     --jq '.[] | select(.isCrossRepository | not) | select(.title | contains("(#<slug> ")) | "#\(.number) \(.headRefName) → \(.baseRefName)  \(.title)"'
   ```
3. **Revise every title** against `pr-streak` § _Titles_: one slug on every node, `K` the node's
   current label, the letter on every stacked node and on no one-off node, `N` the final count of the
   whole streak.
4. Delete the whole-work discovery source and report pass 1, as Step 5 does — the report shows the
   streak map with PR numbers.

## Pass 2 — per node, in streak order: the red step its kind calls for

As `/plan-pr-stack` Step 6, in **streak order**, with these changes:

- **Re-check the open PRs once before the first node** (`.agents/skills/pr-coordination/references/concurrent-prs.md` § _Re-check_), over the whole
  streak — as `/plan-pr-stack` pass 2 does for one stack.

- **6b on a stacked node** rebases onto its predecessor **in its stack** — the branch its PR is
  based on (`gh pr view <N> --json baseRefName`), never a name built from a node number — and the
  leak check reads `git log --oneline "origin/$BASE..HEAD"` (exactly one commit). A stack root
  rebases onto `origin/$TRUNK` as PR₁ does.
- **6b on a one-off node** is skipped: its base is the trunk, it was cut from a fresh trunk tip in
  pass 1, and a trunk that moved since is not staleness to fix here. Check out the branch (6a) and go
  to 6c.
- **6c onward** — build, baseline, the red step of the node's kind, the guardrail, 6g's commit 2 and
  push — exactly as `/plan-pr-stack` writes them, on every node. 6g PATCHes the `## Streak` block
  and the living sections (`.agents/skills/pr-coordination/references/pr-body.md`).

### Step 6h-streak — revise the links the red steps disproved

After each node's 6g, compare what its stubs and tests actually compile against and exercise with
its `### Green wave` and `**Placement**`, and with the nodes still to come:

| What the red step showed                                                     | What to do                                                                                                                                                                                                                                       |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| A planned edge is not needed, and the node now has no edge at all | It may become **one-off** only with the developer's consent (a halt ⛔), by _Detaching a node from a registered stack_ below. Without consent it stays where it is, and the report names the unneeded edge |
| A behaviour need is only a surface need | Recompute the waves and the **whole streak order** (waves concatenated, blockers first). Any node whose label changes is renumbered (`pr-streak` § _Renumbering a streak_); a stack whose members now sit in a different order, or whose waves step back, is rebuilt in the new order (_Detaching a node_ below, with its consent) |
| A new edge to a node **below it in its stack**                               | Record it in both changesets (each on its own branch); no git change                                                                                                                                                                            |
| A new edge to a **one-off node** or a node of **another stack**              | Placement rule 1 is broken. ⛔ Halt the node's guardrail row with the options: join the units (rebuild the affected branches in the new order), take this node out of the streak until its dependency lands, or remove the edge (a double, a narrower test) |
| An edge of a node **not yet cut** changes                                    | Correct its plan now — it has no branch yet                                                                                                                                                                                                     |

Every revision ends the same way: recompute the waves and the streak order over the **whole** streak,
not only the touched stack — a node can move from wave 2 to wave 1 while its own stack still reads
`1 1`, and its label still changes. Renumber every node whose label changed (`pr-streak` §
_Renumbering a streak_). **Letters stay**: a stack keeps its letter through any renumber or reorder; a
stack that dissolves retires its letter, and a stack that a revision creates takes the next unused
one (`pr-streak` § _Stack letters_).

### Detaching a node from a registered stack

`gh stack unstack` removes the **whole** stack object, not one node, and retargets nothing, so making
a stacked node one-off — or rebuilding a stack in a new order — is a rebuild, done only with the
developer's consent, with every branch of that stack free (no worktree pins one):

1. **Unstack** the stack (`gh stack unstack`, after consent — `pr-stack/references/landing.md` §
   _Golden rules for landing_, rule 7).
2. **Retarget every PR whose base changes before any force-push** (`gh api -X PATCH
   repos/{owner}/{repo}/pulls/<N> -f base=<new base>`): the detached node to the trunk, its stack
   successor to the detached node's old predecessor (or the trunk when the node was the root). A push
   before the retarget can auto-merge a PR into its old base.
3. **Rewrite the branches**: the detached node's own commits onto the trunk
   (`git rebase --onto "origin/$TRUNK" "origin/<old base>"`); then the successors, bottom-up, onto their
   new bases with `/pr-stack-rebase` cascade mode, naming the branches. Push each with
   `--force-with-lease`. Check each PR's `changedFiles` holds only its own work.
4. **Re-register** what is left as a stack: `gh stack init --base "$TRUNK" <branches bottom-up>`, then
   `gh stack sync` (`pr-stack/references/gh-stack.md` — it links PRs that already exist and never
   opens one). A remainder of one node is not a stack: it is one-off too, and its letter is retired.
5. **Update the records** on each changed node's own branch — `**Streak**` line, `## Stack Context`
   — and every open PR's title and `## Streak` block.

## Completion gate

- **Step 6h (the epic)** — as `/plan-pr-stack`, one epic for the streak when the profile names an
  epic tool (`.agents/profile/tooling.md` § _Stack epic_; None in this repository).
- **Step 7 — restore `ORIGINAL_BRANCH`**, as written.
- **Step 7b-streak — re-check the links.** Recompute every node's wave from the final `### Green
  wave` sections, re-check the three placement rules and each stack's non-decreasing wave run. A
  failure is fixed (reorder, renumber, re-register) before Step 8.
- **Step 8 — the cascade, once per stack**, from this worktree, with the stack's branches named
  bottom-up as GitHub names them (`gh stack view`; e.g. `/pr-stack-rebase pr-2-<slug> pr-6-<slug> pr-9-<slug>`) — because positions `#1..#m` and
  node numbers differ inside a streak stack. Every layer is expected to come back already current. A
  one-off node has no layer and is not cascaded.
- **Step 9 — the summary**, as written, plus: the streak map (units, each stack's line with node
  numbers, letters and PR numbers, each one-off PR), the final title list showing one slug and each
  `K`, letter and `N`, the Step 7b-streak check, the cascade verdict per stack, and every 6h-streak
  revision — or the statement that no link changed, with the evidence.
- **Step 10 — where each node goes from here**: a stacked node follows `/plan-pr-stack` Step 10; a
  one-off node runs its own `[wf]` rows as an ordinary single PR (`/next`, `/yolo`), with no
  `/pr-stack-rebase` obligation. Each unit lands on its own (`pr-streak` § _Landing_);
  `/merge-pr-streak` lands them all.

## Rules

- **One PR is a good outcome.** Plan a streak only when the work genuinely needs several PRs and not
  all of them depend on each other (`pr-streak` § _One PR, a stack, or a streak_).
- **A streak is a set, not a stack.** Stack only what depends; every other node is one-off.
- **One numbering, `pr-stack`'s, across the whole streak.** Labels are streak positions; each stack's
  line is the streak order restricted to it; no stack's waves step back.
- **Every stacked node carries its stack's letter, every one-off node none** — in its title, its
  `**Streak**` header line, its `## Stack Context` and its PR body.
- **Each stack is registered on its own** (`gh stack init` / `add` / `submit`); a one-off PR is never
  registered and never based on a streak branch.
- **Plan in this worktree**, in streak order, and restore `ORIGINAL_BRANCH` before the cascades.
- Everything `/plan-pr-stack`'s rules say holds for every node (`pr-stack/references/plan-pr-stack-rules.md`).
