# The living PR description

Part of the `pr-coordination` skill (`.agents/skills/pr-coordination/SKILL.md`). Every PR body
states its **purpose**, the **code it changes** and its **progress**, from the moment the PR exists
until it merges. Other agents plan against it (`.agents/skills/pr-coordination/references/concurrent-prs.md`
reads it), and a reviewer reads it before the diff — so a stale body is a wrong answer, not a cosmetic
lapse.

## The template

The sections, in this order. Blocks marked _(when …)_ appear only then; the rest are always there.

```markdown
## Stack | ## Streak            (when the PR is a stack or streak node — the existing block, first)

## Purpose

<Why this PR exists and what it delivers, in one to three sentences — the changeset's `## Summary`,
in the tense of the stage: "Plans …" / "Adds …, red tests committed" / "Adds …".>
<Planned against: the PRD / issue / plan-page item, when there is one.>

## Changes

<Planned scope while the PR holds only planning docs; the pushed diff from the first code commit on.>

| Package / area                       | What changes                                          |
| ------------------------------------ | ----------------------------------------------------- |
| `<group>/<package>`                  | <one line: new module, changed behaviour, deleted …>  |
| `<group>/api` (contract)             | <the `.proto` messages / services added or changed>  |
| root config                          | <workspace root files, `AGENTS.md` …>                  |

**Contracts:** <proto files and generated packages changed, or `none`> · **Files:** <n> changed,
+<a> −<d> at `<short-sha>`

## Progress

**Stage:** <planned | red | green | wrap | ready | fixing | landing> — <last row closed> · next:
<next row and its `Run with`> · updated YYYY-MM-DD at `<short-sha>`
**Concurrent PRs:** <none overlap | #n conflict-high → sequence after it; #m double-work → dropped
from scope> (the changeset's `## Concurrent PRs`)
**Lands:** <exactly one: `#automerge` (merge intent — `#automerge` / `merge-async` once green) | `ready` (no merge intent; stops at ready)>
<⛔ halted: reason — when a row is halted. ❌ / ⚠️ open items, never dropped.>

## Workflow                     (when the branch has a changeset — rows with their TODOs, verbatim)

## Verification | ## Decisions | ## Migration | ## Deferred answers   (as each stage adds them)

<attribution line, last>
```

The `## Workflow` section and everything below it follow their existing rules
(`.agents/skills/pr-lifecycle/references/lifecycle.md` § _PR description_,
`.agents/skills/pr/references/pr.md` § _Open ready_ step 3). An ad-hoc PR with no changeset has
`## Purpose`, `## Changes` and a one-line `## Progress`, and no `## Workflow`.

**Writing each section:**

- **Purpose** comes from the changeset's `## Summary` (and the PRD's goal). It changes only when the
  scope does — a dropped or added slice, a re-plan.
- **Changes** comes from the diff, never from memory:

  ```bash
  base=$(gh pr view --json baseRefName --jq .baseRefName)
  git fetch -q origin "$base"
  git diff --name-only "origin/$base...HEAD" \
    | awk -F/ 'NF>2{print $1"/"$2; next} {print "root: "$0}' | sort | uniq -c
  git diff --shortstat "origin/$base...HEAD"
  git diff --name-only "origin/$base...HEAD" | grep -E '\.proto$' || true
  ```

  One row per package (the counts tell where the weight is), one `root config` row for the root
  files, and the `**Contracts:**` line from the `.proto` list. While the PR holds only its planning
  docs, the rows are the changeset's `## Affected Packages` and `## Technical Changes` deltas,
  marked `(planned)`. On a stacked node the diff is against its predecessor, so it lists only its
  own files — the same check pass 1 runs.
- **Progress** comes from the `[wf]` rows: the first row that is not ✅ / ➖ is _next_, the last ✅
  is _last closed_. The **Concurrent PRs** line mirrors the changeset's section (after the wrap, the
  last check's result). The **Lands** line says whether the PR lands itself — write exactly one value, from the run's merge
  intent (`behaviour-modifiers` § _`#automerge` — merge intent_).

## How to update — replace the sections that moved

Read the body, replace whole sections — from a `## <name>` heading to the next `## ` heading or the
end — and write it back. Never append a second copy, never rewrite a section the stage did not
change (a human may have edited it).

```bash
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
N=$(gh pr view --json number --jq .number)
mkdir -p tmp
gh pr view "$N" --json body --jq .body > tmp/pr-body.md
# edit tmp/pr-body.md: replace ## Purpose / ## Changes / ## Progress / ## Workflow as the stage requires;
# a missing section is inserted in template order (after ## Stack / ## Streak, before ## Workflow)
gh api -X PATCH "repos/$repo/pulls/$N" -F body=@tmp/pr-body.md --jq .html_url
```

Use `gh api -X PATCH … -F body=@file`. `gh pr edit --body-file tmp/pr-body.md` does the same where it
works, but in some GitHub organizations `gh pr edit` fails with _"Projects (classic) is being deprecated"_
(`.agents/skills/pr-stack/references/pr-titles.md`). Pass the body from a file so newlines and
backticks survive. Then check it: `gh pr view "$N" --json body --jq .body | grep -c '^## Purpose$'`
is `1`.

## Who refreshes it, and what

Every stage that changes a PR refreshes its body **in the same turn**, after its push:

| Stage                                                                                             | Writes                                                                                                         |
| ------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Opening the PR — `/plan-pr-stack` pass 1 (4d), `/plan-pr-streak` one-off nodes, `/draft-pr`, `/add-to-pr-stack`, `/split-pr-to-stack` | the whole template: Purpose, Changes `(planned)`, Progress, Workflow                                           |
| A red commit — `/plan-red` Step 10, `/plan-pr-stack` Step 6g, `/red`, `/reproduce`               | Changes (the tests and stubs now in the diff), Progress, Workflow                                              |
| Any row closed — the step contract's step 6 (`/green`, `/code-restructuring`, every row command)  | Progress, Workflow; Changes when the step pushed code                                                          |
| `/fix-pr`, `/fix-pr-stack` — a pushed fix                                                         | Changes when files changed, Progress (`fixing` — checks and threads left)                                     |
| A rebase or restack — `/pr-stack-rebase`, `/merge`, `/repoint`, a renumber                        | Changes (the diff against the new base), Progress, and the `## Stack` / `## Streak` block when it moved        |
| The wrap — `/pr-wrap` step 8 and `/pr`'s _Open ready_                                             | the whole body rewritten final: Purpose and Changes as delivered, Progress `ready`                            |
| `/update-pr`                                                                                      | whichever of Purpose, Changes, Progress the push moved                                                         |
| `/yolo`, `/yolo-pr-stack`, `/yolo-pr-streak` — each stage                                         | the stage's own row above; the orchestrator checks after each stage that Progress names the row it just closed |
| Landing — Approve, `#skipreview`, merge                                                           | Progress (`landing`), only while the PR is open                                                                |

A stage that does not push and closes no row (a read-only check) leaves the body alone.
