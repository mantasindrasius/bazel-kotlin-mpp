# Migration plans and migration tags

A **migration plan** is a stable document that names a target architecture for one product area
and the ordered steps toward it. Each plan has a **migration tag**, `#<name>`, which is the plan's
file name without `.md`. When an invocation carries the tag, every PR or stack that the planner
makes also moves the architecture one step nearer to the target. The step is proportional to the
size of the change.

Example: `/yolo-pr-stack #<plan-name> add a usage export` plans the export **and** a step of
[`docs/<area>/migrations/<plan-name>.md`](../../../../docs/<area>/migrations/<plan-name>.md).
`/yolo-pr-stack #<plan-name>` with no other work plans the next steps of the plan as the stack.

## Where a plan lives, and how a tag resolves

`docs/<area>/migrations/<name>.md`. The name starts with a short prefix of the area (`mh-` for
Model Hound), so two areas never use the same name.

```bash
ls docs/*/migrations/<name>.md 2>/dev/null     # exactly one hit → <name> is a migration tag
ls docs/*/migrations/*.md                      # every migration plan
```

A `#tag` in an invocation is one of three things: a **behaviour modifier** (the registry in
`.agents/skills/behaviour-modifiers/SKILL.md`), a **migration tag** (one hit above), or unknown.
For an unknown tag, do not guess: say in the summary that the tag was not applied.

**The plan's `**Status:**` decides what the tag does:**

| Status   | With the tag — in the invocation, or implicit (below)                    | Through a `02-PLANNING.md` that only names the plan |
| -------- | ------------------------------------------------------------------------ | --------------------------------------------------- |
| `Active` | advance                                                                  | hold                                                |
| `Paused` | hold only — take no step, and say in the summary that the plan is paused | hold                                                |
| `Done`   | not applied — say so in the summary                                      | not applied                                         |

**An implicit tag.** A package's `<package>/docs/02-PLANNING.md` section can make the tag implicit with this
line:

```markdown
**Tag:** implicit — every change to this package plans at the advance level
```

Then a planner whose scope includes that package plans as if the invocation carried the tag, and
records `advance` in the changeset. The developer opts out for one change only by saying so in the
invocation; record it as a `### Decisions` row. Why: a migration that advances only when someone
remembers the tag stalls, and the planner that touches the package is the one in reach of its steps.

```bash
grep -l -F '**Tag:** implicit' */*/docs/02-PLANNING.md     # the packages where the tag is implicit
```

```bash
grep -m1 '^\*\*Status:\*\*' docs/*/migrations/<name>.md     # Active | Paused | Done
```

A plan name is never the same as a modifier name or a bot control token.

A migration tag is **not** a behaviour modifier. A modifier changes **how** the agent works. A
migration tag changes **what the plan contains**. That is why the tag is recorded in the changeset
(below), and each later row reads it from there.

## Two levels — hold and advance

| Level       | When                                                                                                                                         | What the planner does                                                                                                                      |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| **Hold**    | no tag in the invocation, and an in-scope package's `<package>/docs/02-PLANNING.md` names the plan without making the tag implicit           | Read the plan's _Compliance_ section and plan nothing that moves against it. No step is required. The changeset header records `· hold`    |
| **Advance** | the invocation carries the tag, an in-scope `<package>/docs/02-PLANNING.md` makes it implicit, or, in a stack, the stack was planned with it | Hold, **and** take a step proportional to the change's budget (below), after the claim check (_Parallel work_). The wrap scores the result |

A package that is under a migration says so in its `<package>/docs/02-PLANNING.md`
(`.agents/skills/planning/references/dev-doc.md` § _Planning Instructions_). That is how the hold level reaches a planner that was
not given the tag.

## The changeset records the tag and the migration decisions

Every changeset created under a migration plan carries one header line after `Complexity`, and a
`## Migration` section after `## Technical Changes` — at **both** levels:

```markdown
**Migration**: `#<plan-name>` · advance · budget M · step D1.5
```

```markdown
## Migration

**Plan:** `docs/<area>/migrations/<plan-name>.md` · **Level:** advance · **Budget:** M (Complexity 3)

### Decisions

| #   | Decision                   | Chosen                                                                              | Alternatives, and why not                                                                                                               |
| --- | -------------------------- | ----------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| M1  | Step                       | D1.5 — move `jobs/job_cost.py` to Credits                                           | D2.5 (L) — above budget · S2 — smaller, but the change edits `usage/usage_rates.py`, which imports `jobs.job_cost`, so D1.5 is in reach |
| M2  | Where the step is done     | Restructure Prerequisite                                                            | a Green-row TODO — the move is a pure restructure, so it runs before green and keeps the feature diff clean                             |
| M3  | Where the new setting goes | `UsageConfig` (module A)                                                            | `config.py` — against C2                                                                                                                |
| M4  | Compliance                 | C1–C8: none planned against; one new edge, `usage → credits`, which the plan allows | —                                                                                                                                       |

### Score

(filled by `/pr-wrap` step 7.4)
```

**`### Decisions` holds every decision the plan took part in**, one row each, with the options that
were not chosen and why. A reviewer and the next planner read the migration reasoning here, not in
the planner's head. The rows that are always there:

| Row        | Level   | Contains                                                                                                                                                                                                                                       |
| ---------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Step       | advance | the step taken (a plan step id or a micro-step id), the budget that sized it, and each other step in reach with the reason it was not taken (above budget, a dependency not ✅, larger than the change itself) — or _no step_, with the reason |
| Where      | advance | the place in this changeset that does the step: a Green-row TODO (S), the Restructure Prerequisite (M, a pure restructure), a Green-row TODO (M, otherwise) or a stack node (L)                                                                |
| Compliance | both    | the _Compliance_ rules checked and the result, with each new cross-module edge the change plans and why the plan allows it                                                                                                                     |

Add a row for **each design choice the plan changed**: a setting placed in a module's config type
and not in `config.py`, a Brick instead of a mixin, a test at a module's interface instead of a
unit test. A planner that departs from the plan for a reason (a deadline, a blocked dependency)
records it here, as a row with the reason, and does not hide it. At the hold level the section is
short — usually only the Compliance row — but it is never left out.

A decision taken under `#yolo` that the developer could want to change is also a deferred answer
(`deferred-work/references/deferred-answer-record.md`); its row here names the record path.

`### Score` is empty until `/pr-wrap` step 7.4 writes the outcome and its evidence into it. The
wrap then carries the whole `## Migration` section into the package history entry
(`wrap-context-docs` step 7d), because the changeset is deleted.

**Changes during the work.** A row that `/green` or `/code-restructuring` must change (the step
turned out larger, a dependency broke) is edited in place with `— changed in <row>: <reason>`;
never silently.

Every later row reads the tag from the `**Migration**` header line — not from its own invocation. After the wrap deletes
the changeset, the PR body's `## Migration` section carries it. An orchestrator that briefs a
subagent puts it on its own line, under the modifiers line:

```
Migration: #<plan-name> (advance, budget M, step D1.5) — docs/<area>/migrations/<plan-name>.md
```

## Budget — the step is proportional to the change

The budget comes from what the planner is making. Use the changeset's `Complexity` score
(`pr-lifecycle/references/changeset.md` §1) for a single PR.

| What is planned                              | Budget | The step it may take                                                                                          |
| -------------------------------------------- | ------ | ------------------------------------------------------------------------------------------------------------- |
| A single PR, Complexity 1–2                  | **S**  | One micro-step from the plan's _Micro-steps_ list, only in files the PR already edits                         |
| A single PR, Complexity 3                    | **M**  | One plan step of size S or M, in a package and module the PR already touches                                  |
| A single PR, Complexity 4–5                  | **M**  | Same as above. An L step in reach is a reason to recommend a stack, not to grow the PR                        |
| A stack (`/plan-pr-stack`, `/yolo-pr-stack`) | **L**  | One plan step of any size as its own **migration node**, plus M steps inside the nodes that touch their files |
| A stack whose only work is the tag           | **XL** | The next open steps of the plan, in plan order, as the stack's nodes. The interview settles how many          |

Rules that keep the step proportional:

- **One step per budget.** S and M take one step. L takes one migration node. XL is sized in the
  interview.
- **A step never grows the change more than the change itself.** For S and M, when the step's
  diff would be larger than the rest of the PR, take a smaller step or none, and write why in
  `## Migration`.
- **A step that is above the budget is not taken** and is not a miss. List it under _Other steps in
  reach, above budget_.
- **Dependencies hold.** A step whose _Depends_ steps are not ✅ is not in reach.

## Choosing the step

First drop every step that another open PR claims (_Parallel work_, below). Then, in this order:

1. **Open missed steps.** A `Missed migration step` TODO of this tag in an in-scope package
   (`grep -rl -F '#<name>' */*/docs/todo/`) comes first, when its step fits the budget. It is the
   step a previous PR should have taken.
2. **The next open step that the change touches** — a step whose files or edges the change edits.
3. **The next open step in plan order** — only at budget L or XL.

At budget L, the migration node follows the ground-softening rules of a stack
(`.agents/skills/pr-stack/references/plan-pr-stack-kinds.md` § _A systemic restructure / ground-softening node_): it is its
own node, placed immediately before the first node that touches its files, with the kind that its
diff is (usually Refactor · preserves, preset **restructure**; a guard test or a new package is
Infra or mechanical Migration). It is proposed in the decomposition question, like any other node.

## Parallel work — check the claims, then claim the step

Several PRs and stacks advance the same plan at the same time, each planned by an agent that cannot
see the others' branches. The plan file shows a step ✅ only after its PR merges, so it cannot tell
a planner that a step is already in progress. The **PR body** is the channel: each PR that takes a
step **claims** it there, and each planner reads the open claims before it chooses a step.

**1. Check the claims — before choosing the step, at both budgets and in every planner.**

```bash
gh pr list --state open --search '"#<name>" in:body' --json number,title,headRefName,isDraft,updatedAt,body \
  --jq '.[] | {number, title, headRefName, isDraft, updatedAt, claim: (.body | capture("(?s)## Migration\\n(?<m>.*?)(\\n## |$)").m // "")}'
```

Read each open PR's `## Migration` section, and on a registered stack the section of each of its
PRs. For each claim, note the step id and the files and modules it moves. Then:

- **The first PR to claim a step holds it**, until its claim goes stale. A step that an open PR
  claims is not in reach. Record it in the Step row of `### Decisions` as _claimed by #N_. It is
  not a miss at the wrap.
- **A step whose files another claim moves is not in reach either**, even with a different id: two
  PRs that move the same file or cut the same edge conflict at merge. Name the overlap in the row.
- **A step that depends on a claimed step** waits for it (_Dependencies hold_), the same as a step
  whose dependency is not ✅.
- **A stale claim holds nothing.** A claim is stale when its PR has had no update for 7 days
  (`updatedAt`). Its step and its files are in reach again. When you take the step, record it in the
  Step row as _took over the stale claim of #N (no update since <date>)_, and comment on #N, after
  your own PR has the claim: `#<name> step <id> is now claimed by #<this PR> — this claim was stale
  (no update since <date>)`. The comment tells the owner, who rebases or drops the step when they
  return.
- **Your own change edits files that an open claim moves**, and you take no step there: plan
  nothing in those files that the claim's step will move, and name the claiming PR in the Compliance
  row, so that the two PRs do not conflict.

**2. Claim the step — as soon as the PR exists.** The PR body's `## Migration` section carries the
claim from the moment the PR opens until the wrap adds the score:

```markdown
## Migration

`#<plan-name>` · advance · budget M — **Claims** D1.5: moves `jobs/job_cost.py` → `credits/`
```

Name the step id and every file, directory or import edge the step moves; another planner uses that
list for the file-overlap check. A change with no step writes `**Claims** no step`. A hold-level
change claims nothing.

**Every PR under a migration plan ships with the `## Migration` section and its `#<name>`** — at
both levels, with a step or without one, and also when the PR's only migration act is editing the
plan file itself (a measure that moved, a map row corrected); such a PR names the correction in
the section. The `#<name>` text in the PR body is the back-trace index:
`gh pr list --state all --search '"#<name>" in:body'` is how the migration's history is
reconstructed, and a PR whose body lacks the section or the tag is invisible to it — its migration
effort cannot be traced. `/pr-wrap` step 7.4 adds or completes the section when a PR is missing
either.

- **A stack** (`/plan-pr-stack`, `/yolo-pr-stack`): each node's draft PR carries its claim in pass 1,
  when the PR opens. The migration node claims the plan step; a node with an M step claims that.
- **A single PR**: when the planner chooses a plan step (budget M, not a micro-step) and the branch
  has no PR yet, push the planning commit and open the draft PR (`/draft-pr`) at the end of
  planning, so that the claim is visible while the work runs. A micro-step claims in the PR body
  when the PR opens; it moves only files that the PR edits anyway.
- **When the claim changes** (`/green` takes a smaller step, the step is dropped), edit the PR body
  in the same push, as the `### Decisions` row records it.

**3. Check again at the wrap.** `/pr-wrap` step 7.4 runs the same query. When another open PR
claims the same step or moves the same files, the first claim (the PR opened first) keeps the step,
unless that claim is stale. The later PR halts the Wrap row ⛔ with the options: drop the step, rebase on the
other PR, or agree with its owner which PR keeps it.

## The wrap score

`/pr-wrap` scores every changeset that has a `**Migration**` line, at step 7.4. Read and run
`.agents/skills/planning/references/migration-plan-wrap.md` § _The wrap score_.

## Missed steps go to the sweep

A ⚠️ Missed outcome writes one `Missed migration step` TODO per missed step. Read and run
`.agents/skills/planning/references/migration-plan-wrap.md` § _Missed steps go to the sweep_.

## The plan document

A plan has these sections. The planner and the wrap read them by name.

| Section                                    | Contains                                                                                                                                                             |
| ------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Header                                     | `**Tag:**`, `**Area:**`, `**Status:**` (Active · Paused · Done), `**Started:**`, `**Packages:**`                                                                     |
| `## Architecture now`                      | The architecture today, measured, with a diagram that marks what blocks the target                                                                                   |
| `## Architecture after`                    | The end state, with a diagram, a now-versus-after comparison, and the principles a step must follow (a pointer to the skill that holds them, such as `deep-modules`) |
| `## Module map` (or the area's equivalent) | What exists today, measured, and where each part goes                                                                                                                |
| `## Compliance`                            | Numbered rules (`C1`, `C2`, …): what moves against the plan, and how to see it in a diff                                                                             |
| `## Micro-steps`                           | Numbered S-size steps (`S1`, …) that a small PR can take in files it already edits                                                                                   |
| `## Steps`                                 | Phases of numbered steps, each with _Size_, _Depends_ and _Status_ (⬜ ⏳ ✅, with the PR number)                                                                    |
| `## Measures`                              | The numbers that show progress, with today's values                                                                                                                  |
| `## Done when`                             | The exit condition                                                                                                                                                   |

## Lifecycle — written directly, never through a changeset

A plan is a standing record, like the deferred-work records: it describes work that is still open,
and it changes when that work changes.

- **Never in `1-WIP/`.** A plan is stable documentation from the start: no changeset creates,
  updates or finishes it, and no WIP document holds it.
- **Created** when the developer asks for a migration, in the same commit as a section in the
  `<package>/docs/02-PLANNING.md` of each package it covers, which names the plan, says how a planner
  applies it there, and says whether the tag is implicit (_An implicit tag_). Both are written directly — `check:pr-ready` exempts `<package>/docs/02-PLANNING.md`
  (`.agents/skills/planning/references/dev-doc.md` § _Planning Instructions_, _Who writes it_). Stable docs may link to the plan.
- **A step's status changes at the wrap of the PR that does the step** (`/pr-wrap` step 7.4):
  ✅ with the PR number when the wrap scores ⬆️ Advanced; ⏳ when the PR advanced the step but did
  not complete it — the status reaches master only with the merge, so while the PR is open the open
  PRs' `## Migration` claims are the only in-progress signal a planner reads (_Parallel work_).
  The plan's _Measures_ and corrections are written at the wrap too. The plan file is not edited
  for a PR anywhere before its wrap. No other edit is needed per PR; the score itself lives in the
  PR body.
- **Steps, compliance rules and measures** are updated at the wrap of the PR whose work showed a
  step is wrong, a measure moved or a module was found (step 7.4, _The wrap owns the plan-file
  updates_), or directly when the developer asks. Say so in the PR body's `## Migration` section.
  A plan that starts to cover a new package (a step created it) adds that package's
  `02-PLANNING.md` section in the same PR.
- **Done** when _Done when_ holds: `**Status:** Done`, and the same PR removes the plan's
  section from each package's `<package>/docs/02-PLANNING.md` (deleting a file left empty, and its link).
  The plan file is then deleted in a later PR; history stays in git.
