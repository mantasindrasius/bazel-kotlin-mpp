# Keeping a branch current

## Keeping a branch current — per-worktree rebase vs stack-wide sync

There are two ways to bring stack branches back onto their parents, and picking the wrong one is how
concurrent `/green` work gets clobbered.

|                        | `/pr-stack-rebase` (single)            | `/pr-stack-rebase` (cascade)                                                                            | `gh stack sync` / `gh stack rebase` |
| ---------------------- | -------------------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------- |
| Scope                  | **the current worktree's branch only** | **the layers you named**, bottom-up                                                                     | **the whole stack**                 |
| Where the rewrite runs | here                                   | **in a worktree that owns each branch** — delegated via `git -C`, or borrowed here when nothing pins it | one worktree, for all branches      |
| Pushes                 | that one branch, `--force-with-lease`  | each branch individually, stopping at the first failure                                                 | every branch, atomically            |
| Needs branches free    | no — only the current one              | no — pinned branches are delegated to, not fought                                                       | **yes, all of them**                |
| Use from               | a per-PR `/green` worktree             | any clean worktree, including a planning one                                                            | a dedicated stack-wide worktree     |

**During concurrent implementation, each worktree rebases itself with single-mode
`/pr-stack-rebase`.** That is the shape that works when every stack branch is checked out somewhere,
and it is the mode every hard-gate caller uses.

**Cascade mode covers the case single mode cannot**: several layers went stale at once — typically
because a predecessor was greened and force-pushed — and nobody is sitting in each of those worktrees.
It is **not** `gh stack sync` in disguise. `sync` rewrites every branch and force-pushes them
atomically from one worktree, which git refuses when a branch is checked out elsewhere and which
would clobber whoever is mid-`/green` where it succeeds. Cascade instead rebases **only the named
layers**, runs each **inside a worktree that owns that branch**, refuses outright when such a worktree
has uncommitted or unpushed work, and pushes **one branch at a time**, stopping at the first conflict.

Its load-bearing mechanic is `--onto` with each layer's **recorded pre-rebase tip**: once layer K has
been rewritten, layer K+1's merge-base no longer exists on K, and a plain `git rebase origin/<base>`
there would replay **K's old commits** as K+1's own — silently duplicating a predecessor's work into
its successor's diff. That is exactly what running single mode N times by hand gets wrong.

`/green`, `/green-attack`, `/validate-changes`, and `/pr-wrap` **always** invoke `/pr-stack-rebase` on a stack branch before they
run implementation or a code diff — not only when `gh stack view` shows ⚠. Already-current is verify-and-publish (leak
check, no rewrite, push if the remote lacks this state). The rebased state is always on the remote
before the calling command starts its own work. A leaked `origin/<base>..HEAD` is a stop: do not analyze those files as this
PR's work and do not delete them.

Rules for the per-worktree path:

- **Bottom-up.** PRₖ is only worth rebasing once PRₖ₋₁'s worktree has rebased and pushed. Otherwise you
  rebase onto a tip that is about to move and pay for it twice.
- **Rebasing your branch makes your successors stale** — `gh stack view` will show them `⚠`. Expected,
  not a defect: each successor clears it by running `/pr-stack-rebase` in its own worktree. Say so in
  the output so the next worktree knows it is their turn.
- **Never `git rebase --update-refs`** from a per-PR worktree — it rewrites sibling stack branches
  all at once, which is the atomic, all-branches behaviour this path deliberately does not have.
- **A branch is only ever rewritten from a worktree that owns it.** Cascade mode delegates to the
  worktree that pins a branch (`git -C`) and borrows the current one only when nothing pins it —
  restoring the original branch afterwards, including after a failure.
- **Cascade stops at the first conflict or failure**, and never continues onto a half-resolved or
  stale parent. Report which layers completed, which stopped, and which were not attempted.
- **Never implement a predecessor-owned symbol while resolving conflicts.** If the base's stub
  conflicts with your code, keep the stub.

Reach for `gh stack sync` only when the stack's branches are free — typically the planning worktree
before submit, or the landing worktree between merges (`references/landing.md` § _Landing sequence_).

## ⚠ Needs rebase — the commit-after-branching trap

`gh stack view` marks a branch `⚠` when it does not contain the tip of its parent. The usual cause:
**a commit was added to a predecessor after its successor was already cut from it.**

It is easy to miss because GitHub's PR diff still looks correct — the diff is computed from the
merge-base, so each PR keeps showing only its own delta. Nothing is visibly broken; the stack is just
built on a stale parent.

Detect and fix:

```bash
gh stack view                 # look for ⚠
gh stack sync                 # cascade-rebase onto the correct parents, then push
# or, when trunk is pinned by another worktree:
gh stack rebase --no-trunk
```

Both of those are **stack-wide** and need every stack branch free. While branches are checked out in
per-PR worktrees, clear the `⚠` the per-worktree way instead: run `/pr-stack-rebase` in each affected
worktree, bottom-up (see the comparison above).

A plain git check for the same thing, parent by parent:

```bash
git merge-base --is-ancestor <parent> <child> && echo OK || echo "BROKEN <parent> -> <child>"
```

On conflict, `gh stack sync` restores every branch to its original state and tells you to run
`gh stack rebase` interactively. Rebasing rewrites successor SHAs and force-pushes — harmless on
drafts with no reviews, but on a reviewed PR it can dismiss approvals (see below), so say so before
doing it.
