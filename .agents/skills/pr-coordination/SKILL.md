---
name: pr-coordination
description: >-
  Working alongside the repository's OTHER open PRs, and keeping THIS PR's description true. Two
  procedures. (1) The CONCURRENT-PR CHECK every planning entry point runs before it decomposes the
  work — one `gh pr list` query, a file-list overlap against the planned scope (files, packages,
  proto contracts and generated code, root config), each overlapping PR classified as conflict risk,
  double-work risk or unrelated, the risky ones recorded in the changeset's `## Concurrent PRs`
  section with a mitigation (sequence after it, rebase plan, coordinate, drop duplicate scope),
  surfaced in the planning interview, and re-checked before pass 2 and before a red commit. (2) The
  LIVING PR DESCRIPTION — every PR body states its purpose, the code it changes (kept in sync with
  the diff) and its progress (the `[wf]` rows and state); the template, the section-replace update,
  and the stages that refresh it. Triggers: planning a change, `/plan-red`, `/plan-ft-dev`,
  `/plan-pr-stack`, `/plan-pr-streak`, the `planning` skill, other open PRs, conflicts, double work,
  overlapping PRs, `## Concurrent PRs`, writing or refreshing a PR body, `gh pr edit --body-file`.
---

# pr-coordination — other PRs, and this PR's description

> **Local skill.** Not part of a `qape-skills` pack: `qape-skills update` never touches this
> directory. The vendored skills and commands that point here carry a one-line local edit, listed in
> `.agents/profile/local-edits.md`.

Several agents and developers work in this repository at once. A plan that ignores the PRs already
open lands into a conflict, or builds what another PR is building. A PR whose description is stale
tells the next agent — who reads PR bodies to run that very check — the wrong thing. The two
procedures below are one loop: the overlap check reads other PRs' descriptions, so every PR keeps
its own description true.

## The concurrent-PR check — before the plan is decomposed

**Who runs it.** Every command that starts a changeset or a set of them. `/plan-red`, `/plan-ft-dev`
and every planner built on `.agents/skills/planning/references/planning-phase.md` run it as that file's **Step 2c**; `/plan-pr-stack`
and `/yolo-pr-stack` at the end of their Step 2 (`.agents/skills/pr-stack/references/plan-pr-stack-analysis.md` § _Step 2c_);
`/plan-pr-streak` and `/yolo-pr-streak` once for the whole streak through the same step; the
`planning` skill at its _Workflow_ step 1. Any other command that writes a new changeset
(`/add-to-pr-stack`, `/split-pr-to-stack`, `/requirements-change`, …) runs it at its own analysis
step. It runs after the code analysis has named the planned scope and **before** the decomposition
or the changeset is written.

**What it costs.** One `gh pr list` query and a `jq` file-list overlap. Only the PRs that overlap get
a second look (their title and body). A one-PR plan with no overlap records **one line** and asks
nothing.

**What it produces.** Each overlapping PR classified — **conflict risk**, **double-work risk** or
unrelated — and the risky ones in the changeset's `## Concurrent PRs` section, each with a
mitigation: _sequence after it_, _rebase plan_, _coordinate_, _drop duplicate scope_. The planning
interview presents them before the decomposition question.

**When it runs again.** Before pass 2 of `/plan-pr-stack` / `/plan-pr-streak`, and before a red
commit when the planning started in an earlier session — a red commit is when the branch first
claims code, so it is the last cheap moment to change course.

Read and run `references/concurrent-prs.md`.

## The living PR description — purpose, changes, progress

Every PR body, from the moment the PR exists until it merges, states three things, each in its own
section, near the top:

| Section        | States                                                                                                 | True when                                    |
| -------------- | ------------------------------------------------------------------------------------------------------ | -------------------------------------------- |
| `## Purpose`   | why the PR exists and what it delivers, in one to three sentences                                     | it matches the changeset's `## Summary`      |
| `## Changes`   | the packages, files and contracts it touches — planned scope while nothing is built, then the diff     | it matches `git diff --name-only <base>...HEAD` |
| `## Progress`  | the state in one line — stage, last row closed, next row, open risks — above the `## Workflow` rows    | it matches the changeset's `[wf]` rows       |

The `## Stack` / `## Streak` block, `## Workflow`, `## Verification`, `## Decisions`,
`## Migration`, `## Deferred answers` and the attribution line keep their existing homes and rules
(`.agents/skills/pr-lifecycle/references/lifecycle.md` § _PR description_, `.agents/skills/pr/references/pr.md` § _Open ready_).

**Every stage that changes a PR refreshes its body in the same turn** — opening it (pass 1, a draft,
a one-off node), a red commit, green, a fix, a rebase or restack, the wrap, `/update-pr`, and each
stage of `/yolo`, `/yolo-pr-stack`, `/yolo-pr-streak`. A refresh replaces only the sections that
moved and leaves the rest of the body alone.

Read and run `references/pr-body.md`.

## Related

- `.agents/skills/pr-lifecycle/SKILL.md` § _Step contract_ step 6 — the row-close sync this widens
- `.agents/skills/pr-lifecycle/references/changeset.md` § _2.6_ — the `## Concurrent PRs` section
- `.agents/skills/planning/references/migration-plan.md` § _Parallel work_ — migration-step claims, a
  narrower check of the same PR bodies
- `.agents/skills/pr-streak/SKILL.md` § _Membership_ — which PRs belong to this streak (excluded from
  the check)
