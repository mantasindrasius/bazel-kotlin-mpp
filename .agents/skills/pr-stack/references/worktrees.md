# Worktrees and stack branches

## Worktrees pin branches — plan around it

**Git refuses to update a branch that is checked out in another worktree.** This is a git invariant,
not a `gh stack` quirk, and it constrains every stack-wide operation:

```
⚠ Failed to fast-forward master: cannot force update the branch 'master'
  used by worktree at '/path/to/repo'
```

Consequences:

- `gh stack sync` / `gh stack rebase` **cannot rebase a branch pinned by a worktree**, and cannot
  fast-forward trunk if trunk is checked out somewhere (typically the primary clone). `--no-trunk`
  skips the trunk half; for the rest, free the branch first.
- `gh stack init` and `gh stack checkout` **check a branch out**, so they fail if that branch is
  already checked out elsewhere.

So: **use one working tree for stack-wide operations** (`init`, `sync`, `rebase`, `modify`),
with the stack's branches free. Per-branch worktrees are fine for _editing_ a branch — `/green` never
needs `gh stack` to move a branch — but remove or park them before a stack-wide `sync` / `rebase`.

`/plan-pr-stack`'s per-layer `gh stack submit` is the exception that runs while planning: push the
**current** branch first (`git push origin HEAD`), then submit to open that PR. If a predecessor is
already pinned, submit may fail — stop; do not treat submit as a cascade rebase. `/green` checkouts
wait until planning has run its completion gate and restored the original branch — the planner's
second pass checks every stack branch out again, bottom-up, and a pinned one stops it.

**Plan in the current worktree**, not one worktree per PR. `/plan-pr-stack` records the starting
**named** branch (refuse detached HEAD), cuts each next layer with `gh stack init --base <trunk>` /
`gh stack add`, submits that PR immediately with its planning docs (pass 1), then revisits each
branch once in stack order for its rebase + red commit (pass 2), and **restores the original
branch** before the final cascade `/pr-stack-rebase` — if that branch was `master`, this worktree
is on `master` again (`git checkout master`, not detached `origin/master`). Do not keep a checkout
of a layer between visits — it pins the branch and blocks the agent who should be greening it. A worktree
in this monorepo costs **~7 GB** once `node_modules`, `src/protogen` and the per-package Python venvs
exist; six of them is ~42 GB. Create per-PR worktrees only when `/green` actually runs, and only for
the PRs being worked. `gh stack checkout <PR#>` reconstructs a stack branch later without needing
the old path.

### Delete a temporary worktree as soon as its branch is pushed

**Default: once a branch is pushed and the work in that worktree is finished, remove it immediately**
— unless the user has asked to keep it. "Finished" means the in-stack loop has run its course:
`/green` pushed, `/validate-changes` found no gaps, and `/pr-wrap` is done. A push at the end of
`/green` is not by itself the signal to delete — the same worktree still runs `/validate-changes` and
`/pr-wrap`. Do not leave worktrees lying around waiting for a cleanup pass. At ~7 GB
each they exhaust a disk quickly, and a pinned branch also blocks the stack-wide operations above.

Nothing is at risk once the branch is on the remote: the worktree holds no unique state, and
everything untracked in it (`node_modules`, `src/protogen`, venvs, `dist`) is regenerable.

**Verify before removing** — cheap, and the only thing standing between "reclaim disk" and "lose
work":

```bash
W=<worktree-path>; B=<branch>
git -C "$W" status --porcelain | grep -v '^?? '        # must be empty: no tracked-file changes
git -C "$W" rev-list --count "origin/$B..HEAD"          # must be 0: nothing unpushed
git rev-parse "$B" && git rev-parse "origin/$B"         # must match
```

If anything is unpushed or uncommitted, **push first** (or use `/abandon-worktree`, which commits a
`wip:` change, pushes, then clears artifacts). Never discard tracked work to reclaim space.

Then:

```bash
tools/worktrees/remove.sh <worktree-path>   # git worktree remove --force + prune, and the worktree's Bazel output base
```

The script stops the worktree's Bazel server (`bazel --noblock_for_lock shutdown`, after reading `bazel info output_base`),
removes the worktree with `git worktree remove --force` (untracked build artifacts are expected) and `git worktree prune`,
then deletes that output base, which Bazel keeps outside the worktree. It never touches the shared disk cache or the
repository cache, and refuses (exit 3) while a Bazel command still builds there (`AGENTS.md` § _Bazel cache_). (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)

Removal can take minutes while the output base is deleted — reasonable to run in the background.

**Never delete the branch.** `git worktree remove` does not, and must not: a stack branch is a
successor's base, and deleting it closes that PR (golden rule 2).

**Keep the worktree when:**

- The in-stack loop is still running in it — `/green` has pushed but `/validate-changes` or
  `/pr-wrap` has not finished. Remove it after `/pr-wrap`.
- The user asked to keep it, or is still working in it.
- It was handed to a human to continue in — e.g. opened in an editor by
  `scripts/worktree-handoff.sh`. Removing that destroys their session; leave it.
- The branch has unpushed commits or uncommitted tracked changes. Push, then remove.

To come back later: `git worktree add <path> <branch>`, or `gh stack checkout <PR#>` for a stack
branch, then reinstall dependencies. Recreating is cheap; losing unpushed work is not.
