## Wrap Context Documentation

Transfer knowledge from changesets and PRDs into actual documentation. Use after implementation work is done.

## When Invoked

1. **Find relevant documentation**:
   - Changesets: `docs/<area>/1-WIP/`
   - PRDs: `docs/*/1-WIP/`
2. **Update or wrap** based on status.

## A procedure, not a row

`/pr-wrap` runs this as its step 8; it is not a `## Workflow` row of its own. Its stops — an Outcome still `(filled by /green)`, an open TODO under a row other than Wrap
with no deferred-work record, an incomplete changeset (_When Wrapping is Blocked_) — are reported to the caller, which halts
its Wrap row ⛔ with them (`.agents/skills/pr-lifecycle/SKILL.md` § _Halts_). Invoked by
hand, it reports the same stops and ends.

Wrapping deletes the changeset, and its `[wf]` rows go with it. That is expected, not a
missing section: the caller carries the rows forward — into the wrap commit's message and the PR
body (`/pr-wrap` step 8). Wrap is the last row, so that copy is final.

## Core Principle: Transfer Knowledge, Not Just References

**"Wrapping" means:**

1. **Extract final state** from changeset/PRD
2. **Update actual documentation** with new content (feature docs, dev docs)
3. **Write a history file** as audit trail

**NOT:**

- Only writing a changelog/changesets history file
- Leaving feature/dev docs unchanged
- Creating links to archived PRDs/changesets

### What "Apply to Target Docs" Means

**NOT just writing a history file.** You must:

1. **Read and understand** the changeset/PRD completely
2. **Extract final state** (State B) — what the docs SHOULD say after wrapping
3. **Find merge points** — which sections in target docs need updates
4. **Transform content** — convert changeset/PRD language to final-state language
5. **Merge intelligently** — replace, add, enhance, or remove sections
6. **Update the actual feature/dev docs** with the new content
7. **THEN** write a new per-entry history file as an audit trail (never append to a shared file)

## History files (one file per wrap)

Do **not** append to a shared `changelog.md` or `changesets.md`. Parallel branches conflict on those
files on every wrap. Each wrapped PRD or changeset is its **own file** under the current docs
directory:

| Kind                | Path                                                                |
| ------------------- | ------------------------------------------------------------------- |
| Feature (PRD)       | `docs/{product-area}/changelog/YYYY-MM-DD-short-description.md`     |
| Package (changeset) | `{group}/{package}/docs/changesets/YYYY-MM-DD-short-description.md` |

A history file is write-once, so a re-wrap adds a new dated file, and the repository's history-immutability check fails a PR that modifies, deletes or renames one that exists on the base. A deliberate edit, such as a repaired relative link, is declared with a `History-Edit: <path>` trailer in a commit message.

**Filename**: ISO date of the wrap, then a kebab-case slug that names the change (what landed, not
`update` or `fix`). Must be unique in that directory.

**Changelog entry** (`docs/{product-area}/changelog/`):

```markdown
# {Title}

**Date:** YYYY-MM-DD
**Feature:** {Feature name}

{release-note body in past tense}

**Deferred answers** — decided under `#yolo`, awaiting review at wrap:

- `docs/{product-area}/deferred-answers/YYYY-MM-DD-<slug>.md` — {question} → {decision}
```

**Changeset history entry** (`{package}/docs/changesets/`):

```markdown
# {Title}

**Date:** YYYY-MM-DD
**Type:** Feature | Bug Fix | Refactor | Architecture Change
**Packages:** @acme/package

{release-note body in past tense}

**Deferred answers** — decided under `#yolo`, awaiting review at wrap:

- `{group}/{package}/docs/deferred-answers/YYYY-MM-DD-<slug>.md` — {question} → {decision} ({asker | supervisor})
```

The **Deferred answers** block appears only when the changeset had a `## Deferred Answers` section
(step 7c). A **Migration** block — `**Migration** — \`#<tag>\``followed by the changeset's`### Decisions`table and`### Score`— appears only when the changeset had a`## Migration`section (step 7d). **Product** records go in the product area's changelog entry, and **Technical** records
go in the history entry of the package that owns them. Paths are backticked, never linked. The entry
is never revised, so a later review does not touch it. The commit that deletes the record says
whether it was confirmed or overridden, and`git log --diff-filter=D -- <path>` finds it.

Never maintain an index that lists every entry — that reintroduces the conflict. Directory order by
the `YYYY-MM-DD-` prefix is the chronology. Skip writing the file only when a Wrap-row TODO
already created it.

### A history file is terminal — nothing links to it

**No stable document may reference an individual history entry.** Not `1-OVERVIEW.md`, not a feature
document, not a package `AGENTS.md`, `README.md` or dev doc. That means no `See
[changelog/2026-…](…)` trailer on a paragraph, no `**Implementation**: see [changelog](…)` line, no
`([changelog](…))` parenthetical, no "Change History" / "Related changesets" list, and no entry in
`## Product Area Documents`.

**A bare path counts.** ``- Package history: `…/docs/changesets/2026-09-14-x.md` `` names the same
immutable delta a markdown link would; the backticks change nothing about where it sends the
reader. The test is what the reference _points at_ — one dated entry — never how it is spelled.

The reason is what a history file _is_: a dated record of one delta, written once and never revised.
A stable doc states the **current** behaviour. A link from the second to the first invites the
reader to reconstruct today's truth from a pile of deltas, and it rots — an entry describing
behaviour that three later entries replaced still reads as current to whoever follows the link. If
a fact in a history entry still matters, **the fact belongs in the stable doc, stated in State B**;
the link is what you write instead of doing that work.

Directory pointers are the one exception: a single `- [changelog/](./changelog/) — change history`
line in a product area's document list is structure, not a reference, and stays.

Links run one way — a history entry may cite PRs, stable docs and other history entries freely.

## Update Documentation (`/update-context-docs`)

### Row TODOs

The only checkboxes in a changeset are the TODOs nested under its `[wf]` rows (`  - [ ]` open,
`  - [x]` done — no `[~]`): milestones, Scope deliverables and acceptance tests under Green (or the
kind's implementing row), wrap obligations under Wrap. They are ticked as the work completes them
(`.agents/skills/pr-lifecycle/SKILL.md` § _Workflow rows_):

```bash
grep -E '^(- \[wf |  - \[[ x]\] )' "$cs"
```

## Prerequisites for Wrapping

**ALL must be true:**

- **The PR is being set ready for review** (or already is). This is the wrap trigger — see below.
- No open TODO under any row before Wrap, or each open one carrying its deferred-work record
- All acceptance criteria met
- Status changed to Complete

### When wrapping happens

A stacked PR has no extra document to worry about: its stack context is a section of its own
changeset, so it is wrapped and deleted with it. There is no shared manifest to hand on, and a wrap
never touches another branch.

**Wrap at the moment the PR is set ready for review** — the changeset's Wrap row (`/pr-wrap`). Two
things this rules out:

- **Not while the PR stays a draft.** Draft means the work is still moving; its changeset belongs in
  `docs/<area>/1-WIP/` where the next session can pick it up. Wrapping early deletes the working
  document and hands reviewers docs for something still changing.
- **Not deferred to after merge.** By then the PR has been reviewed against a changeset describing a
  delta rather than the feature docs the change produced, and the wrap becomes a separate chore that
  is easy to forget.

Readying the PR is the signal that the work is final enough for its knowledge to move into the
permanent documentation.

In a **stack**, ready and wrap **bottom-up**. Each predecessor's docs must leave `1-WIP` before its
successors' — that ordering is what the forward-only linking rule relies on, since a forward link
from a predecessor to a successor's docs dangles if the successor is wrapped first.

## Wrapping Process
