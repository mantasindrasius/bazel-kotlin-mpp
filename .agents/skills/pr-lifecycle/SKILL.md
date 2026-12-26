---
name: pr-lifecycle
description: >-
  The lifecycle of a PR and its planning documents, for every kind of change: how the PRD and changeset start in `1-WIP/` (classification, place, discovery companion, header, the `[wf]` rows, the body each kind requires — templates in references/changeset.md, references/prd.md, references/restructure.md), how the work moves while the PR is a draft, and the draft → ready-for-review transition, whose mandatory step is wrapping the docs. Also the workflow contract every development command follows — one `- [wf <n>]` line per step so one grep gives the state; commands run only their own row, never name a successor, never stop for review, halt the row ⛔ when the developer is needed, and end with a summary — with the presets, the step contract, the halt rules, the post-wrap procedures that carry no row (checks and threads, approve, land), the runners (`/next`, `/yolo`) and the summary format. Use when starting, planning, resuming or wrapping a change, readying a PR, running any step command, or asking where a change stands or what runs next.
---

# PR lifecycle — from planning documents to a PR ready for review

A changeset carries what a command needs to make progress: its `[wf]` rows — the steps, **in
order** — and nested under each row the TODOs that step works through. No command decides what
runs after it. A command finds its own row, works through that row's TODOs, records the result in
the row, and ends the turn with a summary. Whoever advances the work — the
developer, `/next` or `/yolo` — reads the next row from the same place.

## Step contract

Every command a row names follows these steps. A command's own file links this
section and says only what is specific to it.

1. **Resolve the changeset.** Use the one named in the invocation, else the `docs/<area>/1-WIP/`
   changeset this branch added or modified versus its base. If more than one resolves, halt
   (§ _Halts_) and name the candidates.
   - **After the wrap.** The Wrap step deletes the changeset and copies its rows into the wrap
     commit message and the PR body. Those copies **are** the resolved changeset from then on: a
     branch with no `1-WIP/` changeset whose wrap commit (`git log --diff-filter=D`, step 8 of
     `/pr-wrap`) or PR body carries `[wf]` rows resolves to them, the PR body first. Wrap is the
     last row, so after it a runner reads them there to see that every row is done, and a re-run
     of a row (`/pr-wrap` after the developer added commits) reads and edits them there.
   - **No changeset at all** — no `1-WIP/` changeset and no carried rows. `/pr` also serves
     ad-hoc branches, where it opens the PR ready without a row and says so in the summary —
     unless the branch still adds a `1-WIP/` document, which halts it. Every other step command
     halts. (`/fix-pr` never has a row.)
2. **Grep the rows** (`references/workflow-rows.md` § _Workflow rows_). If the changeset has none — planned before this
   contract, or still carrying the old `| # | Step | Run with | Status | Result |` table — write the
   rows now from the preset for its `(Type, Behaviour)` pair, carrying over any statuses the old
   table had. Mark ✅ only the rows whose work the branch demonstrably holds — a red commit, green
   tests, an open PR — each with that evidence, and say in the turn summary that the rows were
   backfilled.
   - **Rows planned after Wrap, or a legacy changeset** (no `Behaviour`, no workflow table): read and run
     `references/legacy-changeset.md` § _Backfilling rows and converting legacy changesets_ first.
3. **Find this command's row.** It is eligible when every row above it is ✅ or ➖. When it is not
   eligible, do none of the command's work. End the turn with a summary naming the first row that
   is not done and its `Run with`. When the command owns several consecutive rows (`/plan-red`
   owns Plan and Red), it runs them in order, closing each before starting the next.
   - A ⛔ row is eligible again. The developer's answer arrives as this invocation's arguments or
     in the conversation. Record the answer in **Result** before acting on it.
   - A ✅ row may be run again (a second `/pr-wrap` after the developer added commits). If the re-run pushes
     commits, every ✅ row below it is reset to ⬜ and its TODOs unticked, because they described
     an older tip.
4. **Mark the row ⏳ and seed its TODOs** — the command's _Row TODOs_, under the planner's items,
   when the row does not carry them yet.
5. **Work through the open TODOs in order, ticking each `[x]` as it is done.** A row that is
   re-run — after a ⛔, or a run that ended mid-way — **resumes at its first open TODO**: ticked
   items are done and are not redone, unless the developer unticked them. Fill `## Prerequisites`
   Outcomes and `## Validation Results` as the work produces them; they are the TODOs' detail.
6. **Close the row.** ✅ only when no TODO under it is open, with today's date and one line of
   evidence; ⛔ with the reason and the options (its open TODOs stay open); or ➖ with why it does
   not apply. The changeset edit is committed with the step's own work. A step that commits nothing
   else commits the changeset alone. When a PR exists, sync its description (`references/lifecycle.md` § _PR description_).
7. **End the turn with the summary** (§ _Summary_).

## Halts — instead of asking

A step command never asks a question in the middle of its work and never waits for approval.
Something that needs the developer **halts the row**: write ⛔ with the reason and the options,
commit the changeset, and end the turn with the summary. The developer answers by invoking the
command again (or `/next`) with their decision.

| What used to happen mid-turn                                                                                                      | What happens now                                                                                                                                                                                                                 |
| --------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A review of the step's output — acceptance tests, changeset, applied cleanups, a file split, TODO dispositions                    | **Removed.** The step goes ahead and lists in the summary under **Decided without review** what the review would have shown                                                                                                      |
| A safety stop — broken build, an ancestor stub, nothing red, a leak or unplanned deletions, the same check red on a third push    | **⛔ halt**, with the evidence in **Result**                                                                                                                                                                                     |
| A deferral of planned scope                                                                                                       | **⛔ halt**. Planned scope is never deferred without the developer's word, and a halt is how that word is asked for. The options are _finish it_, _defer with blocker X_ (the TODO record then quotes the decision) or _re-plan_ |
| An action the repo reserves for the developer — a new dependency, deleting a file the plan did not name, retriggering CI, a merge | **⛔ halt** that names the action. An explicit invocation argument (`#automerge`) is the decision for the action it names                                                                                                        |
| Requirements interviews during planning, **before** the plan is written                                                           | **Kept.** Questions that gather input are not review gates                                                                                                                                                                       |

**Under `#yolo` nothing is asked at all.** A requirements interview, or a ⛔ whose options are all
actions the agent may take itself, becomes a **deferred answer**: recorded, relayed to a supervisor
when there is one, picked, built on and listed in the summary. A halt that asks for the developer's
word (a deferral of planned scope), a safety stop and a reserved action stay halts. The full table
is in `.agents/skills/behaviour-modifiers/references/yolo.md` § 1.

Unplanned follow-up work found along the way is not a halt: record it as a TODO
(`.agents/skills/deferred-work/SKILL.md`) and list it in the summary.

## Commands use procedures, never route

A command may use another command's procedure as one of its own steps — `/pr-wrap` runs the
`/validate-changes` analysis, and a stack branch runs `/pr-stack-rebase` before any work. That
call returns to the caller. What a command never does is decide what runs **after** it: no
"Next: run `/x`", no "go back to `/x`", no "do not run `/y` yet". It closes its row ✅ or ⛔ and
the rows carry on. Where a step finds that an earlier row's work is incomplete (validation
finds gaps against the plan), it halts its own row and names the earlier row in **Result**.

## Branches — read and run the one the work reaches

Each heading below names a branch of the lifecycle; the pointer under it holds the whole procedure.

## Start a changeset

Creating a changeset (classify, place, discovery companion, header, `## Workflow`, body, commit):
read and run `references/start-changeset.md` § _Start a changeset_. The sections themselves are
specified in `references/changeset.md`.

## Lifecycle — draft to ready for review

Wrapping a PR, going ready, or asking when the planning documents leave `1-WIP/`: read and run
`references/lifecycle.md` § _Lifecycle_.

## Workflow rows — one line per step, its TODOs nested under it

Reading, writing, ticking or seeding rows and TODOs, and the optional-step rule: read and run
`references/workflow-rows.md` § _Workflow rows_.

## PR description — the rows and TODOs kept in sync

Writing or syncing the PR body's `## Workflow` section: read and run `references/lifecycle.md`
§ _PR description_.

## Presets

Planning or adjusting the rows for a `(Type, Behaviour)` pair: read and run `references/presets.md`
§ _Presets_.

## Post-wrap — procedures, not rows

Anything that follows the Wrap row (checks and threads, Approve, Land): read and run
`references/runners.md` § _Post-wrap_.

## Runners

`/next` and `/yolo`: read and run `references/runners.md` § _Runners_ — `/next` follows
`references/runners.md` § _/next — run one row_, `/yolo` follows `references/yolo-runner.md` and
`references/yolo-approve-land.md`.

## Summary

Every step command ends its turn with this summary, and it replaces every review gate the step
used to have:

```markdown
## <command> — <changeset basename>

**Row <k> <step>**: ✅ <evidence> | ⛔ <reason>

### Done

- <what the step did, with commits and counts>

### Decided without review

- <each decision a review gate used to put to the developer: tests written, cleanups applied,
  files split, TODO dispositions, deferrals recorded>

### Deferred answers (only under #yolo)

| Record | Kind                | Question | Asker's pick | Supervisor                 | Decision |
| ------ | ------------------- | -------- | ------------ | -------------------------- | -------- |
| <path> | Product / Technical | …        | …            | — / Answered / Refined → … | …        |

### ⛔ Needs you (only when halted)

- <the decision, and the options a) … b) …>

### Next row

<k+1> <step> — `<Run with>` (or: every row is done — post-wrap, `/fix-pr`)
```

Failing tests and open items are marked ❌ / ⚠️ as everywhere else (the ALWAYS rules in `AGENTS.md`).
The heading names every modifier the step ran under (`## /green #yolo #composer — …`).
