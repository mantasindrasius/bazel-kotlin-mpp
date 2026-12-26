# `/fix-pr-stack` — Wave 1 continued: assess, plan, gate

## 1c-bis. Assess the TODOs and code issues this stack added — then plan how to address them

Review comments are not the only outstanding thing a stack leaves behind. Every `/green` and
`/pr-wrap` in this stack that could not finish something wrote a `<package-dir>/docs/todo/` file,
and every `/analyze-code-issues` run wrote `<package-dir>/docs/code-issues/` files. Collect them
**now**, while every PR is still open — after a merge, "rescope that PR" is gone.

This is a **planning gate**, not a bookkeeping dump. The user decides how the stack will carry the
work: **rescope an existing open PR**, or **add one or more PRs at the tail**. Leaving a record as
debt is the opt-out, not the default.

Load the `deferred-work` skill (`.agents/skills/deferred-work/SKILL.md`) for the formats and the
legitimacy bar.

```bash
SLUG=<stack-slug>                     # from a changeset's ## Stack Context

TODOS='*/*/docs/todo/'
ISSUES='*/*/docs/code-issues/'

# Records this stack created or named — by slug and by each still-open PR number.
# PR numbers must not prefix-match: `#243` must not hit `#2435`. Bound the digits.
grep -rl -F "#$SLUG" $TODOS $ISSUES 2>/dev/null
gh stack view --json | jq -r '.branches[].pr // empty' | grep -xE '[0-9]+' | while read -r n; do
  grep -rlE "#${n}([^0-9]|$)" $TODOS $ISSUES 2>/dev/null
done | sort -u

grep -rL 'Status:\*\* Resolved' $TODOS 2>/dev/null
grep -rL 'Status:\*\* Resolved' $ISSUES 2>/dev/null
```

**Enumerate every open code issue, then scope** to the packages this stack touched. Never filter the
query to `Restructure: required`. Prefer records whose `**Source:**` names this stack slug or one of
its PR numbers — those are what _this stack added_. Open issues the stack only passed through still
get a row, labelled **pre-existing**, so the user can see them without mixing them into "we created
this debt".

**Unchecked boxes in each PR's own changeset** — a deferral with no TODO file is the finding. Branch
names and changeset paths are **data**: they come from GitHub and are chosen by contributors, so they
are passed as **quoted arguments**, never assembled into a command string.

- **`"$B"` (a quoted expansion) is what makes a hostile name harmless.** A shell does not re-scan the
  _result_ of a parameter expansion for command substitution.
- **`git check-ref-format` does NOT stop injection.** It accepts `$(…)`, `;` and backticks. Never
  `eval`, never `sh -c` with a ref interpolated. This command runs on a workstation holding a GitHub
  token.

Read each one's **when it becomes possible** line, which PR added it, and which open PR owns the
code it would touch. Classify:

| State                               | Meaning                                                                                                                       |
| ----------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **Unblocked by this stack**         | the _when it becomes possible_ condition is a PR in this stack — the merges are about to make it actionable, or it already is |
| **Belongs to an open PR's surface** | the work sits in symbols / files an existing node already owns (or should own)                                                |
| **Independent of existing nodes**   | no current node's owned surface covers it; it can land after the current tail                                                 |
| **Still blocked**                   | the blocker is external and outstanding — verify independently                                                                |
| **Unjustified**                     | planned scope deferred with no named blocker, no refuted alternatives, or **no recorded consent**                             |
| **Future enhancement**              | never in the stack's planned scope                                                                                            |

An **Unjustified** row is not something to disposition quietly. Report it with the changeset item it
belongs to and let the user decide whether it blocks the landing.

**Propose a shape, then ask.** Group the addressable rows (everything except verified-still-blocked
and genuine future-enhancement) into the fewest moves:

| Shape                      | When to recommend                                                                                                               | Constraint                                                                                                                                                                                                                      |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Rescope existing PR #N** | the work belongs on that node's surface; #N is still **open**                                                                   | ownership still holds — do not dump a predecessor's symbol into a successor, or the reverse. A wrapped PR can still be rescoped (the changeset is gone; the branch is not). A **merged** PR cannot.                             |
| **Add PR(s) at the tail**  | the work is independent of existing owned surfaces, or would bloat a reviewed PR's diff late, or several items share a new seam | **append only** — `/add-to-pr-stack`. Never insert in the middle. Group items that share a seam into **one** tail PR, not one PR per TODO. Several unrelated seams → several tail PRs, still one at a time on the growing tail. |
| **Leave as TODO**          | still blocked externally, or the user declines to take it in this stack                                                         | verify the blocker and date the check                                                                                                                                                                                           |

**`non-fluent-tests` records the stack's wraps filed** (legacy suites the nodes added fluent tests
to) are the Boy Scout backlog: recommend **one tail PR** — a Test-style migration node
(`.agents/skills/testing/references/fluent-style.md` § _2. The sweep_) — that takes them together, and
may rewrite any other test file the stack touched that shares builders or drivers with them.
`**Priority:** 1` records (oversized test files) lead that PR's scope and are never dropped from it. They
are attributed pre-existing, so they never block landing the nodes below; the tail PR is the
default, leaving them as records the opt-out.

A follow-up **off `master` after the stack lands** is the opt-out of keeping the work in this stack,
not the default. Prefer a tail PR while the stack is still open: it keeps merge order, base tracking,
and `/merge-pr-stack` in one object. Reach for a post-landing PR only when the user does not want
this stack to grow.

Do **not** start Wave 2 until the user has answered per group (not merely per file). Record the
answers in the plan's `Disposition (user)` column. Unanswered is not "leave as TODO".

## 1d. Write the plan — a living document in `tmp/`

```
tmp/pr-stack-<stack-slug>.md
```

`<stack-slug>` is the slug in each changeset's `## Stack Context` (`#py-analysis` → `py-analysis`).
If a previous run left `tmp/merge-stack-<slug>.md`, adopt it (rename or continue it) rather than
starting a second plan.

**Why `tmp/`.** `tmp/` is gitignored (`tmp/.keep` is tracked so the directory exists in every clone),
so the plan **cannot leak into any PR's diff**. The plan is scratch state for one fix + landing run.

**It is a working record, not a source of truth.** GitHub owns comment state and `gh stack view` owns
topology. When they disagree with the plan, they are right and the plan is stale — re-read and fix it.

Template:

```markdown
# PR-stack plan: <stack name> (`#<slug>`)

**Started**: YYYY-MM-DD HH:MM · **Driver**: /fix-pr-stack
**Sources of truth**: `gh stack view` (topology), GitHub threads (comment state).
This file is scratch state in a gitignored directory — never commit it, never let it into a diff.

## Merge order

| K   | PR    | Branch      | Pre-rebase SHA | CI / review bot                      | Blocking comments | Wave 2     |
| --- | ----- | ----------- | -------------- | ------------------------------------- | ----------------- | ---------- |
| 1   | #2203 | `pr-1-slug` | `abc1234`      | CI fail (ledgered) · review bot done | 1 open            | ⏳ pending |
| 2   | #2204 | `pr-2-slug` | `def5678`      | both pass                             | none              | ⏳ pending |

Status: ⏳ pending · 🔧 fixing · ✅ pushed · ⛔ blocked

## Comment ledger

| #   | Thread      | Left on | Fix belongs to | Verdict                  | Signal | Evidence                                        | Status          |
| --- | ----------- | ------- | -------------- | ------------------------ | ------ | ----------------------------------------------- | --------------- |
| 1   | [link](url) | #2204   | **#2203**      | Actionable — predecessor | 👍     | `scripts/lib/x.mjs:41` returns before the guard | ⛔ blocks #2203 |

## TODO / code-issue reckoning

Paths are repo-relative — each record lives in the docs of the package it describes.

| #   | Item                                                                  | Added by | State                      | Recommended shape      | Disposition (user)                              |
| --- | --------------------------------------------------------------------- | -------- | -------------------------- | ---------------------- | ----------------------------------------------- |
| 1   | `example/example-server/docs/todo/2026-09-02-analyzer-port-wiring.md` | #2204    | Belongs to #2206's surface | **rescope #2206**      | **rescope #2206 (Wave 2)**                      |
| 2   | `example/example-server/docs/code-issues/crap-asset-mapper.md`        | #2205    | Independent seam           | **tail PR** (with #3)  | **add `pr-7-asset-mapper` at tail**             |
| 3   | `example/example-server/docs/todo/2026-09-04-mapper-tests.md`         | #2205    | Independent seam           | **same tail PR as #2** | **add `pr-7-asset-mapper` at tail**             |
| 4   | `example/example-server/docs/todo/2026-09-04-scope-registration.md`   | #2206    | Still blocked              | leave as TODO          | **leave as TODO** — blocker verified 2026-09-12 |

Dispositions: `rescope PR #N (Wave 2)` · `add tail PR <branch>` · `leave as TODO` ·
`follow-up after landing` (opt-out) · `awaiting user decision`

## Tail PRs this run added

- … (`/add-to-pr-stack`, new K/N, draft URL) — or _none_

## Follow-ups after the stack lands

- … (only rows the user opted out of keeping in this stack)

## Progress log

- HH:MM Wave 0: waited CI and the review bot on #2203 (`abc1234`) — CI red (standards check), the review bot done
- HH:MM swept N threads across M PRs — A actionable, B already fixed, C not a defect, D declined
- HH:MM Wave 2: fixed #1 in #2203 (`<sha>`), 🚀 + replied on thread
```

## 1e. Gate on the plan, then proceed

- **Every blocking comment must be resolved before the PR it blocks is merged.** A `⛔` row against
  PR K is a stop for PR K, not for the whole stack — and it must be fixed in Wave 2, here, while
  that PR is still open.
- **Present the plan to the user when it contains any blocking row.** Not-a-defect and decline
  replies are already posted by this point and do not wait on the plan — but every one of them is a row in the
  plan the user reads.
- **The plan must name every PR whose approval Wave 2's force-pushes will dismiss** (read
  `reviewDecision` / review states per PR during the sweep). Approving the plan is the up-front
  consent `/pr-stack-rebase` requires before force-pushing a reviewed PR — Wave 2 never stops to
  ask per layer, so the disclosure has to happen here. `/merge-pr-stack` re-clears each final tip
  with `#skipreview`.
- If the comment sweep finds nothing actionable and Wave 0 found no check failures, say so
  explicitly. **Still run the TODO / code-issue gate** (§ _1c-bis. Assess the TODOs and code issues this stack added_) — an empty comment ledger is not an
  empty debt inventory. Skip Wave 2's _comment-fix_ step only when that gate also assigned no
  rescope work (still rebase layers that went stale, and still walk any new tail layers).

**Consult the user on the TODO / code-issue plan here — before any PR is rewritten, and before
`/merge-pr-stack` can land anything.** Present the table from `## TODO / code-issue reckoning` as
**groups** (rescope #N / new tail PR `<name>` / leave), not a flat file list, with a
recommendation per group and why.

| User chose                  | What this command does next                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| --------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Rescope PR #N**           | Record it. Wave 2 implements the items on #N. If that PR still has a changeset, add the items to `## Scope` / `## Prerequisites` (Outcome to be filled). If it is already wrapped, implement on the branch anyway and close or narrow the records in place; **re-read the PR title** — scope moved. Stay inside the ownership rule: a row whose code belongs to another open PR is re-routed, never implemented here.                                                                                                                                                                                      |
| **Add PR(s) at the tail**   | **Before Wave 2**, run `/add-to-pr-stack` once per agreed layer (group shared-seam items into one PR). Write a changeset that lists the chosen `<package-dir>/docs/todo/` and `code-issues/` files in `## Prerequisites`. Title it and **renumber K/N** on every open PR (`references/pr-titles.md` § _PR titles_). New PRs are **drafts**. Small work (fits a fix commit) is Wave 2's job on that new layer. Large work (needs its own red tests) is planned on that layer, and its changeset's `## Workflow` (the preset for its kind) carries the rest — say so, and do not pretend Wave 2 finished it. |
| **Leave as TODO**           | Verify the blocker, date the check, continue.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| **Follow-up after landing** | Record it in `## Follow-ups after the stack lands`. Do not add a tail PR.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |

A tail PR this command opens is **in the stack**. `/merge-pr-stack` will reach it. A draft or
unwrapped tail layer **stops the merge loop** at that PR — predecessors can still land. Report that
in the 1e gate so the user is not surprised.

If the new work is larger than a Wave 2 fix commit, **stop after opening the draft** and report
that the layer's own `## Workflow` rows must be done before `/merge-pr-stack` can include it.
Do not grow a reviewed PR's diff late to avoid adding a tail PR — that is the case tail PRs exist
for.

**Recommend, do not just enumerate.** Record every answer in `Disposition (user)` before Wave 2
starts. Wave 2 reads that column; an unanswered row is not resolved by guessing.

**Update the plan as the run proceeds.** It is what `/merge-pr-stack` and a resumed fix run read.
