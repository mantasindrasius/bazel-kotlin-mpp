## Stack Mode — wrapping one PR of a stack

**Detect first:**

```bash
BRANCH=$(git branch --show-current)
gh stack view 2>/dev/null | grep -F "$BRANCH"
if [ -n "$BRANCH" ]; then
  grep -l "## Stack Context" docs/<area>/1-WIP/*.md 2>/dev/null \
    | xargs grep -l --fixed-strings "$BRANCH" 2>/dev/null
fi
```

No hit → ordinary branch, skip this section. An empty `$BRANCH` is not a match. Do **not**
`grep -l "Inherited Dependencies"` across `1-WIP` without this branch's name in the same file.
A hit → wrap **this PR's** documentation under the extra rules below, then apply the readiness gate. Model: the `pr-stack` skill
(`.agents/skills/pr-stack/SKILL.md`).

### W1. Wrap only the docs THIS PR owns

A stacked branch's tree contains its **predecessors'** docs as well as its own — they are inherited,
not yours. Wrap **only this PR's own changeset, PRD, and `{slug}-initial-discovery.md`** — the set
whose `## Stack Context` names this branch.

- ❌ Never wrap or delete a **predecessor's** docs — that PR wraps its own when it lands.
- ❌ Never wrap or delete a **successor's** docs — they do not exist in this branch anyway, and
  deleting them from a shared file would surface as loss in the successor's diff.
- ❌ Never delete `docs/<area>/1-WIP/*-whole-work-initial-discovery.md` — that is `/plan-pr-stack`
  Step 2's temporary whole-work dump, removed in Step 5 after every PR has its own companion.
  Wrap deletes only **this PR's** `{slug}-initial-discovery.md`.
- If this branch's tree still contains a predecessor's changeset in `1-WIP` and that PR has already
  merged and wrapped, that is a stale inherited copy: leave it to `/pr-stack-rebase` (its deletion
  arrives with the base), do not re-delete it here.

### W2. Forward links — keep them stable, never add a back-link

Per the forward-only linking rule, this PR's changeset/PRD may carry a `## Successor PRs` section
pointing at successor docs still in `docs/<area>/1-WIP/`. Those paths disappear when the successors wrap,
so **do not carry 1-WIP paths into permanent documentation**. In the changelog/dev-doc entry, reference
successors by their **PR number and URL** (stable) plus the stack name — not by their doc path.

Never add a link from this PR's docs back to a predecessor's: the predecessor wraps first, and the
link would dangle immediately.

### W3. Nothing hands off — this PR's docs are all it has

There is **no shared stack document**. Each PR's stack context lives in a `## Stack Context` section
inside its own changeset, so wrapping this PR wraps everything the stack needed from it:

- its `## Stack Context` (position, base, owned API surface, greenability) goes with the changeset —
  fold the durable parts into the package docs like any other State B, and let the rest go;
- its `## Inherited Dependencies — do not implement here` table is spent once this PR is green, so it
  is not transferred anywhere;
- **nothing is pushed to another branch, and no "action required" notice exists.** A wrap touches only
  the branch it runs on.

If this branch still carries a `docs/<area>/1-WIP/STACK-*.md`, it predates this model: fold each row into
the matching PR's changeset `## Stack Context` and delete the file. Do not re-create it, and do not
push it anywhere.

The whole-stack rationale — why the work was split this way — belongs in the package docs, transferred
by whichever PR's changeset states it. `gh stack view` remains the topology and `gh pr list` the
status; neither needs a committed copy.

### W4. Readiness gate — no WIP of this PR's own may remain

A stacked PR goes up for review only when **nothing of its own** is still in flight. Check each, and
report the list:

| Check                                   | Command / where                             | Passes when                                                                                                              |
| --------------------------------------- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Own changeset wrapped                   | `docs/<area>/1-WIP/`                        | this PR's changeset is gone (content transferred, not just linked)                                                       |
| Own initial-discovery companion deleted | `docs/<area>/1-WIP/`                        | this PR's `{slug}-initial-discovery.md` is gone (deleted, not merged into package docs)                                  |
| Own PRD wrapped                         | `docs/*/1-WIP/`                             | same, or explicitly deferred with a written reason                                                                       |
| No spent restructure plan               | `git ls-files '*/restructure/*/plan.jsonl'` | prints nothing — every applied plan deleted                                                                              |
| No open TODOs                           | this PR's changeset before deletion         | every TODO under the rows `[x]` — the Wrap row's included — or, outside the Wrap row, linked to its deferred-work record |
| Own stubs implemented                   | `grep -rn "TODO(pr-<this-k>)" <pkg>/src`    | no hits                                                                                                                  |
| No WIP commits                          | `git log origin/<base>..HEAD --oneline`     | no `wip:` / `fixup!` commit, unless the PR lands squashed                                                                |
| Docs read as final state                | wrapped docs                                | no "in progress"/"will be added" language about **this** PR's surface                                                    |

**Inherited `TODO(pr-<other-k>)` stubs are NOT this PR's WIP** — they belong to the PR that owns them
and must stay exactly as they are. Only this PR's own `k` counts against the gate.

### W5. Push, then mark the PR ready for review

The wrap commit must be on the remote before the PR is put up for review:

```bash
git add -A && git commit          # never --no-verify, never amend
git push origin $(git branch --show-current)
gh pr ready <N>                   # this PR only
gh stack view                     # expect ○ open, no ⚠, base still the predecessor
```

**Never `gh stack submit --open`** — it marks new _and existing_ PRs ready, publishing drafts further
up the stack that are still being implemented. If the push is rejected because the base moved, run
`/pr-stack-rebase` (this branch only), never `gh stack sync` from a per-PR worktree.

**Keep the worktree.** The post-wrap procedures (`/fix-pr`, `/yolo`'s Approve and Land) run in
it. It is removed only once they are done, by whoever owns it (`/pr-wrap` § _The
worktree stays_, `.agents/skills/pr-stack/references/yolo-pipeline-stages.md` § _3 — Green: remove the worktree_), and never the branch, since a successor bases on it.

## Post-wrap Mode — re-wrapping a PR that is already wrapped

Used by a `/pr-wrap` re-run after the developer added commits to a wrapped PR. There is no changeset
or PRD any more, so the State B source is different:

- **Source.** The commits since the wrap commit (`git log --diff-filter=D -1 -- docs/<area>/1-WIP/<changeset>.md`
  finds it) and their diff: State B is what the code now does, read from that diff. The wrap commit's
  message and the PR body's `## Summary` give the context the original changeset had.
- **Targets.** The package and feature docs the first wrap wrote (its commit's diff names them),
  plus any doc the new diff makes false. Apply State B to them as _Apply to Target Docs_ says.
- **History.** A re-wrap is a wrap, so it writes its **own** history file (`.agents/skills/code-cleaning/references/wrap-context-docs.md` § _History files_), dated
  today, whose slug names the follow-up, and the first wrap's file stays as it was, since history is
  never revised. Its body names the commits and what they changed, and it may cite the first wrap's
  file (links run one way).
- **Nothing to delete**, and the verification below still runs.
- **Commit** it declared as a wrap (`Docs-Wrap: /wrap-context-docs` trailer), so `/pr` finds it as
  the latest wrap (`.agents/skills/pr/references/pr.md` § 3). A follow-up that changes no documented behaviour writes nothing, and the
  re-run says so.

## When Wrapping is Blocked

If prerequisites are not met, do not wrap. Report it as a ⛔ stop — the caller's row halts with it —
with a prominent disclaimer and **three options** for the developer:

1. **Complete All Work (Recommended)**: Finish all incomplete items, update status, and wrap again
2. **Accept Current State & Wrap**: Mark incomplete items as "Deferred", document WHY, update status to Complete (Phase N)
3. **Keep Working**: Continue development, keep the changeset current (`/update-context-docs`), wrap when complete

## Decision Logic

```
IF no open TODO before the Wrap row (or each has its record) AND all criteria met:
    → Execute each open Wrap-row TODO, ticking each [x] as completed
          Only continue once all of them are [x]
    → Extract final state (State B) from changeset/PRD
    → Apply content transformations to target docs
    → Write new changelog/changesets history files (one file per wrap)
    → Delete source document (not archived)
    → Delete `{changeset-slug}-initial-discovery.md` (not archived, not merged into package docs)
    → Run the profile's docs-link check (`.agents/profile/commands.md` § *PR readiness checks*) (must exit 0) and repoint any link the
      deletion orphaned at its permanent replacement
    → Run the profile's PR-readiness check (`.agents/profile/commands.md` § *PR readiness checks*)
    → Report success
ELSE IF incomplete:
    → Report what's missing
    → Display disclaimer with options (a ⛔ stop for the caller's row)
    → Skip wrapping
```

## Output Format

### Update Report

```markdown
## Documentation Update Report

### Changesets Updated

| Document              | Progress     | Status         |
| --------------------- | ------------ | -------------- |
| 2026-01-22-feature.md | 4/6 complete | 🔄 In Progress |

### Updates Made

- Implementation: TODOs ticked
- Testing: still open

### Remaining

- Acceptance tests not yet complete
```

### Wrap Report

```markdown
## Documentation Wrap Report

### Wrapped Documents

| Source           | Target                      | Status     |
| ---------------- | --------------------------- | ---------- |
| 1-WIP/feature.md | <workspace>/{package}/docs/ | ✅ Applied |
| 1-WIP/fix.md     | ft/feature/1-OVERVIEW.md    | ✅ Applied |

### Deleted

- `docs/<area>/1-WIP/2026-01-22-feature.md`
- `docs/<area>/1-WIP/2026-01-22-feature-initial-discovery.md`
- `docs/<area>/feature/1-WIP/fix.md`

### Deferred-work records

Paths are repo-relative — each record lives in the docs of the package it describes. Driven by the changeset's `## Prerequisites`
Outcome column, read before the changeset was deleted.

| Record                                                                                 | Outcome      | Action                                                                                                             |
| -------------------------------------------------------------------------------------- | ------------ | ------------------------------------------------------------------------------------------------------------------ |
| `example/example-server/docs/todo/2026-08-14-analyzer-fallback-deferred.md`            | ✅ Resolved  | deleted — fallback removed in `a1b2c3d`                                                                            |
| `example/example-server/docs/code-issues/oversized-file-pdf-fill-flow-service.md`      | ✅ Resolved  | deleted — 940 → 4 files, max 210 lines (in the commit message)                                                     |
| `example/example-server/docs/code-issues/missing-tests-subasset-processing-service.md` | ◐ Partly     | **left open**, narrowed — `splitSubassets` now covered (12% → 71%); _What is left_ now names `mergeSubassets` only |
| `example/example-server/docs/todo/2026-07-02-subasset-revision-guard.md`               | ➖ Unchanged | untouched                                                                                                          |
| `example/example-server/docs/todo/2026-09-09-scope-registration.md`                    | ⛔ Deferred  | 🆕 opened — blocked on ABAC scope registration; consent recorded                                                   |

_(No record is ever deleted by a wrap. A ◐ Partly record must describe the **remainder**, not the
original gap. An open TODO under a row other than Wrap with no record, or an Outcome cell still reading
`(filled by /green)`, is a stop — not a note.)_

### Skipped (Incomplete)

| Document       | Missing               |
| -------------- | --------------------- |
| 1-WIP/other.md | Testing, Code Quality |

Reason: Complete remaining work before wrapping.
```

## Rules

- **Architecture diagrams: declared in `AGENTS.md`, specified in the changeset, updated only
  here.** Planning resolves the declaration (package `AGENTS.md`, then `{group}/AGENTS.md`) and a
  change that alters the depicted architecture carries an `### Architecture Diagram` spec in
  `## Technical Changes`; this command applies it. Never edit a diagram file outside a wrap, and
  never leave a diagram depicting State A after its changeset wrapped
- **Delete `<package-dir>/docs/todo/` and `<package-dir>/docs/code-issues/` files only when this changeset
  resolved them (✅).** They are not changeset companions: leave every other record for the next
  planner's Step 2b.
- **An open TODO under a row other than Wrap with no TODO file is a stop, not a note.** Raise the gap rather than wrapping
  over it — a deferral of planned scope needs a named blocker and recorded consent
  (`deferred-work` skill).
- **The changeset's `## Prerequisites` Outcome column drives step 7b**, and it must be read before
  step 8 deletes the changeset. An Outcome still reading `(filled by /green)` is a stop: once the
  changeset is gone the question cannot be answered.
- **A ◐ Partly record is updated and left open, with _What is left_ narrowed to the remainder.**
  Closing it would drop it out of the open-items query and hide the remainder from the next
  planner's Step 2b; leaving its original gap description would make them re-plan work already done.
- Extract content from PRD/changeset → Update feature/dev docs → Write history file → Delete source and `{slug}-initial-discovery.md`
- Never only write a changelog/changesets file without updating docs
- Never keep delta language ("changed from X to Y") in final docs
- Never leave feature/dev docs unchanged
- Never wrap incomplete changesets (unless the developer chose Option 2 in answer to the ⛔ stop)
- Never wrap a PR that is staying a draft, and never defer wrapping to after merge — the trigger is
  setting the PR ready for review
- **Never report a wrap done without the profile's docs-link check (`.agents/profile/commands.md` § _PR readiness checks_) exiting 0** — that
  package's _build_ is the link checker, so a link orphaned by the wrap fails Falcon for a package
  the PR never touched
- **Stack**: wrap only this PR's own docs — changeset, PRD, `{slug}-initial-discovery.md`, and
  `## Stack Context`. There is no shared manifest, nothing to hand to another branch, and no
  cross-branch push; no WIP of this PR's own may remain when it is marked ready for review

## Related

**Commands**: `/update-context-docs`, `/plan-ft-dev`, `/pr-wrap` (runs this as step 8), `/plan-pr-stack`,
`/pr-stack-rebase`, `/fix-pr-stack`
**References**: `.agents/skills/pr-lifecycle/references/changeset.md`,
`.agents/skills/pr-lifecycle/references/prd.md`,
`.agents/skills/pr-lifecycle/references/initial-discovery.md`
**Skill**: `pr-stack` (`.agents/skills/pr-stack/SKILL.md`) — when this branch is part of a PR stack
**Skill**: `deferred-work` (`.agents/skills/deferred-work/SKILL.md`) — the TODO and code-issue
records a wrap deletes when resolved and otherwise leaves alone
