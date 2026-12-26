# Steps 7g–7h — file format and the reconciliation report

### 7g. File format

Full template and field semantics: the [`deferred-work` skill](../../deferred-work/SKILL.md).

```markdown
# <category>: <symbol or file>

**Location:** `src/services/pdf-edit-service.ts:412` — `applyOperations`
**Category:** CRAP
**Detected:** YYYY-MM-DD by `code-analysis issues --path example/example-server`
**Metrics:** CRAP 2704 · complexity 52 · coverage 4% (unit+it+e2e merged) · 780 lines
**Restructure:** required — `split_file` + `extract_method`, `/code-restructuring` territory
**Status:** Open
<!-- optional, only when they apply -->

**Moved:** was `src/pdf-edit-service.ts` — relocated by the fill-flow split (PR #2231)
**Supersedes:** `missing-tests-apply-operations.md` — last production caller went away
**Regressed:** 4f2c9e1 (2026-07-02, PR #2104 deleted the record)

## Measurement history

| Run        | CRAP | Complexity | Coverage | Lines | Tiers merged  | Note                        |
| ---------- | ---- | ---------- | -------- | ----- | ------------- | --------------------------- |
| 2026-06-14 | 1980 | 44         | 6%       | 610   | unit, it      | first detection             |
| 2026-08-01 | 2704 | 52         | 4%       | 780   | unit, it, e2e | growing under active change |
| 2026-09-09 | 2704 | 52         | 4%       | 780   | unit, it, e2e | unchanged                   |

## What the tool found

## Why it matters here

## What would close it

## Verified by hand
```

The **`Measurement history`** table is what makes an updated file worth more than a fresh one: a
score climbing across three runs says the code is being actively made worse, and no single
measurement can say that. Append a row per run — including the runs that found nothing changed, and
including a run whose tiers were not comparable (say so in the note rather than leaving a gap that
reads like a clean measurement).

Three fields carry the weight:

- **`Metrics`** must name **which coverage tiers were merged**. A CRAP or missing-tests number from
  one tier is not a finding, and "not measured" is not "clean" — say which tiers had no coverage
  script (step 3).
- **`Restructure: required`** is what turns a note into a **prerequisite**: the restructure has to
  happen before new code lands on top of it, and a different skill executes it. Set it only where the
  fix is a `/code-restructuring` job (a split, an extraction, a move) rather than ordinary work
  (adding tests, deleting a dead symbol).
- **`Verified by hand`** is **mandatory before the file is written**. Every analyzer here has known
  blind spots — dynamic dispatch, package `exports`, importers in other packages, name-occurrence
  matching in Python and Rust. Confirm the finding and say what the tool got wrong. **An unverified
  finding is a lead, not an issue**, and must not be filed as one.

Write a file per finding you verified, not per row the tool printed. A hundred low-CRAP rows are a
table in the targeting note; they are not a hundred files.

**This directory is the one carve-out to "never modify `{package}/docs/` directly".** It is a
generated analysis record, not documentation of behaviour — the same standing `{package}/docs/changesets/`
has. Everything else under `{package}/docs/` still goes through the changeset workflow.

### 7h. Report the reconciliation, not just the findings

The run's summary says what happened to the **record**, because that is what a reader who has seen
this package before needs:

```
Code issues — example/example-server (12 open before this run)
  🆕 new           2   crap-fill-orchestrator, type-escapes-subasset-mapper
  📈 updated       3   crap-pdf-edit-service (1980 → 2704 over 3 runs), …
  ➖ unchanged     5   history row only
  ✅ deleted       1   missing-tests-page-index — covered by the new it suite (PR #2244); file removed
  ♻️ regressed     1   dead-code-legacy-loader — new file, cites the commit that deleted its record (2026-07-02)
  🔀 renamed       1   crap-apply-operations — moved by the fill-flow split
  ⚠️ not comparable 1  type-escapes-asset-mapper — mypy could not run; left open
```

Name explicitly anything **left open because the measurement was weaker than last time** — that is
the one case where a reader might otherwise assume the issue was cleared.
