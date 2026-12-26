## Lifecycle — draft to ready for review

The PRD and the changeset live exactly as long as the PR is a draft.

| Stage            | PR                 | Planning documents                                                                                                                                                        |
| ---------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Planned          | none yet, or draft | PRD (when the kind needs one), changeset and discovery companion in `docs/<area>/1-WIP/`; nothing stable links into `1-WIP/` (`.agents/profile/layout.md` § _Docs areas_) |
| In progress      | draft              | the `[wf]` rows and their TODOs say where it stands; `## Prerequisites` Outcomes fill in                                                                                  |
| Ready for review | ready              | **wrapped** — nothing of this PR's left in `1-WIP/`                                                                                                                       |
| Merged           | merged             | stable docs and history entries only                                                                                                                                      |

**Draft → ready requires the wrap, with no exception.** A PR leaves draft only once its own
documents are wrapped and that wrap is pushed:

1. Every TODO under the Wrap row done, _Verification executed — result recorded_ among them.
2. The `/wrap-context-docs` procedure: State B into the package and feature docs, the PRD applied
   to its feature docs with a changelog entry (`references/prd.md` § _PRD Lifecycle_), the history
   entry written, and the PRD, changeset and discovery companion deleted
   (`references/changeset.md` § _Changeset Lifecycle_).
3. The `[wf]` rows carried into the wrap commit message and the PR body.
4. Then `gh pr ready` — per PR, and bottom-up in a stack, so a predecessor's docs leave `1-WIP/`
   before its successors'.

The Wrap row does all four: steps 8–9 of `/pr-wrap` wrap, push, and then open the PR ready (or
ready the existing draft), so the order holds. Opening the PR is the wrap's last act, not a row of
its own. `.github/workflows/docs-wip-wrap-check.yml` enforces it: a ready
PR that still adds or modifies files under `docs/**/1-WIP/` fails. A PR that stays a draft is not
wrapped, a wrap never waits for the merge, and an ad-hoc PR with no planning documents has nothing
to wrap.

**Asking for a ready PR is `/pr`** (`.agents/skills/pr/references/pr.md`). On a planned branch it runs the Wrap
row, so the order above holds; on an ad-hoc branch it opens the PR ready directly. Every path,
`/pr-wrap` step 9 included, goes ready through its _Open ready_ procedure, which runs
`check:unwrapped-wip` first and readies nothing while one of the branch's `1-WIP/` documents
remains. `/draft-pr` is the draft counterpart: no wrap, no checks, and it never readies.

## PR description — the rows and TODOs kept in sync

Once a PR exists, its description carries a `## Workflow` section: the rows and their TODOs,
verbatim (the first grep above). A reviewer sees progress on the PR page, and GitHub counts the
nested items as tasks (_x of y_).

**Sync whenever progress moves**: a step that ticks a TODO or closes its row rewrites that section
in the same turn, replacing everything from `## Workflow` to the next `## ` and leaving the rest of
the description alone (`gh api -X PATCH "repos/$repo/pulls/$N" -F body=@<file>`). After the wrap
the description is the only copy left, and the Wrap row writes it final — every row ✅ or ➖, every
TODO ticked. Nothing post-wrap adds a row or a TODO to it; a re-run of a row (`/pr-wrap` after new
commits) is the only edit.

**Going ready rewrites the whole description**, not only `## Workflow`: `/pr`'s _Open ready_
(`.agents/skills/pr/references/pr.md` § _Open ready_, step 3) writes it from the branch's pushed head — what it delivers, what
changed, each verification with its result, the wrap's decision tables, the final rows — so nothing
of the draft's planning-time or WIP wording survives into review.

A PR whose branch adds deferred-answer records (a `#yolo` run) also carries a
`## Deferred answers` section, the table from `behaviour-modifiers/references/yolo.md` § 4, synced
the same way in the same turn.
