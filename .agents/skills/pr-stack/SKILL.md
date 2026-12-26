---
name: pr-stack
description: >-
  Principles for planning, tracking, and landing a STACK of dependent PRs — each PR based on the
  previous one's branch, not master. REQUIRES the `gh stack` extension: a stack must be registered
  as a real GitHub stack object, not merely a chain of base branches. Defines the stack model, the
  TWO independence properties (independently mergeable vs independently greenable — a stacked branch
  inherits its predecessors' stubs, not their behaviour), the REQUIRED per-changeset "Inherited
  Dependencies — do not implement here" declaration, NODE KINDS (every node's family —
  behaviour-adding / behaviour-changing / behaviour-preserving — decides its artifacts and the shape
  of its proof, and its kind decides its changeset's `## Workflow` preset: feature, bug fix, refactor,
  migration, infra, test rebalance, test style; the changeset is mandatory for every kind because a stacked PR is picked up
  context-free, and only the PRD varies) and the REQUIRED per-changeset "## Verification" method
  (the V1–V4 ladder: an executable test by default, a recorded baseline, a deterministic recorded
  command, a scripted manual procedure with consent — a code change with no way to tell whether it
  worked is not a reviewable PR), GREEN WAVES (wave 1 is every PR that can be
  started immediately; wave k is every PR whose unmet needs are all met by earlier waves) and the
  ordering rule they impose — the branch line is the waves concatenated, blockers leading each wave
  — NODE NUMBERS (n1..nN: the planning identity that exists before any PR does; PR numbers only for
  a dependency on the composition of an already-open PR), base tracking, per-changeset stack
  context (there is NO shared stack manifest — each changeset carries its own row, including its
  own green wave),
  forward-only doc linking, the golden rules for bottom-up landing (a deleted base branch CLOSES its
  dependent PR), the worktree rules (plan in the current worktree, switching branches one-by-one, in two passes —
  submit each PR with its planning docs as soon as its branch is planned, then revisit each bottom-up for its
  rebase + red commit; restore the original branch when done, including `master`, and cascade
  `/pr-stack-rebase` the whole stack as the completion gate; delete a temporary `/green`
  worktree as soon as that PR's loop finishes), per-worktree rebase (`/pr-stack-rebase` — one branch
  at a time, in a worktree that owns it; its cascade mode walks a named range bottom-up and is not
  `gh stack sync`), the in-stack obligations of every `## Workflow` row (`/green` and `/green-attack`
  always `/pr-stack-rebase` first then an ancestor-functionality gate, `/green` commits and pushes,
  `/validate-changes` and `/pr-wrap` always `/pr-stack-rebase` before any code diff and validate the
  implementation against the plan), milestone pushes
  (successors only get behaviour that has been pushed), the ⚠ needs-rebase trap, recurring union conflicts, approval re-trigger, and recovery. Load this whenever working a
  stack. The `/plan-pr-stack`, `/add-to-pr-stack`, `/split-pr-to-stack`, `/pr-stack-rebase`, `/fix-pr-stack`, `/merge-pr-stack`, `/green`,
  `/green-attack`, `/validate-changes`, `/pr-wrap`, `/merge`, `/repoint`, `/squash-pr`, and
  `/follow-up-branch` commands are the operational entrypoints; this skill is the shared model they
  all follow. Triggers: stacked PRs, PR stack, "PR based on another branch", add a PR to a stack,
  ad-hoc stacked PR, split a PR into a stack, A→B→C split B, green wave, node number, which PRs can
  be started first, node kind, bugfix / migration / refactor node in a stack, how is this PR
  verified, a PR with no tests, base branch deleted / PR auto-closed,
  retarget a PR base, follow-up branch off an open PR, gh stack.
allowed-tools:
  - Bash(git *)
  - Bash(gh *)
  - Read
  - Grep
  - Glob
  - Edit
  - Write
---

# pr-stack — the stacked-PR model

A **stack** is an ordered list of dependent PRs, each branched on its predecessor instead of
`master` and registered on GitHub with `gh stack`. This skill is the model every stack command
follows — `/plan-pr-stack`, `/add-to-pr-stack`, `/split-pr-to-stack`, `/pr-stack-rebase`,
`/fix-pr-stack`, `/merge-pr-stack`, `/green`, `/green-attack`, `/validate-changes`, `/pr-wrap`,
`/merge`, `/repoint`, `/squash-pr`, `/follow-up-branch` — so follow it exactly and keep the commands
and this skill in agreement. What runs on a node, and in which order, is that node's changeset
`## Workflow` (`.agents/skills/pr-lifecycle/SKILL.md`); this skill says what each row's command owes
the stack, never which command comes next.

**Before any stack operation**, run the preflight in `references/gh-stack.md` § _Required tooling_.
An absent `gh stack` stops the work — never fall back to `gh pr create`.

## What a stack is

> **A stack only when the work needs it.** One PR is a perfectly good outcome and the default. Plan
> a stack only when the work genuinely needs several PRs **and** each depends on the one below it;
> several PRs that are not all connected are a streak (`/plan-pr-streak`). The criteria for one PR vs
> a stack vs a streak: `.agents/skills/pr-streak/SKILL.md` § _One PR, a stack, or a streak — plan the fewest PRs that do the job_. (Local edit — PR streaks: `.agents/profile/local-edits.md`.)

A stack is an ordered list of PRs `PR₁ → PR₂ → … → PRₙ`, each branched on top of its
**predecessor**, not on `master`:

```
origin/master
   └── pr-1-<slug>      (base: origin/master)      ← PR₁
        └── pr-2-<slug> (base: pr-1-<slug>)         ← PR₂
             └── pr-3-<slug> (base: pr-2-<slug>)    ← PR₃
```

- **Predecessor** of PRₖ = PRₖ₋₁ (its base branch; PR₁'s is `origin/master`). **Successor** of PRₖ = PRₖ₊₁.
- PRs **merge in order**: PRₖ only after PR₁…PRₖ₋₁.
- The order is a valid **topological sort of the real dependencies**: if PR₄ consumes what PR₂
  delivers, PR₂ sits below it. Beyond that the order is a choice, and it must be _made_: the green
  waves concatenated, blockers leading each wave (`references/green-waves.md` § _Order inside a green wave_).
- **A PR that depends on nothing still occupies a position** — in wave 1, at the back of it.

### Node numbers — the identity that exists before any PR does

A **node** is a planned position in the stack, written **`n1 … nN`**. `n<k>` is the `k` in the branch
name `pr-k-<slug>` and the `K` in the title's `(#<slug> K/N)`. A node exists the moment the
decomposition is settled — _before_ anything is on GitHub. A **PR number** (`#2401`) exists only
after `gh stack submit` has opened that PR.

**The green waves, `Concurrent with:`, `Blocks:` and the dependency edges are written in node
numbers.** The grouping is decided during planning, when no PR number exists. A record keyed on PR
numbers would have to be written with empty slots for somebody to back-fill later, and a wave line
nobody back-filled is worse than no wave line at all.

**A PR number is for one thing: pointing at the composition of a specific PR** — a dependency on
what that PR actually _contains_, as opposed to what a planned node is _for_. That happens when the
thing depended on is already open: a layer added to a live stack, a slice of a PR being split, a
dependency reaching outside this stack. Write both there — **`n3 (#2403)`**.

Node numbers **move when the stack is renumbered** (`/add-to-pr-stack`, `/split-pr-to-stack`), and
that is their one cost: the rows that need new `K/N` titles need their wave rows re-checked in the
same pass. PR numbers never move — but they cannot be written down at the moment the decision is
made, which is the moment that matters here.

### A stack can be one unit of a PR streak

> **Local edit — PR streaks** (`.agents/profile/local-edits.md`;
> `.agents/profile/local-edits.md`).

A **streak** (`.agents/skills/pr-streak/SKILL.md`) is one effort that mixes one-off PRs with one or
more registered stacks. Its nodes are numbered `n1 … nN` across the **whole streak**, exactly as this
section numbers a stack's nodes, and each stack of the streak carries a **letter** — `n4 (stack b)`,
title group `(#<streak-slug> 4b/N)` — while a one-off node carries none. Inside a streak, "the stack"
means the stack this node belongs to: its line is the streak order restricted to its members, so its
node numbers ascend with gaps. Everything in this skill holds for that stack; `/plan-pr-streak`,
`/yolo-pr-streak` and `/merge-pr-streak` apply it to each stack of a streak.

## Branches — read and run the reference for the work in hand

| When                                                                                            | Read and run (`references/`)                                                                                                                                                                                                                          |
| ----------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Merging, deleting a branch, retargeting a base, unstacking** — before anything                | `references/landing.md` § _Golden rules for landing_, then § _Landing sequence_                                                                                                                                                                       |
| Choosing `gh stack` commands, `submit` vs `sync`, registering the stack                         | `references/gh-stack.md` § _The commands that matter_, § _A stack is a GitHub object, not just a chain of bases_                                                                                                                                      |
| Ordering the line, assigning waves                                                              | `references/green-waves.md` § _Order inside a green wave_                                                                                                                                                                                             |
| Deciding what a PR may inherit, stub or implement                                               | `references/independence.md` § _Two independence properties_, § _Declaring inherited dependencies_                                                                                                                                                    |
| Classifying a node: family, kind, preset, red step                                              | `references/node-kinds.md` § _Node kinds_, § _The matrix is a default, not a gate_                                                                                                                                                                    |
| Writing a node's `## Verification`                                                              | `references/verification.md` § _Verification_                                                                                                                                                                                                         |
| A restructure node, or a node above one                                                         | `references/restructure-node.md` § _A restructure node_                                                                                                                                                                                               |
| Running a `## Workflow` row on a stack branch (`/green`, `/validate-changes`, `/pr-wrap`)       | `references/in-stack-obligations.md` § _In-stack obligations_                                                                                                                                                                                         |
| Pushing a stack branch                                                                          | `references/milestone-pushes.md` § _Push at every milestone_                                                                                                                                                                                          |
| Setting, checking or renumbering a PR title                                                     | `references/pr-titles.md` § _PR titles_                                                                                                                                                                                                               |
| Resolving a branch's base, or its drift from the live PR base                                   | `references/base-tracking.md` § _Base tracking_, § _Remote base drift_                                                                                                                                                                                |
| Writing or reading a changeset's `## Stack Context`; linking docs between PRs                   | `references/stack-context.md` § _Stack context lives in each changeset_, § _Document linking rule_                                                                                                                                                    |
| The epic issue and its DAG block                                                                | `references/epic.md` § _Epic issues_, § _The epic must be correct, and every command that changes the stack revises it_                                                                                                                               |
| Checking out, creating or removing worktrees                                                    | `references/worktrees.md` § _Worktrees pin branches_, § _Delete a temporary worktree as soon as its branch is pushed_                                                                                                                                 |
| Bringing a branch onto its parent; a `⚠` in `gh stack view`                                     | `references/rebasing.md` § _Keeping a branch current_, § _⚠ Needs rebase_                                                                                                                                                                             |
| Shared-file conflicts, a dismissed approval, a PR closed with its base, a stack missing locally | `references/recovery.md`                                                                                                                                                                                                                              |
| `/add-to-pr-stack`                                                                              | `references/add-to-stack.md`                                                                                                                                                                                                                          |
| `/split-pr-to-stack`                                                                            | `references/split-to-stack.md`, then `references/split-to-stack-register.md`                                                                                                                                                                          |
| `/pr-stack-rebase`                                                                              | `references/rebase.md`, then `references/rebase-layer.md`                                                                                                                                                                                             |
| `/fix-pr-stack`                                                                                 | `references/fix-stack.md`, `references/fix-stack-plan.md`, then `references/fix-stack-fixes.md`                                                                                                                                                       |
| `/merge-pr-stack`                                                                               | `references/merge-stack.md`, then `references/merge-stack-wave.md`                                                                                                                                                                                    |
| A **streak** — one-off PRs and stacks as one effort; `/plan-pr-streak`, `/yolo-pr-streak`, `/merge-pr-streak` | `.agents/skills/pr-streak/SKILL.md`, then its `references/plan.md`, `references/yolo.md`, `references/land.md` |
| `/plan-pr-stack`                                                                                | `references/plan-pr-stack-overview.md` (§ _Step map_ places every step), then `plan-pr-stack-interview.md`, `-analysis.md`, `-kinds.md`, `-pass1.md`, `-pass1-submit.md`, `-pass2.md`, `-red-steps.md`, `-completion.md`, with `-rules.md` throughout |
| `/yolo-pr-stack`                                                                                | `references/yolo-overview.md` (§ _Section map_ places every section), then `yolo-resume.md`, `-sizing.md`, `-pipeline-dispatch.md`, `-pipeline-stages.md`, `-cursor-offload.md`, `-completion.md`, `-sweep.md`, `-reports.md`                         |
