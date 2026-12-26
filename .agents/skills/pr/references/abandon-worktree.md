# /abandon-worktree — push unpushed work and clear the worktree

Abandon the current worktree by saving any work to the remote branch, then clearing all local artifacts.

## Workflow

### 1. Check for uncommitted changes

- Run `git status` to see if there are uncommitted changes.
- If there are staged or unstaged changes, commit them with a `wip:` prefix message summarizing what's there.
- If there are no changes at all (committed or uncommitted) ahead of the remote, inform the user and ask if they still want to clear the worktree.

### 2. Push to remote

- Push the current branch to its remote tracking branch.
- If no upstream is set, push with `-u origin <branch-name>`.
- **If the push fails, STOP and report the error. Do NOT proceed to clearing.**

### 3. Clear the worktree

- Only after a successful push, run `yarn worktree:clear` (`git clean -fdx -e '.env' -e '.env.*'`) to remove all ignored and untracked files (node_modules, dist, .nx/cache, etc.). `.env` files are kept — they hold local secrets and are not in git.
- This returns the worktree to a minimal state so git can garbage-collect it later.
- In this Bazel repository there is no `yarn worktree:clear`: first run `tools/worktrees/remove.sh --output-base-only <worktree>`, which stops the worktree's Bazel server and deletes its output base (kept outside the worktree, and most of its size; never a shared cache), then `git clean -fdx -e '.env' -e '.env.*'`. When it exits 3, a Bazel command still builds there: stop and report it. (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)

### 4. Report

- Confirm the branch name and remote URL that was pushed to.
- Confirm the worktree has been cleared.
- Remind the user they can delete the worktree with `git worktree remove <path>` when ready, or leave it for garbage collection.
  Here that is `tools/worktrees/remove.sh <path>`, which takes the worktree's Bazel output base with it. (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)
