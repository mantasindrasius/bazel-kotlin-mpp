# Changeset template — prerequisites, debt, decisions (§§ 2.5, 12–14)

Sections of the changeset template (`.agents/skills/pr-lifecycle/references/changeset.md`) that record deferred work, debt, decisions and deferred answers.

#### 2.5. Prerequisites — Deferred TODOs, Code Issues, Open Deferred Answers, and Restructures

**Required when planning-phase Step 2b found anything relevant; omitted entirely when it did not.**
An empty heading is noise. Placed directly after Initial Discovery, because it governs what happens
_before_ the rest of the changeset can be executed.

Canonical rules, formats and verdict definitions: the
[`deferred-work` skill](../../deferred-work/SKILL.md).

```markdown
## Prerequisites

### Deferred TODOs

Paths are repo-relative — a record lives in the docs of the package it describes.

| Item                                                                        | Verdict     | Disposition                                                                                                                                 | Outcome                |
| --------------------------------------------------------------------------- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| `example/example-server/docs/todo/2026-08-14-analyzer-fallback-deferred.md` | ⛔ Blocking | The fallback this changeset must remove is the one that item records. Fixed here — see Scope                                                | _(filled by `/green`)_ |
| `example/example-server/docs/todo/2026-07-02-subasset-revision-guard.md`    | ⚠ During    | This change writes `pageNumber` on the same path. Must not widen the lost-update window; the write stays inside the existing revision check | _(filled by `/green`)_ |
| `example/example-api/docs/todo/2026-06-30-proto-republish.md`               | ℹ Answered  | The generated API types shipped on 2026-08-01; the boundary cast this item asks about can go                                                   | _(filled by `/green`)_ |

### Code Issues

| Issue                                                                                  | Verdict     | Disposition                                                                                           | Outcome                |
| -------------------------------------------------------------------------------------- | ----------- | ----------------------------------------------------------------------------------------------------- | ---------------------- |
| `example/example-server/docs/code-issues/oversized-file-pdf-fill-flow-service.md`      | ⛔ Blocking | 940 lines, and this changeset's implementation lands inside it. Restructure prerequisite below        | _(filled by `/green`)_ |
| `example/example-server/docs/code-issues/missing-tests-subasset-processing-service.md` | ⚠ During    | `splitSubassets` is entered by no tier. This changeset's acceptance tests cover it — see Testing Plan | _(filled by `/green`)_ |
| `example/example-server/docs/code-issues/crap-asset-mapper.md`                         | — Unrelated | Same package, different call path. Recorded as considered; not fixed here                             | _(filled by `/green`)_ |

_(Scanned `example/example-server/docs/code-issues/` and `example/example-common/docs/code-issues/`.
`@acme/example-api` has no `<package-dir>/docs/code-issues/` — nobody has analyzed it, which is not the same as clean.)_

### Open Deferred Answers

Earlier `#yolo` decisions in this change's path that the developer has not reviewed yet
(`deferred-work` skill, `references/deferred-answer-record.md`).

| Record                                                                        | Verdict     | Disposition                                                                                                                                | Outcome                                            |
| ----------------------------------------------------------------------------- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------- |
| `example/example-inspector/docs/deferred-answers/2026-10-20-caption-store.md` | ⛔ Blocking | This change adds caption search on top of the sidecar store that record picked. Asked in this plan's interview: the developer confirmed it | _(filled by `/green`: confirmed → record deleted)_ |

### Restructure Prerequisite — executed BEFORE green

- `/code-restructuring` against `example/example-server` — tracked as the Green row's first
  TODO (`  - [ ] Restructure Prerequisite executed — fill-flow split`)
  - **Source**: `example/example-server/docs/code-issues/oversized-file-pdf-fill-flow-service.md`
    _(or `planner judgment — <the difficulty in this changeset it removes>`, approved by the
    developer at planning — see `planning-cross-check.md` § Softening the ground)_
  - **Code issues closed**: `example/example-server/docs/code-issues/oversized-file-pdf-fill-flow-service.md`
  - **Restructure changeset**: `docs/<area>/1-WIP/YYYY-MM-DD-fill-flow-split.md` (`Type: Refactor`, no
    PRD) — the path `/code-restructuring` writes at its step 4, reserved here. Planning names it; it
    does not write it
  - **Why before green**: this changeset implements inside `fillPdfFlow`; splitting it afterwards
    would re-touch every line the feature added and make the diff unreviewable
  - **Baseline carve-out**: green everywhere except this changeset's own planned red tests, listed
    by name in the restructure changeset's `## Baseline` as known-red
  - **Commit**: its own commit, landing before any implementation commit
```

**Purpose**: make the debt this change runs into visible at planning time, when the answer can still
be _sequence the work differently_ — rather than at `/green`, where the only options left are to work
around it, silently make it worse, or stop.

**The section has two halves and two authors.** `Verdict` and `Disposition` are **planning** output:
what the item is and what this changeset intends to do about it. `Outcome` is **`/green`** output
(step 3.5a): what it actually did, with the commit or `file:line` where the work landed.

That column is not bookkeeping. **This changeset is deleted at wrap**, so the Outcome column is the
only place the mapping from _this change_ to _that record_ is ever written — and it is what
`/pr-wrap` gates on and what `/wrap-context-docs` reads to decide which records to close, which to
update, and which to leave. An Outcome cell still blank at wrap is indistinguishable from work
nobody did, and wrap treats it that way.

Outcome vocabulary, one of four per row:

| Outcome          | Means                                                        | What happens to the record                                                   |
| ---------------- | ------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| ✅ **Resolved**  | the item is fully dealt with                                 | **deleted** (`git rm`) in the fixing commit; git keeps the history           |
| ◐ **Partly**     | measurably better, not closed                                | record **stays open**, updated with the new numbers and a narrowed remainder |
| ➖ **Unchanged** | a ⚠ during / — unrelated verdict honoured; nothing to change | record untouched                                                             |
| ⛔ **Deferred**  | intended here, not delivered                                 | a new TODO file, with a named blocker and recorded consent                   |

**Guidelines**:

- **Reference a record by its path in backticks, never a Markdown link.** Both trees are versioned
  together, so a link would resolve — but a code issue is _renamed_ when the symbol it names moves,
  and a resolved record is deleted. A link rots silently through either;
  a backticked repo-relative path reads as the identifier it is.
- A ⛔ **Blocking** item also earns a line in `## Scope`. It is work, not a note.
- Record — **Unrelated** verdicts sparingly, only where a reader would otherwise assume the item was
  missed. Do not pad the table.
- Say which `<package-dir>/docs/code-issues/` directories you scanned, and name the in-scope packages that have
  none. Absence means nobody ran `/analyze-code-issues`, not that the package is clean.
- **`/green` fills every Outcome cell; `/pr-wrap` refuses to wrap while one is blank.** A ◐ Partly is
  a legitimate outcome and often the honest one — a partial fix whose record is deleted as ✅ Resolved is
  worse than no fix recorded at all, because the next planner's Step 2b skips the item.
- The **Restructure Prerequisite** block is executable: `/green` step 0.5 runs it before writing any
  implementation, and it implements nothing itself. Every field above is required — the changeset
  path, the reason it must come first, the baseline carve-out, and that it is its own commit.
- **`Source` says where the restructure came from.** A code-issue path means a tool measured it.
  `planner judgment` means the planner proposed it to soften the ground for _this_ change and the
  developer approved — record the named difficulty it removes, because that is the only thing
  justifying a behaviour-preserving diff landing ahead of the feature. A restructure with neither
  has not been agreed and does not belong in this section.
- **Planning reserves the restructure changeset's path; it does not write the document.** That is
  `/code-restructuring` step 4, which needs the seam analysis to exist first. Naming the path here is
  what lets `/green` find the work without re-deriving it.
- In a **PR stack**, a restructure that spans more than one node is not this section's business —
  it becomes its own node or a prerequisite PR, and each affected node instead carries
  `## Inherited Restructure — expect rewrite`. See the `pr-stack` and `deferred-work` skills.

#### 12. Technical Debt & Production Readiness

```markdown
## Technical Debt & Production Readiness

Track gaps and technical debt introduced:

- Performance optimization needed in X
- Error handling incomplete in Y
- Documentation update needed for Z
```

**Purpose**: Track production readiness gaps discovered during implementation.

**Guidelines**:

- Add items as discovered during development; each one to address is also a TODO under the row
  that addresses it, ticked when done
- Updated by `@prod-ready`
- **A TODO still open when the PR is wrapped is a deferral**, and a deferral of planned scope
  needs a `<package-dir>/docs/todo/` file with a named blocker, refuted alternatives and the developer's
  recorded consent. Link the file from the TODO. Leaving it open with no record is a
  silent scope cut — see the [`deferred-work` skill](../../deferred-work/SKILL.md)

#### 13. Decisions & Trade-offs

```markdown
## Decisions & Trade-offs

Document technical decisions made during implementation:

- **Decision 1**: Why and what trade-offs
- **Decision 2**: Alternatives considered
```

**Purpose**: Document architectural decisions and rationale.

**Guidelines**:

- Explain key technical decisions
- Document trade-offs and alternatives
- Provide context for future maintainers
- **Record a workflow the developer chose over the one this change's `Type` implies** — a feature
  planned without a PRD, a restructure planned with acceptance tests instead of a restructure layout, a
  verification rung below the one available. Name what was traded and that it was their call. This
  is what turns a missing artifact into a **choice**: without the line, `/validate-changes` reports
  it as a defect and the next reader re-opens a settled question

#### 13.5. Deferred Answers — the questions this change decided under `#yolo`

**Required when a run on this change wrote a deferred-answer record. Omitted entirely otherwise.**
Each command that writes a record (`behaviour-modifiers` skill, `.agents/skills/behaviour-modifiers/references/yolo.md`) adds its row
here in the same commit as the record. A supervisor's review updates the row when the asker pastes
it in.

```markdown
## Deferred Answers

| Record                                                                        | Kind      | Question                               | Asker's pick   | Supervisor                | Decision | Built on it                                            |
| ----------------------------------------------------------------------------- | --------- | -------------------------------------- | -------------- | ------------------------- | -------- | ------------------------------------------------------ |
| `example/example-inspector/docs/deferred-answers/2026-10-23-caption-store.md` | Technical | Where do user captions persist?        | b) dataset row | Refined → c) sidecar file | c)       | `src/captions/store.ts`, commit `abc1234`              |
| `docs/example/deferred-answers/2026-10-23-captions-empty-state.md`            | Product   | What does an empty captions list show? | a) hint text   | —                         | a)       | `CaptionsDialog.tsx`, acceptance test `captions-empty` |
```

**Purpose**: the record files outlive the changeset, which wrap deletes. This section is what ties
them to _this_ change while it is in flight, and it is what the wrap carries into the history
entries (`references/changeset-wrap.md` §17, `/wrap-context-docs` step 7c). It is also the source of the PR body's
`## Deferred answers` section.

**Guidelines**:

- One row per record, and never the record's content. The question is a few words, and the record
  holds the options and the reasoning
- Paths in backticks, never links. A record is deleted when the developer reviews it
- Not a substitute for **Decisions & Trade-offs**. A choice made with the developer, or one no one
  would have asked about, goes there. A row here is a question the developer _would_ have been asked

#### 14. Refactoring Needed

```markdown
## Refactoring Needed

Track code quality issues and refactoring opportunities discovered during development:

### From the Red step (Acceptance Test Creation)

- Issue: Description
- Issue: Description

### From @red (TDD Red Phase)

- Issue: Description
- Issue: Description

### From @validate-changes (Change Validation)

- Issue: Description
- Issue: Description

### From @validate-tests (Test Quality)

- Issue: Description
- Issue: Description

### From @prod-ready (Production Readiness)

- Issue: Description
- Issue: Description

### From @analyze-clean-code (Code Quality)

- Issue: Description
- Issue: Description

### From @refactor (Completed Refactorings)

- Refactoring: Description — done
- Refactoring: Description — done
```

**Purpose**: Central tracking of all refactoring needs discovered throughout development lifecycle.

**Guidelines**:

- Add issues as discovered by any rule
- Organize by source rule for traceability
- Each issue a refactor will address is also a TODO under the row that does it (usually Wrap);
  the bullet here keeps its detail
- Updated by: planning, TDD, coding review, testing review, and code-cleaning workflows as implementation progresses
