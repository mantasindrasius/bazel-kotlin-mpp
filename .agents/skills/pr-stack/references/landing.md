# Landing a stack

## Golden rules for landing (read before merging anything)

The dependency is encoded in **branches**, so branch lifetime and merge order matter — get them
wrong and GitHub silently **closes** PRs. Registering the stack does not repeal these rules; it
automates some of the bookkeeping.

1. **Merge bottom-up.** Land PR₁ (closest to `master`) first, then PR₂, then PR₃. Never merge a
   higher PR before the one it is based on. Nothing in GitHub enforces this, registered or not.
2. **A branch must stay intact until no open PR bases on it.** PR₁'s branch is PR₂'s base — deleting
   it while PR₂ is open **closes PR₂**, and a PR whose base branch no longer exists **cannot be
   reopened or re-based via the API**. This is the #1 way stacks break.
3. **A registered stack merges only through `merge-async`.** `gh pr merge`, the ordinary REST
   merge and the `#automerge` bot's regular merge are all off the table — the first two are
   **refused**:
   ```
   $ gh pr merge <N> --squash
   GraphQL: This pull request is part of a stack and must be merged using the
   asynchronous merge REST API. (mergePullRequest)

   $ gh api -X PUT repos/{owner}/{repo}/pulls/<N>/merge -f merge_method=squash
   403  Merging stacked PRs via this endpoint is not supported.
   ```
   Use `PUT /repos/{owner}/{repo}/pulls/<N>/merge-async`, which returns
   `{"status":"pending","details":{"uuid":…}}`, and poll
   `GET /repos/{owner}/{repo}/pulls/<N>/merge-async/{uuid}` until `status` is `merged`.
   **`pending` means enqueued, not merged** — poll before touching the next PR. `/merge-pr-stack`
   drives this loop.
4. **Do not retarget a registered stack's PR — GitHub owns it.** `PATCH .../pulls/<N> -f base=…`
   answers `422 Cannot change the base branch because the pull request is part of a stack.` After a
   merge GitHub **restacks** the successor — retargets _and_ rebases it — so it comes out based on the
   trunk carrying only its own files, with nothing to do locally. `delete_branch_on_merge` is safe on
   a registered stack for the same reason: the cascade in rule 2 is GitHub's to manage.
5. **The auto-restack only happens when the rebase is clean.** On a conflict GitHub leaves the
   successor on a **stale base**, `CONFLICTING`, with a diff that includes every already-merged
   predecessor — an inflated `changedFiles` is the tell. Repair it by hand, and **check
   `changedFiles` after every merge** rather than assuming. See § _Repairing a failed restack_ below.
6. **Each PR owns only its own diff.** Don't cherry-pick earlier commits forward, and never
   implement a symbol another PR owns.
7. **Never `gh stack unstack` without explicit consent** — it deletes the stack on GitHub, not just
   locally. `--local` is the safe variant.

## Landing sequence

### Registered stack — the default path

Two commands, in order. **Do not merge without the fix pass** — predecessor-comment windows close
when a PR lands.

1. **`/fix-pr-stack`** — wait for CI and review-bot on each PR's **current SHA before any
   rebase**, sweep every review **thread** (the full discussion, including human replies and
   reactions to bot comments), **assess TODOs and code issues this stack added** and plan with the
   user to **rescope an existing PR** or **add PR(s) at the tail**, then bottom-up rebase, conflict
   resolution, and local-gated fixes. After each push it **does not wait for CI**; it trusts the
   local build. Records progress in `tmp/pr-stack-<slug>.md` (gitignored). Adopt
   `tmp/merge-stack-<slug>.md` if a previous run left that name.
2. **`/merge-pr-stack`** — the merge wave only: re-sweep comments that arrived during CI, wait for
   `mergeStateStatus` `CLEAN`, `#skipreview`, `merge-async`, restack repair, then the TODO
   reckoning. It refuses to start if `/fix-pr-stack` has not finished.

**Sweep the open review threads across the whole stack first** (`/fix-pr-stack` Wave 1), before any
PR merges. Reviewers comment on whichever PR's diff showed them the code, so a thread raised on PR X
often has to be fixed in a **different** PR — the one that owns that symbol, by the same ownership
rule that governed planning. The direction is asymmetric and only one case is recoverable later:

| Comment left on | Fix belongs to         | Consequence                                                                      |
| --------------- | ---------------------- | -------------------------------------------------------------------------------- |
| PR X            | a **successor** of X   | fine — X merges, the fix rides in the later PR                                   |
| PR X            | a **predecessor** of X | **blocking** — that PR merges first, so the fix must land in it _before_ it does |

A merged PR's threads are archived in practice, so a defect raised there and not triaged is lost.
Validate each **thread** against the code **at HEAD**, never against the diff hunk quoted in it —
every `/pr-stack-rebase` moves lines under comments — and against the **latest substantive human
ask**, including replies to bots and human reactions (the same rule `/fix-pr` uses). Signal each
verdict on the comment itself (👍 actionable, 🚀 fix pushed). A claim that does not hold gets an
**evidence reply and no reaction**: there is no negative reaction in this protocol, because a
thumbs-down leaves the reviewer a verdict with nothing to check, and the author of the code is the
last person who should be closing an argument without showing their work. Those replies are posted
without an approval gate, behind the agent prefix (`.agents/skills/pr/references/agent-comments.md` § _Comments posted on the
user's behalf_), and reported back to the user afterwards.

**Wait for CI and the review bot on the pre-rebase SHA first** (`/fix-pr-stack` Wave 0). Rebasing
before those runs finish drops or outdateds comments that have not been posted yet, and hides
whether a failure already belonged to this SHA.

**Then apply the fixes in their own bottom-up pass, before any merge, gated locally only** —
lint/type-check/package tests per layer, push, next layer, **without waiting for CI after the push**
(`/fix-pr-stack` Wave 2). Each push starts that PR's CI in the background, so `/merge-pr-stack`
consumes runs that are already warm; each layer rebases onto its just-pushed parent first, with the
recorded-tip `--onto` mechanics from `/pr-stack-rebase` cascade mode.

Then `/merge-pr-stack`: bottom-up, one PR at a time — never start the next before the current one
reports `merged`:

1. `gh stack view` — confirm the order and that the bottom PR's base is the trunk. Re-sweep this
   PR's threads (reviewers comment while CI runs) and apply any comment fixes the plan still
   assigns to this PR, including ones raised on another PR's thread.
2. Clear the review gate on the tip. Where the review bot supports it, that is `gh pr comment <N> --body '#skipreview'`; poll
   `reviewDecision` until `APPROVED`.
3. Wait for CI. **Poll `mergeStateStatus` until `CLEAN`, not a count of pending checks** — a check is
   registered on the rollup a moment _after_ a push, so "zero pending" is true before CI has started.
   That false positive is worst right after a force-push, which is exactly when a stack is being
   repaired.
4. Merge with `merge-async` (golden rule 3), passing `commit_title` **explicitly**. The repo's
   `squash_merge_commit_title` is typically `COMMIT_OR_PR_TITLE`, which uses the _commit_ subject when
   a PR has exactly one commit — so a one-commit PR silently lands under a commit message instead of
   the title the stack was careful about. See `references/pr-titles.md` § _PR titles_.
5. Verify the restack: the successor should now be `base=<trunk>`, `MERGEABLE`, and show **only its
   own file count**. If it does not, repair it (below).
6. Repeat from 2 with the new tip.

A red check is work, not a stop: pull the failure (`get_failures_from_log`), fix it **in the PR that
broke it**, push, wait again. Never force-merge past it and never patch it in a successor.

**`/merge-pr-stack` does not pause for the user while CI runs.** `#skipreview` registering, a
`merge-async` `pending`, GitHub restacking, and `mergeStateStatus` still `BLOCKED` are the command's
job — stay in the loop until the requested PRs report `MERGED`. Yield only for a human decision
(first-merge confirmation, unstack consent, an unresolvable conflict, a product/scope choice). See
`references/merge-stack.md` § _Stay until merged_. `/fix-pr-stack` is the opposite after a push: it never
waits on the new SHA's CI.

#### Repairing a failed restack

```bash
# The successor may NOT descend from the predecessor's final tip — its implementer
# may have rebased or amended after it was cut. Find the real fork point: the
# parent of the successor's first OWN commit. Do not assume.
git log --oneline origin/<trunk>..origin/<succ>     # where its own work starts
git log --format='%h parent=%p' -1 <first-own-commit>

git checkout -B <succ> origin/<succ>
git rebase --onto origin/<trunk> <that-parent> <succ>
# resolve, then
git push --force-with-lease origin <succ>
```

`--onto` is **required**. A plain `git rebase <trunk>` replays the predecessors' commits too, because
a squash merge lands their content under a commit unrelated to theirs.

When a conflict is two branches bumping the same literal — a count, an enumeration — **neither side is
right**. Compute the value from the source of truth, and ask whether an assertion that merely
restates its own computed input is worth keeping at all.

Docs are **not** wrapped here — each PR's changeset and PRD were already wrapped when that PR was set
ready for review, bottom-up. By the time a PR merges its docs have left `1-WIP` already.

Between steps, re-read `gh stack view`. If it disagrees with a changeset's `## Stack Context`, **the
stack object is right** and the changeset needs updating.

### Unregistered stack — manual fallback

Only when `gh stack` is unavailable or the stack was never registered. `/merge` keeps a branch current
with its **still-open** base mid-flight; `/repoint` **changes** the base to `master` (and restacks)
after the predecessor lands. Two consistent strategies:

- **Strategy A — retarget the whole stack to `master` up front.** Before merging anything, `/repoint`
  every PR except PR₁ onto `master`. Now each PR is independent, branch deletes can't cascade, and you
  merge bottom-up resolving conflicts per PR. This exists to defend against the base-deletion cascade;
  on a registered stack `gh stack sync` covers that, so prefer the path above.
- **Strategy B — just-in-time.** Merge PR₁ without deleting its branch, `/repoint` PR₂ onto master,
  verify PR₂ is open + mergeable, then delete PR₁'s branch and merge PR₂. More steps, easier to get
  wrong.

Per-PR, bottom-up: `/repoint` onto master (if not already) → `git merge origin/master` → resolve →
push → `gh pr merge <N> --squash --delete-branch` (safe only once no open PR still bases on it).

Wrapping is not part of this sequence: each PR's docs were wrapped when it was set ready for review.
