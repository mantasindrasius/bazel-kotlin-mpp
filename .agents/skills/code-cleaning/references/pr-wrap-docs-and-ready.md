### 8. Update & Wrap Documentation

**This is the mandatory step of the draft → ready transition**
(`.agents/skills/pr-lifecycle/references/lifecycle.md` § _Lifecycle_): the PR goes up for review next, so its documents are wrapped now — never earlier,
never after merge. A PR meant to stay a draft does not run this row; the developer leaves it ⬜.
Reviewers then read the feature and dev docs the change produced, not a changeset describing a
delta.

Run the `/wrap-context-docs` procedure: transfer State B into the feature/dev docs, add the
changelog entry, delete the changeset/PRD from `1-WIP`, and delete `{slug}-initial-discovery.md`
(do not merge it into package docs). A ⛔ stop it reports (an Outcome still `(filled by /green)`, an
open TODO with no TODO file, an incomplete changeset) halts the Wrap row with its options.

**Capture what the PR body needs first.** The changeset's `## Summary` (what the branch delivers),
the verification that ran, the step 7.4 migration score (the PR body's `## Migration` section),
the changeset's `## Decisions & Trade-offs` and, under a migration plan, its `### Decisions` table
(together the body's `## Decisions`), on a stack node the `## Inherited
Dependencies` list (the `## Stack` block), and the step 7.6 table are read **before** the wrap
deletes the changeset — and its `## Plan Page Tracker`, when it has one, for step 9's ready publish.

**Carry the `[wf]` rows with their TODOs.** The wrap deletes the changeset, and its `[wf]` lines
and the TODOs nested under them go with it. Close the Wrap row ✅ in their last copy and carry them
forward verbatim:

- **Into the wrap commit's message**, always — the rows and TODOs under a `Workflow:` line. Git
  keeps it, so whichever row runs next can read it from the commit that deleted the changeset
  (`git log --diff-filter=D -1 --format=%B -- docs/<area>/1-WIP/<changeset>.md`).
- **Into the PR body**, when the PR already exists (a stacked draft, or a re-run): the
  `## Workflow` section, synced per the `pr-lifecycle` skill § _PR description_ — read from the
  changeset **before** it is deleted, with the Wrap row's TODOs ticked.

**A re-run after the wrap** (the developer added commits to a wrapped PR) resolves the rows from the
PR body (step contract, step 1 _After the wrap_) — there is no changeset left to delete. It sets the
Wrap row ⏳, unticks the TODOs the new commits invalidate, runs steps 1–7 over the commits since the
wrap commit, and in this step runs `/wrap-context-docs` in its _Post-wrap Mode_ — the new commits'
diff is the State B source, the already-wrapped docs are the targets, and the re-wrap writes its own
history file —
in a commit declared as a wrap (`Docs-Wrap: /wrap-context-docs`). Then it closes the row ✅ in the PR body. Step 9 finds the PR
already ready and only pushes.

- **Deferred answers**, when this branch added any (a `#yolo` run): the PR body's
  `## Deferred answers` table, one row per record
  (`git diff --diff-filter=A --name-only "$mb" -- 'docs/*/deferred-answers/*.md' '*/docs/deferred-answers/*.md'`).
  The wrap never deletes a record. Only the developer's review closes one
  (`deferred-work` skill, `.agents/skills/deferred-work/references/deferred-answer-record.md`).

Wrap is the last row, so this copy is final: every row ✅ or ➖, every TODO ticked. Nothing after
the wrap adds to it.

In a stack, ready and wrap **bottom-up**, so each predecessor's docs leave `1-WIP` before its
successors' — that is what the forward-only linking rule depends on.

**Before wrapping**: execute every open TODO under the Wrap row — the planner's wrap-time
obligations, formerly the Final Checklist (see `.agents/skills/pr-lifecycle/references/changeset.md` §17). This includes ProgressTable
status updates, FeatureDemo `done` flag flips, Guidelines.mdx ✅ markers, architecture-diagram
updates (the `### Architecture Diagram` spec in `## Technical Changes`, applied to the diagram file
declared in the owning `AGENTS.md`), deep-module API updates (the `### Deep-Module API` spec,
applied to the badged package README's `## API` section), and the
`<package>/docs/changesets/YYYY-MM-DD-short-description.md` file. Only once none of them is open: update changeset progress and
wrap.

**No spent restructure plan may go up for review — on every branch, stacked or not.** A
`plan.jsonl` is a build input that `restructure apply` consumed; once the baseline is green again it
describes coordinates in a tree that no longer exists (`code-restructuring` step 8):

```bash
git ls-files '*/restructure/*/plan.jsonl'    # must print nothing
```

Any hit: `git rm -r` its `<package-dir>/restructure/<slug>/` directory in this PR, and record in the
restructure changeset's `## Plan` section the operation count and the commit that applied it.

### 9. Open the PR Ready — Stack Docs and Readiness Gate First on a Stack

**Every branch** ends the wrap here: the title is corrected (below), the branch pushed, and the PR
opened ready — or the existing draft marked ready. An ordinary branch skips straight to _Correct
the title_; the stack docs and the readiness gate are a stack branch's.

**Stack branch — required, not optional.** `/wrap-context-docs` runs in **Stack Mode**: it wraps only
the docs this PR owns, never touches a predecessor's or successor's documents, and keeps forward links
to successors as PR numbers rather than `1-WIP` paths.

**Nothing hands off.** This PR's stack context is a `## Stack Context` section of its own changeset,
so it is wrapped and deleted with it. There is no shared manifest, no cross-branch push, and no
"action required" notice — a wrap touches only the branch it runs on.

If this branch still carries a `docs/<area>/1-WIP/STACK-*.md`, it predates this model: fold each row into
the matching PR's changeset `## Stack Context` and delete the file rather than pushing it anywhere.

Then enforce the **readiness gate — no WIP of this PR's own may remain**:

| Check                                                               | Passes when                                                                                                                                                                                                                                                        |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Own changeset wrapped out of `docs/<area>/1-WIP/`                   | content transferred into package docs, source deleted                                                                                                                                                                                                              |
| Own `{slug}-initial-discovery.md` deleted from `docs/<area>/1-WIP/` | deleted, not merged into package docs                                                                                                                                                                                                                              |
| Own PRD wrapped out of `docs/*/1-WIP/`                              | same, or deferred with a written reason                                                                                                                                                                                                                            |
| No open TODO under any row before Wrap                              | every TODO `[x]`, or annotated **and** backed by a `<package-dir>/docs/todo/` file                                                                                                                                                                                 |
| Every `## Prerequisites` **Outcome** cell filled                    | ✅ resolved / ◐ partly / ➖ unchanged / ⛔ deferred — no `(filled by /green)` placeholders left (step 7.5a)                                                                                                                                                        |
| Every record matches its Outcome                                    | resolved records deleted, partly-addressed updated and left open, deferred backed by a TODO file (step 7.5b)                                                                                                                                                       |
| Unresolved TODOs / code issues this PR added                        | step 7.6: code issues this PR added solved in place; **every TODO row has a decision**, listed in the summary and PR body; empty table stated explicitly                                                                                                           |
| Deferred answers this PR added are surfaced                         | every added `deferred-answers/` record has its row in the changeset's `## Deferred Answers` section, the PR body's `## Deferred answers` section and the summary, and is carried into the history entries (`/wrap-context-docs` step 7c); none deleted by the wrap |
| Restructure prerequisite executed                                   | its own commit, before any implementation commit                                                                                                                                                                                                                   |
| No spent restructure plan                                           | `git ls-files '*/restructure/*/plan.jsonl'` prints nothing — every applied plan deleted (step 8)                                                                                                                                                                   |
| `grep -rn "TODO(pr-<this-k>)" <pkg>/src`                            | no hits — this PR's own stubs are implemented                                                                                                                                                                                                                      |
| No `wip:` / `fixup!` commit left                                    | unless the PR lands squashed                                                                                                                                                                                                                                       |
| `/pr-stack-rebase` ran and leak check passed                        | `origin/<base>..HEAD` is this PR's commits only                                                                                                                                                                                                                    |
| No unplanned deletions                                              | `/validate-changes` passed `.agents/skills/coding/references/validate-changes.md` § _7a. Deletion safety_ — predecessor-owned files/stubs still present; deleted paths map to the changeset                                                                        |

**Inherited `TODO(pr-<other-k>)` stubs are NOT this PR's WIP** — they belong to the PR that owns them
and must stay untouched. Only this PR's own `k` counts.

### Correct the title before marking ready — MANDATORY

**This is the last moment the title can be fixed.** A squash merge turns it into the commit message
on `master` permanently; retitling a merged PR changes the PR page and leaves the commit untouched.
This repo already carries the evidence:

```
4c428f7bc feat(example-server): proto-derived tool schemas — machinery and red tests (1/6) (#2134)
177658c04 feat(example-training): M1c stubs + red tests — LoRA + SFT backends (#2062)
```

Both shipped working features. Re-read this PR's title and check every line:

- **It states what the branch delivers, in its finished state.** The title was written at planning,
  before the implementation existed, and green phases move scope. The changeset's `## Summary` is
  usually the corrected wording.
- **No process artifact**: `red`, `green`, `stubs`, `failing tests`, `WIP`, `phase N`, `M1c`.
- **Not a branch slug** — `pr 4 production wiring` is what a tool leaves behind when nobody replaces
  it.
- **Format** (stack PRs): `<type>(<package>): <what it delivers> (#<stack-slug> K/N)`, with `K/N`
  matching the stack's current shape.

  **Read the slug from the PR's own current title**, not from the changeset. Wrapping _deletes_ the
  changeset, so by the time this step runs its `## Stack Context` may already be gone — and the same
  is true for any later `/add-to-pr-stack` or `/split-pr-to-stack` on a stack whose lower PRs have
  wrapped. The title was set with the slug at planning, which makes it the one source that survives:

  ```bash
  slug=$(gh pr view <N> --json title --jq '.title' | grep -oE '\(#[a-z0-9-]+ [0-9]+/[0-9]+\)$' \
         | grep -oE '#[a-z0-9-]+' | tr -d '#')
  ```

  If that yields nothing (the title was never set in the format), read it from this branch's
  changeset **before** the wrap step deletes it, and say so in the report.

- **Subject ≤ 100 characters** after `: `, including the trailing group — and remember GitHub
  appends ` (#<pr>)` on squash merge, so budget ~8 more characters than the title shows.

```bash
title="<type>(<package>): <what it delivers> (#<slug> <K>/<N>)"
the profile's PR-title check (`.agents/profile/commands.md` § *PR readiness checks*) &&
  repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner) &&
  gh api -X PATCH "repos/$repo/pulls/<N>" -f title="$title" --jq '"#\(.number) → \(.title)"'
```

Use `gh api`, **not** `gh pr edit --title` (Projects-classic GraphQL fault in some GitHub organizations).

Then push and take **this PR** to ready with `/pr`'s _Open ready_ procedure
(`.agents/skills/pr/references/pr.md` § _Open ready_): the `check:unwrapped-wip` readiness gate, the push, and either
`gh pr create` without `--draft` or `gh pr ready <N>` on the existing draft — per PR, never
`gh stack submit --open`. Its body carries the `## Workflow` section exactly as step 8 left it. On
a stack, confirm afterwards:

```bash
gh stack view              # expect ○ open, no ⚠ on this branch, base still the predecessor
```

`gh stack submit --open` would mark every PR in the stack ready, publishing drafts still being
implemented. Wrapping adds no commit to any other
branch, so no successor is left `⚠` by this step. Leave the worktree in place — `/fix-pr` runs in
it.

**A plan-page-tracked change** then makes the ready publish from the `## Plan Page Tracker` captured in
step 8 (the profile's plan-source skill, `.agents/profile/tooling.md` § _Plan sources_): once `gh pr view <N> --json isDraft` is
false, `PR #<N> · ready for review` next to the item, the reconcile, and the `--resolve` ids of the
threads marked _addressed_ — in manual mode, the advice in the summary. It is part of opening the
PR, so it has no TODO.

### 9.5. Readiness check — not the wrap's

Wrap does not dispatch review and does not wait for CI. The readiness check
(`check:pr-ready`) runs post-wrap, in `/fix-pr` Step 7, immediately before an exact-head review is
dispatched — it is never seeded or carried as a TODO. It does not judge which commit edited package
docs. A wrap commit still declares itself with a `docs(<scope>): wrap ...` subject or a
`Docs-Wrap: /wrap-context-docs` trailer, because `/pr` finds the latest wrap by that declaration
(`.agents/skills/pr/references/pr.md` § 3).

### 10. Summary

The skill's summary, in the format below: every 🔴 file-length alert from step 4, the step 7.6
table leading **Decided without review**, the PR it opened or readied (`#<N>`), and on a stack
branch the readiness-gate result. **Next row** is the next-row grep over the carried `[wf]` lines —
none after Wrap, so it names the post-wrap step, `/fix-pr`.
