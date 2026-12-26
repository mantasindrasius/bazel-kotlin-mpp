# `/plan-pr-stack` — pass 2: rebase, route by kind, commit 2

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

## Pass 2 — red every PR, bottom-up (commit 2 of each)

### Step 6: For each PR in order (PR₁ → PRₙ) — rebase, then the red step **its kind** calls for

Each PR gets exactly one commit here, and **what that commit contains is decided by the node's
kind**, not by this command: for a Feature node it is the `/plan-red` red step (Steps 7–9); for the
other kinds it is the pass-2 column of the matrix in `references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_, produced by
the command that owns that kind. **Step 6c-route is the switch** — read the node's kind off its
changeset header `**Type**` and follow the branch it names.

The **order** is not optional whatever the kinds are: PRₖ's stubs and tests compile against PRₖ₋₁'s
stubs, which only exist on PRₖ₋₁ after **its** pass-2 commit. So each layer first rebases onto the
predecessor's new tip, then does its own red work on top. Every commit here makes the layers above
`⚠`; the loop clears each of them when it reaches it, and Step 8 proves nothing was missed.

What is common to every kind, and where the shared steps live:

| Every node, every kind                                                                        | Step     |
| --------------------------------------------------------------------------------------------- | -------- |
| check the branch out here, unpinned                                                           | 6a       |
| `/pr-stack-rebase` single mode, before writing anything                                       | 6b       |
| build + recorded baseline                                                                     | 6c       |
| **route by kind** to the red step that node needs                                             | 6c-route |
| **verify the guardrail** and record it for the summary                                        | 6e       |
| one commit, changeset check-offs, `## Workflow` rows closed, own PR URL, push, PATCH the body | 6g       |

Everything between 6c-route and 6e is kind-specific, and lives in `references/plan-pr-stack-red-steps.md` — 6c-bis … 6c-quinquies for the non-feature
kinds, 6d and 6f for the ones that own a new surface. 6e's _subject_ changes with the kind; the
verification itself never does.

#### 6a — Check the branch out here

The branch exists locally from pass 1. Nothing may pin it
elsewhere:

```bash
git worktree list | grep -q "\[pr-<k>-<slug>\]" && echo PINNED   # must print nothing
git checkout pr-<k>-<slug>
git status --porcelain | grep -v '^?? '                            # must be empty
```

If it is pinned, **halt** this node's guardrail row ⛔, naming the worktree to free — `/green` on this
stack has started too early. Do not `git worktree add` a second copy and do not rebase from the other worktree.

#### 6b — `/pr-stack-rebase`, single mode, this branch only

Run it exactly as the hard-gate callers
do, and read the result:

- **PR₁** rebases onto `origin/$TRUNK`. Usually _already current, leak-free, no rewrite_; if trunk
  moved since pass 1 it is rebased and pushed with `--force-with-lease`, which is fine.
- **PRₖ (k > 1)** rebases onto `pr-<k-1>-<slug>`, which just received its second commit, so it is
  **expected to be STALE**. The rebase replays this PR's single planning commit on top of the
  predecessor's plan + red commits and force-pushes with lease. Afterwards:
  ```bash
  git log --oneline origin/pr-<k-1>-<slug>..HEAD    # exactly ONE commit — this PR's planning commit
  ```
  Anything else is a leak; fix it per `/pr-stack-rebase` before continuing. The predecessor's
  stubs are now in this working tree, which is what 6d and 6f compile against.

#### 6c — Verify build and baseline, MANDATORY

Follow `/plan-red` Step 7. For each package this PR
touches:

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)
# baseline: the tests of the files this PR will change and the suites its tests land in —
# not the package's whole suite (.agents/skills/testing/references/test-scope.md § Baselines)
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)   # or the runner's equivalent
```

The branch carries only planning docs plus inherited stubs, so the build **must** pass. If it does
not, **stop** and report the exact failing command per `/plan-red` Step 7 — do not proceed to write
tests on a broken baseline, and do not "fix" a predecessor's stub from here. Record pre-existing
test failures so `/green` does not mistake them for this PR's red tests.

This is the PR's first build of its targets, so record the debug sizes of their binaries here too, as _Before_ in the
changeset's `## Binary size` (`/plan-red` Step 7c; `.agents/skills/pr-lifecycle/references/changeset.md` § _7.7. Binary size_). (Local edit — binary size: `.agents/profile/local-edits.md`.)

#### 6c-route — Route by this node's kind

Read the kind from `## Stack Context → Workflow`, falling back to
the header's `(Type, Behaviour)` pair. Read the **pair**, never `Type` alone: `Type: Migration` is
a contract change when `Behaviour: changes` and a mechanical migration when it `preserves`, and the
two get opposite red steps. If that node carries a **`Workflow override`** (the developer chose
something other than its kind's default — see _The matrix is the default routing, not a gate_),
**the override is the route**; the kind's default row is not. An override recorded only as prose in
`## Decisions & Trade-offs` is one this step will drive straight past — if that is all there is, fix
the Stack Context before routing.

Every branch (in `references/plan-pr-stack-red-steps.md`) ends at **6e** (the guardrail verified) and **6g** (the single commit). Do not run a
kind's steps from memory — follow the command that owns it.

| This node's kind                                                                     | Its red step                                                                                                                                                                                                            | Skip                                          |
| ------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| **Feature**                                                                          | 6d → 6e → 6f, as written in `references/plan-pr-stack-red-steps.md` (`/plan-red` Steps 7–9)                                                                                                                             | —                                             |
| **Bug fix**                                                                          | **6c-ter**, first branch (`/reproduce`)                                                                                                                                                                                 | 6d unless the fix needs a stub this node owns |
| **Contract change** (`Type: Migration` · `Behaviour: changes`, deprecation, removal) | **6c-ter**, second branch, then 6f for the new contract                                                                                                                                                                 | —                                             |
| **Refactor / restructure**                                                           | **6c-bis** in `references/plan-pr-stack-red-steps.md` (`/code-restructuring` Steps 1–4)                                                                                                                                 | 6d, 6f                                        |
| **Mechanical migration** (`Type: Migration` · `Behaviour: preserves`)                | **6c-quater** in `references/plan-pr-stack-red-steps.md`                                                                                                                                                                | 6d unless it owns a new adapter surface       |
| **Infra / toolchain**                                                                | **6c-quater** in `references/plan-pr-stack-red-steps.md`                                                                                                                                                                | 6d, and 6f where no test can reach the change |
| **Test rebalance**                                                                   | **6c-quinquies** in `references/plan-pr-stack-red-steps.md` (`/plan-test-rebalance`)                                                                                                                                    | 6d                                            |
| **Test-style migration** (`Type: Test Style` · `Behaviour: preserves`)               | **6c-quater** in `references/plan-pr-stack-red-steps.md` — the baseline is each suite's V2 before-state (titles, count, coverage, fluent score with per-test rows; `.agents/skills/testing/references/fluent-style.md`) | 6d, 6f                                        |

**Whatever the route, this node's commit must contain the guardrail its `## Verification` section
promised**, and 6e presents exactly that. A pass-2 commit that contains a plan but not the baseline
it claims, or a stub but not the reproduction that justifies it, is a node that will reach `/green`
with nothing to check it.

### Step 6g: Commit 2 — the red step — and push

- Close this node's planning rows in its `## Workflow` (`references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_, _Which rows the two planning
  commits close_): back-fill commit 1's SHA into the Plan row, close the guardrail row ✅ with
  today's date and its evidence (`14 failing — commit 2`, `baseline 84/84 — commit 2`). Every row
  below stays ⬜ — it is not this command's.
- Update this PR's changeset: the TODO check-offs from 6e/6f, the PR number and URL noted in 4d into
  `## Stack Context` (replacing `#pending`), and any `Greenable independently?` **and `### Green
  wave`** refinement from 6f. The wave rows need **no renumbering**: they were written in node
  numbers, which have not changed. The `#pending` being replaced here is this PR's **own** GitHub
  identity, not a sibling reference. **Also replace `## Stack Context → Epic`'s `#pending`** with
  the epic URL Step 5's 3b stamped into the PR body — the second and last `#pending` in the
  changeset; leaving it makes the changeset incomplete. Own files only — never a predecessor's changeset or PRD.
- **Update this PR's description to match**, in this same step, with the `gh api -X PATCH` from 4d:
  the `## Stack` block's wave line, `Concurrent with:`, `Blocks:` — and the `Verification:` line if
  6c-route's work changed the rung (a V2 node that found a baseline gap and wrote a test for it is
  now V1 for that part, and the changeset says so). The description is not a
  committed file, so it does not affect the two-commit shape — but it is what an implementer reads
  first, and a stale "startable now" on GitHub sends somebody into a PR that cannot go green.
- Commit this node's red step — stubs and tests, or the plan and baseline, or the recorded command,
  whatever 6c-route produced — plus these doc updates as **one commit**, the PR's second. Never amend commit 1.
  If something must change after this commit is pushed, add a third commit — never amend, never
  `--no-verify`.
- Push **this branch only** — a plain push; the rebase in 6b already force-pushed with lease:
  ```bash
  git push origin HEAD
  ```
  Do **not** re-run `gh stack submit` — the PR exists and submit is stack-wide.
- Verify the two-commit shape and the diff scope:
  ```bash
  git log --oneline origin/<base>..HEAD                         # exactly TWO commits: plan, red
  gh pr view --json number,isDraft,baseRefName,changedFiles \
    --jq '"#\(.number) draft=\(.isDraft) base=\(.baseRefName) files=\(.changedFiles)"'
  ```
  Still `draft=true`, still based on its predecessor, and `changedFiles` covers only this PR's docs,
  stubs and tests. An inherited stub or a predecessor's doc in that list means 6b did not finish
  cleanly — go back to it before moving up.
- Move to PRₖ₊₁. Its `gh stack view` row is now `⚠` — expected; its own 6b clears it.
