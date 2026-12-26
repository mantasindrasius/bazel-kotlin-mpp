# Conflicts, approvals and recovery

## Recurring shared-file conflicts

When every PR edits the **same file** (a catalog/index table, a changelog, a shared descriptor),
merging each onto the growing `master` conflicts on that file every time. Resolve by **union** — keep
every PR's contribution — not `ours`/`theirs`.

Planning documents no longer belong to this category: each PR's stack context lives in its own
changeset, so the stack itself contributes no shared file to conflict on.

## Approval dismissal after resolution commits

If branch protection dismisses stale approvals, the conflict-resolution commit drops a prior
approval. Re-trigger it **after** that commit — where the review bot supports it, re-post `#skipreview` (`gh pr comment <N>
--body '#skipreview'`) and poll `gh pr view <N> --json reviewDecision,mergeStateStatus` until `CLEAN`.

## Recovery — a PR closed because its base branch was deleted

The **head branch is usually still intact** (only the base was deleted). You cannot reopen/re-base
the closed PR — recreate it against `master` from the surviving head branch:

```bash
git push -q origin <head-branch>
gh pr create --base master --head <head-branch> --title "<same title>" \
  --body "Recreated after #<N> auto-closed when its stacked base branch was deleted."
```

Then **re-register the stack** — a recreated PR is not part of the old stack object:
`gh stack init <branches bottom-to-top>` → `gh stack view` → `gh stack sync`.

## Recovery — the stack exists on GitHub but not locally

After deleting worktrees or on another machine, do not rebuild the stack by hand. `gh stack checkout`
discovers it from the GitHub API and sets it up locally:

```bash
gh stack checkout <PR-number-or-URL>   # any PR in the stack
gh stack view                          # confirm topology and status
```
