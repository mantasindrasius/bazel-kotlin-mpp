# `/pr-stack-rebase` — rebase one layer, publish, report

## Step 4: Rebase one layer

Run these for the layer's branch, in the worktree Step 3 chose (`git -C "$W"` when delegating).

1. **Fetch only what is needed** (no trunk fast-forward, no `--all`):
   ```bash
   git fetch origin <base> <branch>
   ```
2. **Already current? Verify leak-free, then return without rewriting.**
   ```bash
   git merge-base --is-ancestor origin/<base> HEAD && echo CURRENT || echo STALE
   git log --oneline origin/<base>..HEAD                   # must be ONLY this PR's own commits
   ```
   - **CURRENT and the log is this PR only** → report "already current, leak-free, no rewrite", skip
     the backup and the rebase, **but still run Step 4b** — current locally is not the same as
     current on the remote. In single mode, continue from Step 5 afterwards. In cascade
     mode, **record this layer's tip as unchanged and move to the next layer** — a layer that did not
     move does not make its successor stale. (If Step 4b then _changed the remote tip_ — a local-ahead
     branch got pushed — the layer did move for its successors: record it as **published**, and treat
     its successors as stale exactly as after a rebase.) Do **not** treat this as a skip of the command: the leak
     check _is_ the work.
   - **CURRENT but the log contains predecessor commits** → ancestor work leaked into this range.
     This is the rewritten-base / wrong-merge-base case. Do **not** analyze those files as this PR's
     work and do **not** delete them to "clean" the diff. Use the `--onto` form below with the
     predecessor's previous tip as `<upstream>`.
   - **STALE** → continue; the branch does not contain the latest base tip.
3. **Backup branch** — cheap insurance before any history rewrite:
   ```bash
   git branch backup/<branch>-$(date +%Y%m%d-%H%M%S)
   ```
4. **Record this layer's pre-rebase tip — REQUIRED IN CASCADE MODE.**
   ```bash
   OLD_TIP_<k>=$(git rev-parse "origin/<branch>")
   ```
   **This is the mechanic that makes a cascade correct, and the reason running single mode N times by
   hand goes wrong.** Once layer K has been rebased, layer K+1's recorded merge-base is a commit that
   no longer exists on K. A plain `git rebase origin/<base>` at layer K+1 would then replay **K's old
   commits** as if they were K+1's own, silently duplicating the predecessor's work into the
   successor's diff. So each layer's `<upstream>` is the tip its base had **before** this run
   rewrote it.
5. **Rebase this branch only:**

   ```bash
   # first layer, base not rewritten by this run:
   git rebase origin/<base>

   # any layer whose base WAS rewritten by this run (every cascade layer after the first that moved),
   # or a base that was force-pushed earlier by somebody else:
   git rebase --onto origin/<base> "$OLD_TIP_<k-1>" <branch>
   ```

   When the base was rewritten by somebody else before this run and no `OLD_TIP` was recorded,
   recover it from `git reflog show origin/<base>` or the backup branch.

   Never `git rebase --update-refs` — it rewrites sibling stack branches all at once, which is the
   atomic, all-branches behaviour this command deliberately does not have.

6. **Resolve conflicts preferring this branch's own surface.** This PR owns its symbols; the base owns
   its own. On a shared catalog or index file, resolve by **union** — keep both contributions
   (`references/recovery.md` § _Recurring shared-file conflicts_). **Never implement a
   predecessor-owned symbol while resolving** — if the base's stub conflicts with your code, keep the
   stub. **Never delete predecessor-owned files or stubs to resolve a conflict.**

   **In cascade mode a conflict stops the run.** Resolve this layer, or abort it
   (`git rebase --abort`) and report — never continue to the next layer, which would rebase it onto a
   half-resolved parent. Say which layers were completed, which one stopped, and which were not
   attempted.

7. **Build and test** — package-level `build` / `type-check` / tests for the affected packages. Fix until the branch
   is in the same state it was before the rebase (green stays green; a still-red `/green` in progress
   stays red for the same reasons, not new ones). In cascade mode, report each layer's state
   separately; a layer whose build could not be verified (borrowed worktree, stale dependencies) must
   be reported as unverified, never as green.
8. **Reviewed-PR gate.** A rebase rewrites SHAs and requires a force-push, which can dismiss
   approvals under branch protection. If the layer's PR is **not a draft and has an approval**, say
   so and **ask before force-pushing that layer**. In cascade mode ask about all affected layers up
   front, in Step 3, rather than interrupting halfway through.
9. **Publish this branch only** — Step 4b, below. It is not optional and does not wait for the
   caller's own work to finish.

### Step 4b: Publish the rebased state — BEFORE the caller starts any work

The rebased (or verified-current) branch **must be on the remote before the caller's own work
begins.** `/green`, `/fix-pr`, `/pr-wrap` and the rest then start from a pushed baseline: a rebase
that lives only in this worktree is invisible to successors, to CI, and to every other worktree's
`/pr-stack-rebase`, and it is lost if the worktree is. This also runs on the already-current path,
where it covers a branch rebased locally earlier but never pushed.

```bash
# 1. Does the remote branch exist? Probe first — a fetch of a missing ref is an error, not a state.
if git ls-remote --exit-code --heads origin <branch> >/dev/null; then
  git fetch origin <branch>
  git rev-parse HEAD "origin/<branch>"                       # same SHA → nothing to push
  git merge-base --is-ancestor "origin/<branch>" HEAD && echo REMOTE-BEHIND   # we are ahead
  git merge-base --is-ancestor HEAD "origin/<branch>" && echo REMOTE-AHEAD    # remote has more
else
  echo NO-REMOTE
fi
```

| State                                                                      | Action                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `HEAD` == `origin/<branch>`                                                | already published — nothing to do                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| `NO-REMOTE`                                                                | `git push -u origin <branch>`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| `REMOTE-BEHIND` (remote tip is an ancestor of `HEAD`; only local is ahead) | `git push origin <branch>` — a plain push, no force                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| `REMOTE-AHEAD` (`HEAD` is an ancestor of the remote tip)                   | **STOP — never push.** Another worktree or person pushed commits this one lacks. Refresh this branch from the remote (`git merge --ff-only "origin/<branch>"`, then re-run the leak check and Step 4.2) before anything else                                                                                                                                                                                                                                                                                              |
| Diverged (neither is an ancestor of the other)                             | Push **only if this run rewrote the branch** _and_ `origin/<branch>` still equals the pre-rebase tip recorded in item 4 (a recorded tip is the proof that the remote holds nothing but the history this run replaced): `git push --force-with-lease=<branch>:<recorded-old-tip> origin <branch>`, after the Reviewed-PR gate (item 8). Anything else — an already-current branch that diverged, or a remote tip that is not the recorded one — is **STOP**: someone else's commits are on the remote; report, never force |

The explicit `--force-with-lease=<branch>:<sha>` form matters: bare `--force-with-lease` trusts the
remote-tracking ref Step 4b just fetched, so it would happily "lease" a newer tip and overwrite it.

The leak check (Step 4.2) has passed by now and the tree is clean (Step 1), so only this PR's own
commits go up. Never plain `--force`, never `--no-verify`, never push a branch other than the layer
being processed, and never push several branches atomically. If the push is rejected, re-fetch and
re-evaluate the table — the remote moved; never escalate to `--force`.

**If the branch could not be published** (reviewed-PR gate answered no, push rejected, remote ahead or
unexplained divergence), **stop and
tell the caller: nothing is published, so it must not start its work.**

## Step 5: Report successors as stale

Rebasing a branch leaves every successor **outside the processed set** on a stale parent —
`gh stack view` will mark them `⚠`. That is expected, not a defect: each such successor's own
worktree clears it with single-mode `/pr-stack-rebase`. Name them in the output so the user knows who
runs it next.

In cascade mode this applies only to layers **above the top of the range** — the layers inside the
range were just brought current by the run itself. Skip the step entirely for any layer that Step 4.2
reported already-current **and** Step 4b left the remote tip unchanged; a layer whose remote tip moved
because 4b published it counts as moved — its successors are stale, name them.

Then check the topology (read-only, safe from any worktree):

```bash
gh stack view
```

## Step 6: Restore the borrowed worktree — MANDATORY in cascade mode

If any layer was borrowed (Step 3b), this worktree is sitting on a stack branch and **pinning it**,
which blocks whoever should be greening it:

```bash
git checkout "$ORIGINAL_BRANCH"
git branch --show-current      # must equal ORIGINAL_BRANCH
```

Do this **even when the cascade failed part-way** — an aborted run must not leave the worktree
parked on somebody else's branch. Confirm the restore in the report. Never delete a stack branch:
a successor bases on it, and deleting it closes that PR.

## After the rebase

Report:

- **which mode ran**, and for cascade, the resolved layer list bottom-up and how `#N` was read
  (stack position vs PR number);
- the resolved base for each layer and **which rule resolved it**, and whether the **remote PR base
  differed** (Step 2b) — old base → remote base, and the `<upstream>` used for `--onto`;
- per layer: **already current vs rebased**, where it ran (**delegated** to which worktree path, or
  **borrowed** here), old → new HEAD SHA (or unchanged), and the commits in `origin/<base>..HEAD`
  (that PR's own delta only);
- whether each layer's leak check passed (commit range is that PR only);
- conflicts resolved and how;
- build/test state per layer — explicitly flagging any layer reported **unverified**;
- **which successor branches now need their own `/pr-stack-rebase`, and in what order** (none when
  everything in range was already current);
- whether a force-push may have dismissed an approval (and the `#skipreview` re-trigger if so);
- **for cascade: that `$ORIGINAL_BRANCH` was restored**, and any layer skipped (merged/closed) or not
  attempted (stopped at a conflict).

## Rules

- **One branch rewritten at a time, always from a worktree that owns it.** Delegate with `git -C` to
  the worktree that pins it; borrow this worktree only when nothing pins it.
- **Never rewrite a branch pinned by another worktree from here**, and **never** proceed when that
  worktree has uncommitted or unpushed work — stop the cascade and report.
- **Cascade runs bottom-up and stops at the first conflict or failure.** Never continue onto a
  half-resolved or stale parent.
- **In cascade mode, each layer after a rewritten base uses `git rebase --onto <base> <recorded
  pre-rebase tip>`.** A plain rebase there duplicates the predecessor's commits into the successor.
- **Restore `$ORIGINAL_BRANCH`** when cascade mode borrowed this worktree — including after a failure.
- **Publish before the caller works.** A rebased or verified-current stack branch is pushed (Step 4b)
  before `/green`, `/fix-pr`, `/pr-wrap`, etc. begin; an unpublished baseline blocks them.
- **Hard-gate callers use single mode only.** `/green`, `/green-attack`, `/validate-changes`, and
  `/pr-wrap` never widen into a cascade; a ⚠-free view is not a skip, and already-current is
  verify-and-publish, not a rewrite.
- Never run `gh stack sync` / `gh stack rebase` from a per-PR worktree.
- Never `git worktree add` a worktree per layer — ~7 GB each in this monorepo.
- Never rebase a merged or closed PR's branch; skip it and say so.
- Never delete a stack branch — a successor bases on it, and deleting it closes that PR.
- **Always compare against the live remote PR base** (Step 2b). If it was repointed, the remote wins and
  the branch is rebased `--onto` the new base using the old base's tip as upstream — never plain rebase.
- Never `--force` (use `--force-with-lease`), never `--no-verify`, never amend, never
  `git rebase --update-refs`.
- Never implement a predecessor-owned symbol while resolving conflicts.
- Never delete predecessor-owned files or stubs to "clean" a leaked diff — rebase (or `--onto`) instead.

## Related

**Commands**: `/merge`, `/repoint`, `/plan-pr-stack`, `/add-to-pr-stack`, `/split-pr-to-stack`,
`/green`, `/green-attack`, `/validate-changes`, `/pr-wrap`, `/fix-pr-stack`, `/merge-pr-stack`
**Skill**: `pr-stack` (`.agents/skills/pr-stack/SKILL.md`)
