---
name: planning
description: Plan product and technical work before implementation by creating or updating PRDs, changesets, and formal planning docs. Use when the user wants feature planning, a requirements change documented, or planning material turned into formal context docs. Use `tdd` instead when the request is specifically for a one-shot TDD delivery plan.
---

# Planning

Create the planning artifacts before coding begins.

## Workflow

1. Clarify the request.
   Ask only the minimum concrete questions needed to understand scope, affected areas, constraints, and whether this is new work or a change.
   Then decide the shape: **one PR is a perfectly good outcome and the default**. Plan a stack
   (`/plan-pr-stack`) or a streak (`/plan-pr-streak`) only when the work genuinely needs several PRs,
   and name the reason; never split because a stack looks more organised. The criteria for one PR vs
   a stack vs a streak: `.agents/skills/pr-streak/SKILL.md` § _One PR, a stack, or a streak — plan the fewest PRs that do the job_. (Local edit — PR streaks: `.agents/profile/local-edits.md`.)
   Before decomposing, check the open PRs: the concurrent-PR check (`.agents/skills/pr-coordination/references/concurrent-prs.md`) lists the risky ones
   — conflict or double work — into the changeset's `## Concurrent PRs`, and the double-work ones are
   asked here. (Local edit — concurrent PRs and living PR descriptions: `.agents/profile/local-edits.md`.)
   Measure the targets the work adds code to: one it would take over 10,000 production lines is split
   first (ground-softening), and the changeset's `## Target size` says so
   (`.agents/skills/pr-lifecycle/references/changeset.md` § _7.5. Target size_). (Local edit — size of a target: `.agents/profile/local-edits.md`.)
   Find the edges that are not flat in the code the work changes: each is cut first (ground-softening), or, when the cut
   needs what the work brings, planned as a sweep node right after it, and the changeset's `## Edges that are not flat` says which
   (`.agents/skills/pr-lifecycle/references/changeset.md` § _7.6. Edges that are not flat_). (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)

2. Create or update product documentation first.
   Use `docs/<area>/` and the current repo conventions for PRDs, features, and requirement changes.

3. Ask the user to switch to Plan mode if they want collaborative planning there.
   Do not assume you can switch modes yourself. If they stay in the current mode, continue planning in-thread.

4. Apply the package planning instructions.
   For each in-scope package, read `{group}/{package}/docs/02-PLANNING.md` when it exists and apply
   every instruction to the plan (`references/dev-doc.md` § _Planning Instructions_). No file → the
   package adds nothing to the shared flow.

5. Resolve the migration tags.
   A `#tag` in the invocation that names a file `docs/*/migrations/<name>.md` is a **migration tag**,
   not a behaviour modifier. An in-scope `<package>/docs/02-PLANNING.md` with `**Tag:** implicit` applies the
   tag as if the invocation carried it. Read that plan and plan at the **advance** level: the change
   also takes one step toward the plan's target, sized to the change's budget, recorded in the
   changeset's `**Migration**` line. Before choosing the step, read the open PRs' claims and skip each
   step, and each file, that another PR claims; then claim the step in this PR's body. With no tag, a
   plan that an in-scope `<package>/docs/02-PLANNING.md` only names applies at the **hold** level: plan nothing
   against its _Compliance_ rules. At both levels the
   changeset's `## Migration` section records every decision the plan took part in, with the options
   not chosen and why. Format, budget, step choice, the claims and the wrap score:
   `references/migration-plan.md`.

6. Cross-check the deferred-work records (planning-phase **Step 2b**) — **mandatory**.
   Scan `<package-dir>/docs/todo/` and every in-scope `<package-dir>/docs/code-issues/` for items sitting in this
   change's path, give each a verdict, and write them into the changeset's `## Prerequisites`. Where
   the fix is a restructure, that section carries a **Restructure Prerequisite** block `/green` executes
   before any implementation. Load the `deferred-work` skill
   (`.agents/skills/deferred-work/SKILL.md`); finding one of these during `/green` is too late.

7. Resolve the architecture diagram.
   For each in-scope package, check its own `AGENTS.md` and then its group-level `{group}/AGENTS.md`
   for a declared **architecture diagram** (`references/planning-phase.md` Step 2). If one exists and
   the change alters the architecture it depicts, the changeset's `## Technical Changes` carries an
   `### Architecture Diagram` block specifying the update (`.agents/skills/pr-lifecycle/references/changeset.md` §8). The
   diagram file itself is never edited during planning or development — `/wrap-context-docs` applies
   the update at wrap time.

8. Start the changeset per `.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_.
   Keep implementation tracking in the changeset workflow, and do not update
   `{common,common-testing,packages}/*/docs/` during planning. Close
   the planning row ✅ with its evidence; the planner sets the order, and no step command names what
   runs after it.

9. Write the execution checklist.
   Break the work into discrete TODOs covering acceptance tests, TDD execution, validation and
   documentation wrap-up — the detail of the `[wf]` rows. No TODO is a review gate: what a review
   would have shown is reported in each step's summary (`.agents/skills/pr-lifecycle/SKILL.md` § _Summary_).

## Use These Source Procedures

Each command is a list of pointers into one of these references; read and run the one the invocation names:

- `/plan-ft` — `.agents/skills/planning/references/plan-ft.md`
- `/plan-ft-dev` — `.agents/skills/planning/references/plan-ft-dev.md` (Step 6: `.agents/skills/planning/references/plan-ft-dev-testing-plan.md`)
- `/plan-red` — `.agents/skills/planning/references/plan-red.md`
- `/plan-tdd-migration` — `.agents/skills/planning/references/plan-tdd-migration.md`, then `.agents/skills/planning/references/migration-execution.md`
- `/plan-test-rebalance` — `.agents/skills/planning/references/plan-test-rebalance.md`
- `/plan-to-context` — `.agents/skills/planning/references/plan-to-context.md` (examples: `.agents/skills/planning/references/plan-to-context-distillation.md`)
- `/requirements-change` — `.agents/skills/planning/references/requirements-change.md`
- `/resume-plan-changeset` — `.agents/skills/planning/references/resume-plan-changeset.md`
- `.agents/commands/plan-pr-stack.md` (when the work spans a **stack of dependent PRs** planned ahead — alternative to `/plan-red`)
- `.agents/commands/plan-pr-streak.md` (when the work spans several PRs and **not all of them depend on each other** — a **PR streak**: one-off PRs plus one or more stacks, numbered `n1 … nN` across the whole effort, each stack lettered `a`, `b`, …; `.agents/skills/pr-streak/SKILL.md`. Local edit — PR streaks)
- `.agents/commands/analyze-code-issues.md` (when an in-scope package has no `<package-dir>/docs/code-issues/` record yet and the change lands in code the analyzers would have something to say about)

## References

Read these only when needed:

- `.agents/skills/pr-lifecycle/SKILL.md` — the `## Workflow` table, presets, step contract, halts, runners
- `references/feature-doc.md`
- `.agents/skills/pr-lifecycle/references/prd.md`
- `references/planning-phase.md`
- `.agents/skills/pr-lifecycle/references/changeset.md`
- `.agents/skills/pr-lifecycle/references/initial-discovery.md`
- `references/dev-doc.md`
- `references/migration-plan.md` — migration tags (`#<plan-name>`), the step budget and the claims; the wrap score: `references/migration-plan-wrap.md`
- `references/repo-structure.md`
- `../deferred-work/SKILL.md` — the TODO and code-issue records Step 2b reads

## Guardrails

- Prefer a single coherent plan over scattered notes.
- Prefer one PR. Split into a stack or a streak only for a reason `pr-streak` § _One PR, a stack, or a
  streak_ names, stated in the plan.
- Keep product intent and technical delta separate.
- Use `docs/<area>/1-WIP/` for in-progress technical docs.
- Persist every Explore / Discovery pass in `{changeset-slug}-initial-discovery.md`; wrap deletes it.
- Leave stable package docs for the wrap/finalization step (`<package-dir>/docs/code-issues/` is the exception —
  `/analyze-code-issues` writes it directly).
- The plan's scope is the deliverable. Never plan a gap in as a TODO; a TODO records something that
  turned out impossible, with a named blocker and the developer's consent — given as their answer to
  a ⛔ halt of the row (`.agents/skills/pr-lifecycle/SKILL.md` § _Halts_).
