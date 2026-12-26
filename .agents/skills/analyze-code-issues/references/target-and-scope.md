# Steps 1–4 — target, record, mode, coverage, toolchain

## 1. Identify the target

Package directory (e.g. `example/pdf-native-parser`) or specific files. State scope in the output.

## 1.5. Read the existing record first — this is a re-measurement, not a first look

Before running anything, load what is already known about this package. Most runs of this skill are
the **second or fifth** run against the same code, and the value of the run is the _delta_: which
issues moved, which cleared, which are new. A run that ignores the record produces duplicates and
loses every hand-verification note somebody already paid for.

```bash
ls <package-dir>/docs/code-issues/ 2>/dev/null                  # the listing IS the index
grep -H 'Location:\|Status:\|Metrics:' <package-dir>/docs/code-issues/*.md
ls <package-dir>/docs/code-issues/   # every file is open
```

A file whose `**Status:**` begins `Resolved` (or `Closed`) predates delete-on-resolve, for example
from a branch cut before the migration. It is **not** open and must not be updated or reopened:
`git rm` it in the run's commit and say so in the reconciliation report.

Read every open file's `Location`, `Metrics` and `Verified by hand`. Build a small map — one row per
existing issue: `(category, file, symbol) → filename, last metrics, status`. That map is what step 7
reconciles against. If the directory does not exist, this is the package's first analysis: say so in
the targeting note, and expect every finding to be new.

## 2. Pick the mode — full or PR-scoped

Collecting coverage runs **every tier of the package**, e2e included. That is a whole-suite run, so it
happens only where a whole-suite measurement is the point
([`testing/references/test-scope.md`](../../testing/references/test-scope.md)):

| Mode          | When                                                                                                                                                                               | What runs                                                                                            | Categories                                                       |
| ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| **Full**      | invoked directly (`/analyze-code-issues`), `code-restructuring` step 1.5, or `/pr-wrap` 7.6a when the Wrap row carries the planned TODO _Full coverage and missing-tests analysis_ | steps 3–7, every coverage tier of the target package                                                 | all                                                              |
| **PR-scoped** | `/pr-wrap` 7.6a **without** that TODO                                                                                                                                              | no test run — skip step 3; steps 4, 5 (`hot-files`, `types`), 5b and 6 over the files the PR changed | `oversized-file`, `type-escapes`, `hot-file`, `non-fluent-tests` |

PR-scoped mode, from the package directory:

```bash
code-analysis issues --path . --coverage-dir "$(mktemp -d)" --top 50   # read ONLY "Hot files" and "Large source files"
code-analysis types --path <directory of the changed files>   # a directory only — a file path fails (ENOTDIR); keep the rows for the changed files
```

With no coverage, `issues` still prints its CRAP, coverage-gap, missing-tests and dead-code sections,
and they are wrong — every function reads as uncovered, so a live export can read as dead code.
**Ignore those sections**; keep the findings on the files the PR changed. `crap`, `missing-tests`,
`dead-code`, `test-only` and `duplicate-tests` are **not measured** in this mode. Say so in the
targeting note. In step 7 an open record of those categories is left open
with no history row: "not measured" is not "clean" (7c), and it is not a regression either.

Build the target first, either mode:

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)   # plus its workspace dependencies
```

Do not analyze a red tree. In full mode the step-3 coverage runs **are** the baseline — a tier that
fails stops the analysis; do not run the suite a second time without coverage. Record pass/fail
counts per tier.

## 3. Collect coverage from every test tier (full mode)

Missing-tests is only valid against the **full** suite. A function covered by e2e but missed by
unit is not a missing test. Vitest wipes `coverage/` at the start of each run, so a chained
`yarn coverage` keeps only the last tier — copy each tier aside, then pass every directory.

For the target package, run **every coverage script that exists**:

| Tier      | Typical script                       |
| --------- | ------------------------------------ |
| unit      | `test:unit:coverage`                 |
| it        | `test:it:coverage`                   |
| component | `test:component:coverage`            |
| e2e       | `test:e2e:coverage` / `coverage:e2e` |

Python/Rust packages with a single `coverage` script: that run _is_ the suite.

```bash
# TypeScript — copy aside between tiers (vitest cleans coverage/ on start)
the profile's per-tier coverage commands (`.agents/profile/commands.md` § *Test tiers*)
cp -a coverage coverage-unit
(covered above)
cp -a coverage coverage-it
(covered above)
cp -a coverage coverage-e2e

# Rust native tests (one run is the suite)
the profile's coverage command for the package

# Python (coverage.py via pytest — one run is the suite)
the profile's coverage command for the package
```

If a tier has no coverage script, say so in the targeting note. Do **not** treat its absence as
"fully tested".

Produces `coverage/per-test/*`, `coverage-final.json` (TS), `rust-coverage-final.json` (Rust),
`python-coverage-final.json` (Python) per directory.

Python is a **first-class language here**, not an afterthought: `@wix/code-analysis` registers a
`pythonLanguageProvider` supplying complexity (through the `source-metrics` binary's
`rustpython-parser` front end) and the coverage join, and `@wix/python-toolchain`'s pytest plugin
writes the per-test artifacts as `per-test/*.py.json`. CRAP, `issues`, `hot-files` and
`duplicate-tests` all cover Python.

## 4. Build the analysis toolchain (once per session)

```bash
the code-analysis tool's build (`.agents/profile/tooling.md` § *Code analysis*)
```
