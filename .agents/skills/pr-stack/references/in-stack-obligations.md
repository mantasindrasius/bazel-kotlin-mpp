# In-stack obligations of every Workflow row

## In-stack obligations — what every `## Workflow` row owes the stack

Implementing a PR **inside a stack** is not the same as implementing a standalone branch, because
other people (and other worktrees) are building on top of what you push. The order of the rows is
the node's `[wf]` lines; extra obligations apply to every row's command on a stack branch:

0. **Rebase, then check ancestors, before writing code.** `/green` and `/green-attack` **always**
   run `/pr-stack-rebase` (this branch only) first, so this PR is fully in sync with the latest
   pushed predecessor. Then they **MUST** check that functionality this PR depends on from ancestor
   PRs is actually implemented (see the changeset's `Inherited Dependencies` table and
   **Greenable independently?**). If a required ancestor is still a stub, **halt the Green row ⛔**
   with the stub and the options (wait for the ancestor, a double at the seam, re-plan) —
   the `pr-lifecycle` skill § _Halts_. Do not implement the predecessor-owned symbol, and do not green against a lie.
   Independently greenable PRs (signature-only use, or a test double at the seam) pass this gate
   while the ancestor is still a stub. Follow `.agents/skills/tdd/references/green-stack-gate.md` § _Step 0_ (same gate in
   `/green-attack`).
1. **Push at the end of `/green`.** A stack branch's successors are cut from it, and reviewers read it
   as part of a registered stack. Work that only exists in one worktree is invisible to both. So when
   the green phase of a **stacked** PR finishes, `/green` commits and pushes that branch — it does not
   stop at "tests pass locally". (For a standalone branch `/green` still leaves committing to the
   user; this obligation is stack-specific.)
2. **Validate implementation against the plan before wrapping.** Each stacked PR was planned with its
   own changeset + owned API surface + `Inherited Dependencies` declaration, plus a PRD where its
   kind warranted one. `/validate-changes`
   is the checkpoint that the branch matches _that_ plan — and, just as important, that it has not
   quietly grown into a **predecessor's or successor's** territory.
3. **Rebase before any code diff.** `/validate-changes` and `/pr-wrap` **always** run
   `/pr-stack-rebase` (this branch only) before they execute a code diff. A ⚠-free `gh stack view` is
   not a skip: leaked ancestor commits can still sit in `HEAD` relative to a stale merge-base, and
   treating that as this PR's work — or deleting the "extra" files to shrink the diff — is how
   predecessor code gets destroyed. If the branch already contains the latest base tip and
   `origin/<base>..HEAD` is this PR's commits only, the rebase is verify-and-publish (no rewrite; the branch is pushed if the remote lacks this
   state — the rebased state is on the remote before the command's own work starts).
   **No `git diff` until that leak check passes.** Unplanned deletions of predecessor-owned files or
   inherited stubs are defects, same as implementing an inherited symbol.

What each row's command does first on a stack branch:

```
/green            → ALWAYS /pr-stack-rebase first; ancestor-functionality gate (⛔ halt
                    if a required ancestor is still a stub); then implement, commit, push
/validate-changes → (inside /pr-wrap) ALWAYS /pr-stack-rebase first; then implementation vs
                    plan; commit + push the updated status. Gaps against the plan halt the
                    Wrap row ⛔, naming the Green row in its Result
/pr-wrap          → ALWAYS /pr-stack-rebase first (again); then validate/refactor cycle,
                    docs, mark PR ready
```

`/validate-changes` in a stack checks, beyond its normal analysis:

- **Every changeset item, and every PRD acceptance criterion where the node has a PRD**, is
  implemented or explicitly deferred with a reason. A node whose kind warrants no PRD is checked
  against its changeset and its `## Verification` instead — an absent PRD is not a gap when
  `## Stack Context → Workflow` says the kind has none.
- **This node's `## Verification` has been executed and its result recorded.** For a
  behaviour-preserving node this is the check that matters most: there are no new acceptance criteria
  to tick, so the recorded baseline is the whole of the evidence.
- **The owned API surface is fully implemented** — no `TODO(pr-<this-k>)` stub bodies left behind.
  Stubs the _planning_ phase created for this PR are exactly the work `/green` was supposed to
  finish. A node that owns no new surface (a Refactor, a test rebalance) has no stubs to check; its
  equivalent is that every move in the changeset's layout landed (or its correction is recorded),
  the hand seams are edited, the baseline is green again, and the spent plan is deleted (`git ls-files '*/restructure/*/plan.jsonl'` prints nothing).
- **No inherited symbol was implemented here.** Cross-check the changeset's
  `Inherited Dependencies — do not implement here` table: each listed symbol must still be a
  predecessor-owned stub in this branch's diff. Implementing one is a defect, not a bonus — it
  guarantees a conflict with the PR that owns it.
- **No successor behaviour crept in**, and no test asserts something a successor will implement.
- **The diff contains only this PR's files** (`gh pr view <N> --json changedFiles`), against the right
  base, **after** `/pr-stack-rebase` has made `origin/<base>..HEAD` this PR's commits only. Do not
  execute that diff until the rebase/leak gate passes.
- **No unplanned deletions.** Predecessor-owned files and inherited stubs still exist at `HEAD`.
  Extra files in the diff are leaked ancestor work — rebase, never `git rm` them to "clean" the PR.

Because the branch is pushed, the state a reviewer or a successor sees is always the state
`/validate-changes` reported on — that is why it commits and pushes before its row closes.
