# The restructure changeset

A restructure's changeset follows `pr-lifecycle/references/changeset.md` — same location
(`docs/<area>/1-WIP/YYYY-MM-DD-<name>.md`), same lifecycle, same wrap. This page covers only where a
behaviour-preserving change fills a section differently from a feature. Anything not named here
follows `pr-lifecycle/references/changeset.md` unchanged.

The document exists to be read _instead of_ the diff. A twenty-file split is unreviewable after the
fact, so the layout, the seam order, the callers, the hand seams and the baseline all have to be on
paper before the executor runs. They are on paper in plain language: what moves, from where to where.
The operations that do it are the Restructure row's work.

## What differs from a feature changeset

| Section                                   | A restructure                                                                                                                                                                                                                                                                                                     |
| ----------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Initial Discovery**                     | Required. Companion `{slug}-initial-discovery.md` from steps 1–3 (LSP outline, reference queries, grep of callers, seam checks). Link it as the first content section after the header.                                                                                                                           |
| **Type**                                  | `Refactor`. Not `Feature`, even when the split is large.                                                                                                                                                                                                                                                          |
| **Related Feature Documentation**         | `None — behaviour-preserving restructure.` State it explicitly; do not go looking for a PRD to link, and do not write one.                                                                                                                                                                                        |
| **Summary**                               | What moves and what stays reachable. The reachability half is the part reviewers check.                                                                                                                                                                                                                           |
| **Background**                            | Why this file is a problem _now_ — size, the seam that exists, the class-member blind spot from step 2.                                                                                                                                                                                                           |
| **Scope**                                 | Plain deliverables, no checkboxes — their progress is the TODOs nested under the rows. Testing means the recorded baseline re-run at zero regressions. There are no acceptance tests (see the rule in `SKILL.md`).                                                                                                |
| **Technical Changes**                     | State A is the tree as it is, by line and symbol count. State B is the layout table. The Delta is the seam list in dependency order.                                                                                                                                                                              |
| **Callers**                               | Required. The files _outside_ the target that the restructure rewrites, per package — attribute-style and dotted-string references included — and whether a facade absorbs them. This is the blast radius, and it is not inferable from the layout. Its **Hand seams** table lists every edit no operation makes. |
| **Plan**                                  | Filled by the Restructure row. The Plan row writes the layout in plain language and no `plan.jsonl`; `code-restructuring` (`.agents/skills/code-restructuring/references/workflow-row.md` § _Workflow row_) says why, and the trade-off it accepts.                                                               |
| **Testing Plan**                          | Replaced by **Baseline**. There is no strategy to choose; there are numbers to match. When this restructure is another changeset's prerequisite, Baseline also carries a **Known-red** table — that changeset's planned failing tests, held out of the green requirement.                                         |
| **Code Issues Closed**                    | Required when the target package has a `<package-dir>/docs/code-issues/` directory. Which records this run resolves, and which open `Restructure: required` ones it deliberately leaves.                                                                                                                          |
| **Acceptance Tests**                      | Omitted.                                                                                                                                                                                                                                                                                                          |
| **Decisions & Trade-offs**                | Carries the outliers and refusals — a 780-line function no `move_symbol` shrinks, a member the vocabulary cannot reach, a facade kept for reflection. These are the developer's calls and they belong in writing.                                                                                                 |
| **Wrap TODOs** (formerly Final Checklist) | Required, not optional, derived at plan time, and nested under the Wrap row. See below.                                                                                                                                                                                                                           |

## Skeleton

```markdown
# Changeset: {What is being restructured}

**Date**: YYYY-MM-DD
**Status**: 🚧 In Progress
**Type**: Refactor
**Behaviour**: preserves
**Complexity**: 1–5 — <signals; scored per `pr-lifecycle/references/changeset.md` § Header Metadata>
**Streak**: `#<streak-slug>` · n<k> · stack `<letter>` | one-off — only on a node of a PR streak (`changeset.md` § Header Metadata; local edit § PR streaks)

## Workflow

- [wf 1] ⏳ `/code-restructuring` Plan — restructure changeset: layout, callers, hand seams; recorded baseline ·
  - [ ] Layout proposed in plain language, seam order fixed, callers and hand seams listed
  - [ ] Baseline recorded once, with coverage on
- [wf 2] ⬜ `/code-restructuring` Restructure — write `plan.jsonl`, check, dry-run, apply; baseline still green ·
  - [ ] Snapshot taken, `plan.jsonl` written from the layout
  - [ ] Check and dry run clean, the plan corrected where they failed
  - [ ] Plan applied, hand seams edited, per-seam checks green
  - [ ] Build and the recorded test scope back to the recorded numbers
  - [ ] the profile's changed-files lint (`.agents/profile/commands.md` § _Lint changed files_) and the target package's `type-check` clean
- [wf 3] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] {package}/docs/changesets/YYYY-MM-DD-short-description.md — write release-note file (see below)
  - [ ] {doc file, section} — {the statement the restructure made false → what it should say}

## Initial Discovery

Full codebase exploration that grounded this plan: [initial-discovery.md](./YYYY-MM-DD-<name>-initial-discovery.md).

State A below is distilled from that file. Do not duplicate grep traces or file dumps here.

## Affected Packages

- **@acme/{package}**: [README.md](...) — {one line: what a reader of these docs would notice}
  - {doc file} — {section}, or `no dev-doc change: the facade keeps every documented entry point`

## Target size

{One row for each target the restructure takes from or gives to: `| Target | Before | After | Treatment |`, as
`changeset.md` § _7.5. Target size_. A split because of the size limit adds what a one-line change in the moved code rebuilds before
and after, by `bazel query` and `bazel aquery`, and the open PRs that touch the moved files: `docs/architecture/flat-dependencies.md` § _Size_. (Local edit — size of a target: `.agents/profile/local-edits.md`.)}

## Edges that are not flat

{One row for each edge that is not flat in the code the restructure moves or changes: `| Edge | Code the work changes there | Treatment |`, as
`changeset.md` § _7.6. Edges that are not flat_, or `None`. Moving the code does not cut the edge; a cut that is this restructure's purpose names the
`:api` it goes through and the line of the allowlist it deletes: `docs/architecture/flat-dependencies.md` § _Edges that are not flat_. (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)}

## Binary size

{The debug sizes of the binaries and test binaries of the packages the restructure takes from or gives to, before and after, as
`changeset.md` § _7.7. Binary size_. No threshold yet. (Local edit — binary size: `.agents/profile/local-edits.md`.)}

## Related Feature Documentation

None — behaviour-preserving restructure. No PRD.

## Summary

{What moves, and what stays reachable from outside.}

## Background

{Why now: size, the seam, what step 2 turned up.}

## Scope

- **Plan**: layout proposed in plain language, seam order fixed, callers and hand seams listed
- **Apply**: `plan.jsonl` written from the layout, check and dry run clean, plan applied, hand seams
  edited, per-seam checks green
- **Baseline**: build and the recorded test scope back to the recorded numbers
- **Code Quality**: the profile's changed-files lint (`.agents/profile/commands.md` § _Lint changed files_) and the target package's `type-check` clean
- **Documentation**: the Wrap row's TODOs executed at wrap

## Technical Changes

### State A

| File                   | Lines | Symbols           |
| ---------------------- | ----- | ----------------- |
| `src/pdf/PdfHelper.ts` | 5193  | 69 static members |

### State B

| Module                          | Symbols | Projected lines | Crossing edges                 |
| ------------------------------- | ------- | --------------- | ------------------------------ |
| `helpers/svg-pdf-generation.ts` | 7       | ~350            | → `text-layout-pdfs`           |
| `helpers/text-layout-pdfs.ts`   | 8       | ~110            | → `svg-pdf-generation`         |
| `helpers/layer-test-pdf.ts`     | 1       | ~780            | ⚠ single function, over budget |

### Delta — seams in dependency order

1. `{symbols or file}` — from `{old path}` to `{new path}` — `{op}` — defines `{symbols}`
2. …

Definitions before their users; line order only breaks ties. Every file and symbol that moves is on
this list, in plain language — no anchors and no coordinates. The Restructure row writes
`plan.jsonl` from it (`code-restructuring` step 6).

## Callers

What the restructure rewrites outside the target:

|                    |                                                                                                                          |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------ |
| External importers | {n} files across {packages} — or _none, the seam is package-internal_                                                    |
| Facade             | `reexport: "glob"` on `{module}` / none (TypeScript has no facade operation) / one export line added by hand after apply |
| Consequence        | {no caller changes} / {n files in the diff, listed below}                                                                |

{List the caller files per package when there are few enough to read. Include the references no
reference query reports — attribute-style access through a parent package, dotted-string paths in
mocks, config and entry points, imports deferred inside a function. When the facade is a hand-added
export line, say whether it is the package's permanent public surface or scaffolding to be removed,
and by whom.}

### Hand seams

Every edit no operation makes, done by the Restructure row after the apply as its own visible change
(`code-restructuring` step 3.5):

| File     | What changes                            | Why no operation reaches it |
| -------- | --------------------------------------- | --------------------------- |
| `{file}` | `{"pkg.old.attr"}` → `{"pkg.new.attr"}` | dotted-string path          |

{_None_ is a complete answer — say so.}

## Visibility

Every widening the run reported, and what each one costs. Rust only — the assist rewrites what it
relocates to `pub(crate)`, and the backend puts back only what nothing outside the new module reaches.

| Item     | Was     | Is           | Why it had to widen           | Doc comment fixed   |
| -------- | ------- | ------------ | ----------------------------- | ------------------- |
| `{item}` | private | `pub(crate)` | {the reference that needs it} | {file:line, or n/a} |

{Zero widenings is the good answer and worth stating: every seam kept its private helpers with their
callers. Where an item did widen, say whether its privacy was enforcing an invariant — a field that
was private specifically to force mutations through one method is an invariant the compiler used to
hold and now only prose does, and the prose is usually now wrong.}

**Then the moved-line diff, which is a different check.** Normalise `pub(crate)` and whitespace away
and set-compare every moved line against `HEAD`; state how many lines differ and why each one does.
Run it _alongside_ the table above, never instead of it — normalising `pub(crate)` away is exactly
what hides the rows.

## Verification

**Method:** V2 — the recorded baseline below must still hold after `restructure apply`; nothing
observable changed, so there is no new behaviour to accept.
**Command:** `{the baseline gates, re-run}`
**Before / After:** the `## Baseline` table.

**Covers what moves?** {Name the suites that execute the code this plan moves, and what they assert —
the baseline's own coverage run is the evidence (it is run once, with coverage on; step 1).
A green baseline over code no test reaches verifies nothing — where there is a gap, the missing test
is written **first** (V1) and listed here, before the move.}

## Baseline

Recorded before any change (step 1), and the acceptance criterion for step 7:

| Gate                                      | Before                  | After |
| ----------------------------------------- | ----------------------- | ----- |
| `yarn build` — target package             | ✅                      |       |
| Tests — {scope chosen in step 1, and why} | {n} passed / {m} failed |       |
| `type-check` — target package             | ✅                      |       |

{Name any pre-existing failure here, so it cannot later read as a regression.}

### Known-red — planned tests of the changeset this restructure unblocks

{Only when this restructure is another changeset's `## Prerequisites` → _Restructure Prerequisite_.
That changeset has been through `/plan-red`, so the branch is red by design. List those tests by
name; every other suite is held to green, and anything red that is not listed here is a stop. After
the apply, each must still fail for the SAME reason — see `SKILL.md` step 1.}

| Test   | File   | Owning changeset                            | Fails because                |
| ------ | ------ | ------------------------------------------- | ---------------------------- |
| {name} | {path} | `docs/<area>/1-WIP/YYYY-MM-DD-<feature>.md` | {the missing implementation} |

## Code Issues Closed

{The `<package-dir>/docs/code-issues/` files this restructure resolves, and the open ones marked
`Restructure: required` in the target package that it deliberately does NOT touch — the second list
is a decision, not an omission, and it belongs in Decisions & Trade-offs too. Step 8 deletes
the files on the first list (`git rm`), with the new measurement in the commit message.}

| Issue                                     | Disposition                                                              |
| ----------------------------------------- | ------------------------------------------------------------------------ |
| `oversized-file-pdf-fill-flow-service.md` | Closed by this restructure — 940 → 4 files, max 210 lines                |
| `crap-asset-mapper.md`                    | Not touched — different call path, and no seam this vocabulary can reach |

## Plan

_(filled by the Restructure row)_ — the Plan row writes no `plan.jsonl`. The Restructure row writes it
to `{source-package-dir}/restructure/{changeset-slug}/plan.jsonl`, checks it, dry-runs it, corrects it
and applies it (`code-restructuring` steps 5–7).
{After apply (step 8): "{n} operations, applied in `{sha}`; plan deleted in the same commit." Name
each correction the check or the dry run forced. The plan is a build input — it is never on a branch
that is ready for review.}

## Decisions & Trade-offs

- **{Outlier or refusal}** — {what the tool cannot reach, and what was decided instead.}
```

## Deriving the Wrap TODOs

This section is the whole reason the changeset exists at wrap time, and it is filled in at **plan**
time — while both the old names and the new ones are in hand. After apply, the docs still say the old
thing (the executor never touches prose) and you would be reverse-engineering which of it was true.

**A restructure falsifies documentation of structure, and nothing else.** Behaviour did not change, so
prose describing behaviour is still correct. The four things that go stale:

1. **File and module maps** — a listing of what lives where.
2. **"Where to add X" instructions** — the file named is no longer the file.
3. **Surface listings** — a table of a class's members, when members left the class; a deep
   module's README API section (`Deep Exports` / `Shallow Exports`), when a symbol moved across its
   interface or an importer's path changed — a `### Deep-Module API` spec (`references/changeset.md` §8).
4. **Code examples and diagrams** — an import path or a file name that no longer resolves.

Find them mechanically, over every path and symbol the plan touches:

```bash
grep -rn -e '<MovedSymbol>' -e '<old/path>' \
  <pkg>/README.md <pkg>/AGENTS.md <pkg>/docs
```

Then triage each hit:

- **False after the restructure** → one Wrap-row TODO, named to the file and the section, saying what
  it should say. Not "update the docs".
- **Still true** → not an item. A facade that keeps `PdfHelper.convertSvgToPdf` reachable leaves a
  README example running exactly as written, and editing it anyway is churn.
- **Nothing false** → the only doc TODO is the changelog entry. This is a complete and common
  outcome; do not manufacture doc work to make the wrap look substantial.

Re-run the triage in step 8 against what actually landed. A refused seam or an added facade changes the
answer, and the Wrap TODOs are executed against the tree, not against the proposal.

## The changelog entry

Always written, as a **new file** in each affected package's `<package>/docs/changesets/YYYY-MM-DD-short-description.md` — or the package README's history where
the package has no `docs/`. Release-note style, past tense, and carrying the evidence:

```markdown
# `PdfHelper.ts` 5193 ➜ 278 lines

**Date:** 2026-08-21
**Type:** Refactor
**Packages:** @acme/doc-test-helpers

A facade over 20 modules under `src/pdf/helpers/`, grouped by what they build. `PdfHelper` stays a
class because `PdfHelperWithFormXObjects` copies its statics with `Object.getOwnPropertyNames` +
`getOwnPropertyDescriptor`, which depends on them being non-enumerable own properties — an object
literal would have read better and been silently wrong. Every moved body was sliced from the AST,
none retyped. Behaviour unchanged: 1270 tests green before and after, build green both sides.
```

Three things a reviewer looks for and should not have to derive: **what moved**, **what deliberately
did not**, and **the before/after numbers behind the no-behaviour-change claim**. A restructure
changelog entry that omits the numbers is asserting the thing it was supposed to demonstrate.
