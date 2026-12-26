### For Changesets

1. **Execute the Wrap row's TODOs** — the wrap obligations the planner nested under the Wrap row
   (formerly the Final Checklist): every `[ ]` item in order before proceeding, ticking each `[x]` as
   you complete it. Do not mark the changeset complete until all are ticked. See
   `.agents/skills/pr-lifecycle/references/changeset.md` §17 for the format.
2. **Extract final state (State B)** from changeset (ignore deltas, process descriptions)
3. **Identify merge points** in dev documentation
4. **Apply content transformations** to package READMEs and dev docs
   4a. **Apply the architecture-diagram update — this is where a diagram changes.** Where the
   changeset's `## Technical Changes` carries an `### Architecture Diagram` block (or a
   Wrap-row TODO names one), apply that update to the declared diagram file — resolved
   from the owning `AGENTS.md` (the package's own first, then the group-level
   `{group}/AGENTS.md`), honoring the format it declares (`mermaid` is the default). Write the
   diagram in State B like every other doc: the component topology as it now is, never
   "added an edge to …". Planning specified this update; the wrap is the only step that ever edits
   a diagram file. No block and no TODO → the diagram needs nothing; do not redraw it
   speculatively
   4b. **Planning instructions exist only with content.** Where State B changes a package's
   `<package>/docs/02-PLANNING.md`, create the file only for its first instruction and delete it when its
   last instruction goes; keep its link in step with it — at the top of `<package>/docs/architecture.md`, or
   in the package `AGENTS.md` documentation pointers when the package has no `<package>/docs/architecture.md`
   (`.agents/skills/planning/references/dev-doc.md` § _Planning Instructions_)
   4c. **Apply the deep-module API update** — § _Step 4c — the deep-module API update_ below.
5. **Transform language**: "Changed to X" → "Uses X", "Now supports Y" → "Supports Y"
6. **Merge operations**: Replacement, addition, enhancement, or removal of sections
7. **Update change history**: Write a new file
   `{group}/{package}/docs/changesets/YYYY-MM-DD-short-description.md`
   _(skip if a Wrap-row TODO already added it)_
   7b. **Reconcile the deferred-work records — driven by the changeset's Outcome column.** Do this
   **before** deleting the changeset: `## Prerequisites` is the only place the mapping from this
   change to the records it addressed exists, and step 8 is about to remove it. Load the
   `deferred-work` skill (`.agents/skills/deferred-work/SKILL.md`);
   both records living under the package they describe — `<package-dir>/docs/todo/` and
   `<package-dir>/docs/code-issues/`.

   Skip this step if the changeset has no `## Prerequisites` section.

   **Read each row's Outcome and act on it** — `/green` step 3.5a wrote it, `/pr-wrap` step 7.5
   gated it, `/pr-wrap` step 7.6 decided the disposition of anything this PR left open (listed under
   _Decided without review_), and this is where it takes effect:

   | Outcome          | Action on the record                                                                                                                                                                                                       |
   | ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | ✅ **Resolved**  | **delete the file** (`git rm`). Its closing line and — for a code issue — the new measurement go in the commit message; git keeps the history                                                                              |
   | ◐ **Partly**     | **update and leave open**: the improved numbers as a `Measurement history` row (a `**Progress:**` line for a TODO), and _What is left_ / _What would close it_ narrowed to just the remainder, naming the PR that moved it |
   | ➖ **Unchanged** | nothing. The record is already correct; rewriting it to say "considered again" is churn                                                                                                                                    |
   | ⛔ **Deferred**  | confirm the TODO file exists, with a named blocker and — for planned scope — the developer's recorded decision (their answer to a ⛔ halt)                                                                                 |

   **An Outcome cell still holding `(filled by /green)` is a stop, not a detail.** It is
   indistinguishable from work nobody did, and once the changeset is deleted the question cannot be
   answered. Determine what happened and fill it, or report it as a ⛔ stop — do not wrap past it.

   **Narrowing a ◐ Partly record is the step people skip.** Leaving its _What is left_ describing the
   original gap means the next planner's Step 2b re-plans work that is already done. The record must
   describe the **remainder**, not the history — the history goes in `Measurement history` and the
   `**Progress:**` line.

   **Delete a record only when its Outcome is ✅ Resolved.** They live in
   `<package-dir>/docs/{todo,code-issues}/` — package documentation, not changeset companions, and
   **not** `docs/<area>/1-WIP/`, which this step empties. Wrapping a package's docs never sweeps its
   record directories: it removes the resolved records and nothing else.

   **Every open TODO under a row other than Wrap is a deferral and needs a TODO file** — an
   unfinished milestone or Scope deliverable, a Technical Debt item, likewise a `TODO`/`FIXME` left
   in code. Check each has one,
   with a named blocker and, for **planned** scope, the developer's recorded decision. A gap with no
   record is a silent scope cut: **stop and report it as ⛔ rather than wrapping over it.**

   Report all of it in the Wrap Report: records closed, records updated and left open, records
   confirmed, records opened.
   7c. **Carry the deferred answers into the history entries** — before deleting the changeset,
   because its `## Deferred Answers` section is the only place that ties those records to this
   change. Skip this step if there is no such section. For each row:
   - **Product** → a line in the **Deferred answers** block of the product area's changelog entry
     (step 7 for a PRD, _For PRDs_ below). If this change wraps no PRD, it goes in the owning
     package's history entry with its Kind stated.
   - **Technical** → a line in the owning package's `docs/changesets/` entry.
   - **The record itself is not touched.** Wrap never deletes a deferred answer. Only the
     developer's review closes one, so the record stays open in its directory past the merge.
   - A row whose record the developer already answered during the PR (`/review-deferred-answers`
     writes the outcome into the row) goes in the entry with that outcome, `→ c) (confirmed)` or
     `→ overridden to a)`, so the entry says what the change finally shipped. Answers given after
     the wrap never revise the entry. The record's deletion commit carries them.

   Tick the Wrap TODO `Deferred answers carried into the history entries`, and list them in the
   Wrap Report.
   7d. **Carry the migration section into the history entries** — before deleting the changeset,
   because its `## Migration` section is the only record of the migration decisions this change
   took. Skip this step if there is no such section. Copy `### Decisions` and `### Score` into a
   **Migration** block of the history entry of each package the decisions name, under the tag
   (`#<plan-name>`); the tag stays in the entry, so the migration's history stays traceable
   after the changeset is gone. A `### Score` that is still empty means `/pr-wrap` step 7.4 did not
   run: stop ⛔ (`.agents/skills/planning/references/migration-plan.md`).

8. **Delete source**: Remove the changeset from `docs/<area>/1-WIP/` (not archived). Also delete
   its companion `{changeset-slug}-initial-discovery.md` in the same directory. Do **not** merge
   Combined Conclusions or Exploration sections into package docs — that file is planning
   evidence, not State B. If the companion is missing, say so in the Wrap Report and continue.
   The changeset's `[wf]` rows are deleted with it; the caller has already carried them
   forward (see _A procedure, not a row_).
   For a restructure, also delete any spent plan the changeset's `## Plan` names
   (`git rm -r <package-dir>/restructure/<slug>/`) — `code-restructuring` step 8 should already
   have; this is the backstop. `git ls-files '*/restructure/*/plan.jsonl'` must print nothing.
9. **Verify the docs**: the profile's docs-link check (`.agents/profile/commands.md` § _PR readiness checks_) must exit 0 — deleting the
   source can orphan a link that pointed at it. See **Verify the docs after wrapping**.

### Step 4c — the deep-module API update

Run this from step 4c of _For Changesets_. Where the changeset carries a `### Deep-Module API`
block (or a Wrap-row TODO names one), rewrite the README's `## API` section from the tree (create it when a newly badged package has none)
as it now is — the interface's `__all__` for the `### Deep Exports` code block, the event types the package
fires for the `### Events` code block, the outside imports for the `### Shallow Exports` code block
(`.agents/skills/deep-modules/references/readme-api.md` § _The API section_). Re-measure; do
not copy the spec's delta. Add the badge where the spec's verdict is "yes" and remove it where the
package stops qualifying. A "no" verdict is recorded nowhere else

### For PRDs

1. **Extract final state (State B)** from PRD (ignore change rationale, deltas)
2. **Identify merge points** in feature documentation
3. **Apply content transformations** to feature documents
4. **Transform language**: Remove "changed", "updated", "new" language → state final state cleanly
5. **Merge operations**: Replacement, addition, enhancement, or removal of sections
6. **Update change history**: Write a new file
   `docs/{product-area}/changelog/YYYY-MM-DD-short-description.md`
7. **Delete source**: Remove PRD from `docs/*/1-WIP/` (not archived)
8. **Verify the docs**: the profile's docs-link check (`.agents/profile/commands.md` § _PR readiness checks_) must exit 0. No stable
   document should reference the PRD you just deleted — nothing links into `1-WIP/`
   (`.agents/profile/layout.md` § _Docs areas_). A reference that predates that rule, most often a product-area
   `1-OVERVIEW.md` line: **delete it** — its content has just been merged into the feature docs;
   do not repoint it at the changelog entry. See **Verify the docs after wrapping**.

**State B, Not Delta**: Documentation must read as cohesive, unified documents without traces of change process.

### Behaviour-preserving restructures (`Type: Refactor`)

A restructure changeset wraps to a deliberately narrow set of edits, because nothing it describes is a
behaviour change:

- **The changelog entry, always.** A new release-note file in each affected package's
  `<package>/docs/changesets/YYYY-MM-DD-short-description.md` — or the package README's history, where the
  package has no `docs/` — naming what moved, stating that behaviour is unchanged, and carrying the
  baseline-vs-after numbers that back the claim.
- **The plan, never.** `plan.jsonl` is not documentation and is not wrapped anywhere: it is deleted
  (step 8), and the changelog entry may cite the commit that applied it, never its path.
- **Dev docs only where the move made them false**, as itemised in the changeset's Wrap-row TODOs:
  file and module maps, "add a new X here" instructions, member listings, code examples and diagrams
  carrying an old path. Rewrite those to State B; do not narrate the move.
- **Nothing else.** Do not merge State B across the rest of the package docs. For a restructure most of
  State B _is_ State A, and rewriting prose that is still accurate is churn a reviewer has to read and
  cannot verify. **A changelog-only wrap is a correct and common outcome here.**
- **No PRD and no `docs/<area>/` changelog.** Those describe behaviour, which did not change. The exception
  is a package whose product is its structure — a public API surface, a codemod tool — where the surface
  moving is itself the user-visible change.

If a `Refactor` changeset arrives with no doc TODOs under its Wrap row, the split was planned without one:
derive the doc work by grepping the package's docs for the moved paths and symbols before wrapping, and
say which docs you checked. See the `code-restructuring` skill.

## Verify the docs after wrapping — MANDATORY

**A wrap deletes files, so it can break links that were valid a moment earlier.** The
changeset, the PRD and the discovery companion all disappear, and anything that pointed at
them becomes a dead link. Nothing should — no stable document links into `1-WIP/`
(`.agents/profile/layout.md` § _Docs areas_) — but a reference written before that rule, or by mistake, surfaces here. the repository's docs-link checker flags a dead
link is not a lint warning: it **fails the Falcon build** for a package the PR never
touched, and the failure surfaces ~30 minutes after the push instead of here.

Run this after deleting the sources and before reporting the wrap done:

```bash
the profile's docs-link check (`.agents/profile/commands.md` § *PR readiness checks*)
```

Exit 0 is required. A dead link naming a document you just deleted is the wrap's own
doing, and there are exactly two honest repairs:

- **Delete the referring line.** The default. A link to a PRD or changeset existed to say
  "this work is in flight"; once wrapped, the statement it pointed at lives in the stable
  doc you just updated. The line has no reader left.
- **Replace the link with the fact.** When the referring sentence still needs what the
  deleted document said, write that statement into the stable doc in State B.

Never repoint a dead link at the changelog or the repository's release-note entry (`.agents/profile/layout.md` § _Package docs_) — see **A history
file is terminal**. Never leave it pointing at the deleted path.

Then confirm the wrap actually cleared `1-WIP` for this PR, which is what lets it go up
for review:

```bash
the profile's PR-readiness check (`.agents/profile/commands.md` § *PR readiness checks*)
```

`check-unwrapped-wip.mjs` uses `--diff-filter=AM`, so it fails a **ready** PR that adds
_or modifies_ any `1-WIP` file. Ticking a box in an umbrella PRD that stays in `1-WIP`
counts as a modification and will block the PR — record that information in the permanent
changelog entry instead, and leave the in-flight umbrella untouched.

Both commands are cheap and local. Running them is the difference between fixing a dead
link in the working tree and discovering it from a red Falcon build.
