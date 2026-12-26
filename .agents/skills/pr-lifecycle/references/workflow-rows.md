## Workflow rows — one line per step, its TODOs nested under it

Each step is one `[wf]` line, and every checkbox the step has to get through is nested under it.
The rows **and** their TODOs are the changeset's whole progress record — no other section carries a
checkbox — so the state is one grep away and a row resumes where it stopped:

```markdown
- [wf 1] ✅ 2026-10-22 `/plan-red` Plan — PRD, changeset, initial discovery · PRD + this file
- [wf 2] ✅ 2026-10-22 `/plan-red` Red — acceptance and failing lower-tier tests · 14 red @ `abc1234`
- [wf 3] ⏳ `/green` Green — implement until every red test passes ·
  - [x] Parser handles chunked PDFs
  - [ ] Saga emits `REQUEST_TOKEN_ASSEMBLY` once per asset
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `docs/example/…/feature.md` — API table updated
```

``- [wf <n>] <status> `<Run with>` <Step> · <Result>`` — the number orders the rows, the status is
one of the five below, the backticked command (with any tags, `` `/green #composer` ``) runs it,
and after `·` comes one line of evidence. Under it, `  - [ ] …` / `  - [x] …` (two spaces): only
open and done, because the PR description renders them as GitHub task items. The rows sit together
under `## Workflow`, directly after the header metadata.

**The rows end at Wrap.** What follows the wrap — opening the PR, checks and threads, `/yolo`'s
approval and landing — is a procedure, never a row, and carries no TODO (`.agents/skills/pr-lifecycle/SKILL.md` § _Post-wrap_).

```bash
grep -E '^(- \[wf |  - \[[ x]\] )' "$cs"                     # every row and TODO, in order
grep -m1 -E '^- \[wf [0-9]+\] (⬜|⏳|⛔)' "$cs"                 # the next row to run
awk -v r='[wf 4]' 'index($0,"- "r)==1{on=1;next} /^- \[wf /{on=0} on&&/^  - \[ \] /' "$cs"   # row 4's open TODOs
grep -rE '^- \[wf [0-9]+\] (⏳|⛔)' docs/*/1-WIP/              # every in-flight change
gh pr view "$N" --json body -q .body | grep -E '^(- \[wf |  - \[[ x]\] )'   # after the wrap
```

**Where the TODOs come from.** The planner writes the plan-derived ones under the row that does
them — implementation milestones under Green, the wrap-time obligations (the old Final Checklist,
always including _Verification executed — result recorded_) under Wrap. A command whose own
procedure has several steps **seeds** its checklist (its file's _Row TODOs_) under its row when the
row starts, after the planner's items, and ticks each as it completes it.

**Optional steps are planned, not assumed.** Where a command's _Row TODOs_ mark steps optional
(`/pr-wrap`'s test-quality, production-readiness, clean-code and code-issue passes), the planner
writes the ones this change needs under the row — plainly when it must run, or marked
`(optional)` with the condition when the command should decide from what it finds; a small UI fix
plans none. One step is never `(optional)` and never added by the command: `/pr-wrap`'s _Full
coverage and missing-tests analysis_ — a whole-suite run, planned only for a PR that adds a
significant surface of new behaviour (`references/changeset-wrap.md` §17). The command seeds only its always-run steps, skips optional ones nobody planned, runs
or skips each `(optional)` one (a skip is ticked `— skipped: <reason>`, so the row can still close),
and may **add** one as a new TODO when the change's scope grew during the run. Every skip and
addition goes under **Decided without review** with the reason. It never drops a planned TODO.

| Status      | Meaning                                                                                                           |
| ----------- | ----------------------------------------------------------------------------------------------------------------- |
| ⬜          | pending                                                                                                           |
| ⏳          | in progress — a command is running this row, or a run ended with TODOs still open                                 |
| ✅ `<date>` | done: every TODO under it is `[x]`; the Result says what it produced (commit SHA, counts, PR number)              |
| ⛔          | halted — the Result says why and lists the developer's options (`.agents/skills/pr-lifecycle/SKILL.md` § _Halts_) |
| ➖          | does not apply to this change; the Result says why                                                                |

- **The Result** is one line of evidence, never a narrative and never a step pointer — the TODOs
  say where the row stands. Detail belongs in the section the step owns (`## Validation Results`,
  `## Prerequisites` Outcomes, `## Verification`).
- **The rows and TODOs are the developer's to change.** Adding, removing, reordering or renumbering
  a row, swapping its command (`/green` → `/green-100`), or adding, removing or unticking a TODO is
  an edit to the changeset, and commands follow it as written. A command edits only its own row and
  its TODOs, except the resets in step 3.
- The command names an existing command or skill, and its tags are read as if they were in the
  invocation. What each tag means is defined once, in the `behaviour-modifiers` skill
  (`.agents/skills/behaviour-modifiers/SKILL.md`).
