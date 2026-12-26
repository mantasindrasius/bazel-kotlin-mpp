# Base tracking

## Base tracking — source of truth

The authoritative base of a branch is its **GitHub PR base** (`baseRefName`):

```bash
gh pr view <branch> --json baseRefName,number,url --jq '.baseRefName'
```

Commands MUST resolve a branch's base in this order:

1. Explicit argument passed by the user (e.g. `/merge some-branch`).
2. The **registered stack** — `gh stack view --json` from a branch in the stack. This is the most
   authoritative source when the stack is registered. Note it errors with
   `current branch "X" is not part of a stack` when run from outside one, which is itself a useful
   signal that the stack was never registered.
3. This PR's changeset — `## Stack Context` → **Base** (`references/stack-context.md` § _Stack context lives in each changeset_).
4. `gh pr view <branch> --json baseRefName` — the open PR's base.
5. If none resolve, **ask the user** — never silently fall back to `master`.

> `/merge` merges from the **resolved base**, not from `master`. Only `/repoint` changes a base to
> `origin/master`.

### Remote base drift — the live PR base outranks the local record

The five-step order above finds the base the _local_ view believes in. The PR base on GitHub can
change underneath it — a predecessor merged and GitHub retargeted the PR to `master`, or somebody
repointed it by hand. Every command that **rebases or merges a stack branch onto its base**
(`/pr-stack-rebase`, `/merge`, `/fix-pr-stack`, and the hard-gate callers through them) MUST also read
the live `gh pr view <branch> --json baseRefName` and compare it with the resolved base:

- **Differs, base came from stack object / changeset / local state** → the remote wins: restack
  onto `origin/<remote-base>` with `git rebase --onto origin/<remote-base> <old-base-tip> <branch>`
  (never a plain rebase — it replays the old base's commits), and update this PR's changeset
  `## Stack Context` **Base** to match.
- **Differs, base came from an explicit argument** → stop and ask.
- Only `/repoint` ever _changes_ the PR base on GitHub; these commands follow it, never write it.

Details and the `<old-base-tip>` lookup order: `references/rebase.md` § _Step 2b: Reconcile with the remote PR base_.
