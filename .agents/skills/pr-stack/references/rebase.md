# `/pr-stack-rebase` — modes, preflight, base resolution, where to rebase

## PR Stack Rebase — one branch at a time, in a worktree that owns it

Bring a stack branch up to date with the latest tip of **its own base**. Two modes:

| Mode                 | Invocation                                                                              | Scope                                                                    |
| -------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| **Single** (default) | `/pr-stack-rebase` · `/pr-stack-rebase <base-branch>`                                   | the branch checked out in **this** worktree, and nothing else            |
| **Cascade**          | `/pr-stack-rebase from #2 to #4` · `#2..#4` · `2..4` · a list of PR numbers or branches | each named layer, **bottom-up**, each rebased in a worktree that owns it |

Single mode is the per-worktree counterpart to the stack-wide `gh stack sync`: it is what each
`/green` worktree runs for itself while a stack is being implemented concurrently. **It remains the
default and the mode every hard-gate caller uses.**

Cascade mode exists for the case single mode cannot serve: several layers have gone stale at once —
typically because a predecessor was greened and force-pushed — and nobody is sitting in each of those
worktrees to run the command themselves.

**Scope rule.** In either mode, exactly one branch is rewritten at a time, and only ever from a
worktree that owns it. Trunk is never fast-forwarded. Branches outside the requested set are never
touched.

**Hard-gate callers.** `/green`, `/green-attack`, `/validate-changes`, and `/pr-wrap` **always**
invoke this command in **single mode** on a stack branch **before any implementation or code diff**.
A ⚠-free `gh stack view` is not permission to skip it: leaked ancestor commits can still sit in
`HEAD` relative to a stale merge-base, and treating that as this PR's work (or deleting the "extra"
files) is how predecessor code gets destroyed. `/green` and `/green-attack` also need the latest
ancestor implementation before they start. If the branch already contains the latest base tip and the
commit range is this PR only, this command is a **verify-and-publish** — it does not rewrite history,
but it still makes sure the remote branch holds exactly this state (Step 4b). **A hard-gate caller must never widen itself into cascade mode**: rewriting branches
its user did not name is not part of "get my branch current".

> ### Cascade mode is still NOT `gh stack sync` / `gh stack rebase`
>
> Those rewrite **every** branch in the stack and force-push them **atomically from one worktree**.
> Git refuses to update a branch checked out elsewhere, so in the concurrent-green model they either
> fail outright or, where they succeed, rewrite a branch somebody is mid-implementation on. Use them
> only from a dedicated stack-wide worktree with every stack branch free — see `references/rebasing.md` § _Keeping a branch current_.
>
> Cascade mode differs on all three counts: it rebases **only the layers you named**, it runs each
> layer **inside a worktree that owns that branch**, and it pushes each branch **individually,
> stopping at the first failure** rather than atomically.

Contrast with the neighbours:

| Command                      | Scope                       | What it changes                                                                 |
| ---------------------------- | --------------------------- | ------------------------------------------------------------------------------- |
| `/pr-stack-rebase` (single)  | this worktree's branch      | replays this branch's commits on the **latest tip of its existing base**        |
| `/pr-stack-rebase` (cascade) | the named layers, bottom-up | the same, per layer, each in a worktree that owns the branch                    |
| `/merge`                     | this branch                 | **merges** the base in instead of rebasing (keeps history, adds a merge commit) |
| `/repoint`                   | this branch                 | **changes** the base (usually to `origin/master` after the predecessor landed)  |
| `gh stack sync`              | the whole stack             | cascade-rebases and force-pushes every branch, atomically, from one worktree    |

## Step 0: Parse the argument — which mode?

- **No argument** → single mode on the current branch.
- **One token that names a branch** (`/pr-stack-rebase pr-1-slug`) → single mode with an explicit base.
- **A range or list** — `from #2 to #4`, `#2..#4`, `2..4`, `pr-2-slug..pr-4-slug`, or two or more
  PR numbers / branch names → **cascade mode**.

PR numbers may be written as `#2` meaning _the second PR of this stack_ (its position), or as a real
PR number like `#2206`. **Disambiguate explicitly and say which reading you used** — a small integer
is almost always a stack position, but never guess silently. Resolve positions against
`gh stack view`, bottom-up, where position 1 is the branch based on trunk.

If the argument names layers that are not contiguous, say so and rebase the contiguous span that
covers them — a gap would leave a middle layer on a stale parent while its successor moved.

## Step 1: Preflight

```bash
git rev-parse --show-toplevel                 # the worktree we are pinning
git branch --show-current                     # the branch checked out here
git status --porcelain                        # must have no tracked-file changes
git worktree list                             # which branches are pinned where
gh stack view                                 # topology, and which PRs are open/merged
```

**Single mode.** If the current branch is not part of a stack (no `gh stack view` entry, no
`## Stack Context` in its changeset, no stacked PR base), stop and tell the user — `/merge` is the
command for an ordinary branch.

**Cascade mode.** The current branch does **not** need to be in the stack — cascade mode may be run
from a planning worktree, or any worktree sitting on an unrelated branch. What it does need:

- **A clean tree here**, because cascade may borrow this worktree (Step 3b). Commit first — never
  `--no-verify`, never amend, do not stash silently.
- **`ORIGINAL_BRANCH` recorded** before anything else, and restored at the end **including on
  failure**:
  ```bash
  ORIGINAL_BRANCH=$(git branch --show-current)   # must not be empty; refuse a detached HEAD
  ```
  A detached start cannot be restored to a named branch. Stop and ask the user to check one out.

## Step 2: Resolve each layer's base — MANDATORY (never assume master)

For every branch to be rebased, resolve what to rebase **onto**, in this order (the base-tracking
order in `references/base-tracking.md` § _Base tracking_):

1. **Explicit argument** — the base named by the user (single mode only).
2. **Registered stack** — `gh stack view --json`; read that branch's parent.
3. **That PR's changeset** — the **Base** named in its `## Stack Context` section.
4. **GitHub PR base** — `gh pr view <branch> --json baseRefName --jq '.baseRefName'`.
5. **Ask the user.** Never silently fall back to `master`.

State which rule resolved each base before doing anything.

### Step 2b: Reconcile with the remote PR base — MANDATORY, every layer, every run

Rules 1–3 are local or cached views; someone may have **repointed the PR on GitHub** since — usually
to `master` after its predecessor merged (GitHub retargets automatically when the base branch is
deleted), or to another branch. **The remote PR base is live truth** and is checked on every run,
whichever rule resolved the base above:

```bash
PR_JSON=$(gh pr view "$BRANCH" --json state,baseRefName 2>/dev/null) || PR_JSON=""   # live API, never cached
PR_STATE=$(jq -r '.state // empty' <<<"$PR_JSON")
REMOTE_BASE=$(jq -r '.baseRefName // empty' <<<"$PR_JSON")
```

- **No PR found** (`gh pr view` failed, or `PR_STATE`/`REMOTE_BASE` is empty — e.g. a local-only
  cascade layer) → nothing to reconcile; keep the resolved base and say so.
- **`PR_STATE` is `MERGED` or `CLOSED`** → skip the layer here, exactly as Step 3's "never rebase a
  merged or closed PR" rule says; do not reconcile or rebase it.
- **Normalize before comparing.** The changeset form is `Base: origin/master` while GitHub returns
  `master`: strip a leading `origin/` (and `refs/heads/`) from the resolved base, then compare
  branch names. Always build refs as `origin/<name>` from the **normalized** name — never
  `origin/$REMOTE_BASE` on a value that may already carry the prefix (`origin/origin/master`). A
  difference that disappears after normalizing is **not** drift.

| Normalized resolved base vs `REMOTE_BASE`                                      | Action                                                                                                                                                                        |
| ------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| equal                                                                          | proceed                                                                                                                                                                       |
| differ, and the base came from the **stack object, changeset, or local state** | **the remote wins.** Rebase onto `origin/$REMOTE_BASE` (below), then fix the local record of the base (below)                                                                 |
| differ, and the base came from an **explicit argument**                        | **STOP and ask.** The user named one base, GitHub says another — rebasing onto the argument while the PR base stays different leaves a PR diff that does not match the branch |

**Rebasing across a repoint.** The old base is no longer the upstream, and the branch still carries
the old base's commits (or their pre-squash originals), so a plain `git rebase origin/$REMOTE_BASE`
would replay the predecessor's work into this PR. Use the `--onto` form of Step 4.5 with the old
base's tip as `<upstream>`, found in this order:

1. `$OLD_TIP_<k-1>` recorded earlier in this run (cascade);
2. `origin/<old-base>` if that branch still exists on the remote;
3. else `git merge-base HEAD origin/<old-base-or-backup>` / `git reflog show origin/<old-base>` / the
   `backup/<old-base>-*` branch;
4. else the parent of this branch's first own commit (its real fork point).

Confirm it with `git merge-base --is-ancestor <upstream> HEAD` and read
`git log --oneline <upstream>..HEAD` — it must be **this PR's own commits only** — before rewriting.
When the predecessor was squash-merged into `REMOTE_BASE`, this is what makes its commits drop out.

**Do the same to the local branch.** The branch being rebased _is_ the local branch; after the rebase
it must also agree with the remote everywhere else:

- the local branch's upstream/tracking still points at `origin/<branch>` (`git branch -vv`);
- **this PR's changeset** `## Stack Context` → **Base** is updated to `REMOTE_BASE` (this PR's own
  changeset only, as `/repoint` does) and committed with the push;
- a local-only branch that **was** the old base and is now merged/superseded is left alone — never
  delete it (a successor may still base on it), just report it as stale;
- `gh stack view` is re-checked in Step 5; if the stack object still shows the old parent, say so and
  point at `gh stack sync` — this command never edits the PR base itself (that is `/repoint`).

In cascade mode, run 2b for **every** layer up front and show the user any layer whose remote base
drifted **before** rewriting anything: a repointed layer changes which layers are contiguous, and a
layer repointed onto `master` is no longer a successor of the layer below it.

## Step 3: Choose where each layer is rebased — the cascade's core rule

**A branch is only ever rebased from a worktree that owns it.** Per layer, in order:

### 3a. Delegate — a worktree already pins this branch

```bash
W=$(git worktree list --porcelain | awk -v b="refs/heads/$BRANCH" '
  /^worktree /{p=$2} $0=="branch "b{print p}')
```

If `$W` is non-empty, run that layer's whole rebase **inside that worktree** with `git -C "$W" …`.
This is the case that matters most, and it comes with a hard gate — **that worktree may belong to
somebody mid-`/green`**:

```bash
git -C "$W" status --porcelain | grep -v '^?? '                  # must be empty
git -C "$W" rev-list --count "origin/$BRANCH..$BRANCH"           # must be 0 — nothing unpushed
```

If either check fails, **STOP the whole cascade** and report which worktree and why. Rebasing under
somebody's uncommitted or unpushed work destroys it, and no amount of "it was probably fine" makes
that recoverable. Offer: they commit and push, or they run single-mode `/pr-stack-rebase` there
themselves.

### 3b. Borrow — no worktree pins this branch

Check the branch out **here**, rebase, push, and move on. This is safe precisely because nothing else
holds it:

```bash
git fetch origin "$BRANCH"
git checkout "$BRANCH"
```

Restore `$ORIGINAL_BRANCH` when the cascade finishes — see Step 6. Borrowing switches the working
tree, so `node_modules`, `dist`, `src/protogen` and venvs may no longer match; the build/test step
of that layer may need a reinstall, and a layer whose build cannot be verified must say so rather
than claim green.

### Never

- Never update a pinned branch from **this** worktree — git refuses, and forcing past it is how
  concurrent work is lost.
- Never `git worktree add` a new worktree per layer here. Each costs **~7 GB** in this monorepo once
  dependencies exist. Borrow-and-restore is the cheap path; delegate is the correct one.
- Never rebase a layer whose PR is **merged or closed**. Skip it, say so, and continue from the next
  open layer.
