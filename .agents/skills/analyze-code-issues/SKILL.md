---
name: analyze-code-issues
description: Run tool-backed code issue analysis before restructuring — CRAP scoring, coverage gaps, git hot-files, type-escape density, and dead-code vs missing-tests classification via @wix/code-analysis, for TypeScript, Rust and Python. Reads the package's existing `<package-dir>/docs/code-issues/` record first and reconciles every finding against it — updating, renaming a moved issue, recording a regression, deleting the record of what is genuinely fixed — so re-analysis never duplicates. Use when planning a restructure, choosing refactor targets, re-measuring a package already analyzed, or when the user asks how to run CRAP analysis, find high-risk untested code, detect unused code, or measure how much `any` / `Any` a package carries.
---

# Analyze Code Issues

Tool-backed targeting pass that feeds [`code-restructuring`](../code-restructuring/SKILL.md). Complements `/analyze-clean-code` (LLM heuristic at PR-wrap); does not replace it.

## When to use

- Before `code-restructuring` step 1.5 (mandatory prerequisite)
- From `/pr-wrap` 7.6a — PR-scoped unless the changeset plans the full analysis (step 2)
- When choosing which files/modules to split first
- When the user asks about CRAP, coverage gaps, unused code, or churn-heavy hotspots

**Two outputs, both required:**

1. A **targeting note** for the developer — top CRAP, coverage gaps, hot files, oversized files,
   type escapes, and the intersections.
2. A **reconciled record**, one file per verified finding, in
   `<package-dir>/docs/code-issues/<category>-<slug>.md`. `**Verified by hand**` is mandatory —
   an unverified analyzer row is a lead, not an issue, and must not be filed as one.

**Most runs are not the first run.** Read the existing record before running anything (step 1.5), then
match every finding against it before writing (step 7a) — **duplicate issue files are the failure mode
this reconciliation exists to prevent**.

## Workflow

Run the steps in order.

| Step                                                  | Read and run                                                                                                                                             |
| ----------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Identify the target                                | `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _1. Identify the target_                                                           |
| 1.5. Read the existing record first                   | `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _1.5. Read the existing record first — this is a re-measurement, not a first look_ |
| 2. Pick the mode — full or PR-scoped                  | `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _2. Pick the mode — full or PR-scoped_                                             |
| 3. Collect coverage from every test tier (full mode)  | `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _3. Collect coverage from every test tier (full mode)_                             |
| 4. Build the analysis toolchain                       | `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _4. Build the analysis toolchain (once per session)_                               |
| 5. Run targeting                                      | `.agents/skills/analyze-code-issues/references/targeting.md` § _5. Run targeting_                                                                        |
| 5b. Judged category: non-fluent tests (when in scope) | `.agents/skills/analyze-code-issues/references/targeting.md` § _5b. Judged category: non-fluent tests_                                                   |
| 6. Produce a targeting note                           | `.agents/skills/analyze-code-issues/references/targeting.md` § _6. Produce a targeting note_; for a type-escape report, § _Reading a type-escape report_ |
| 7. Reconcile and persist                              | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7. Reconcile and persist — one file per issue, next to the package's dev docs_           |
| 7a. Reconcile against the record                      | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7a. Reconcile against the record — never write before matching_                          |
| 7b. Match a moved identity                            | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7b. Match a moved identity before concluding "new"_                                      |
| 7c. A finding that disappeared                        | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7c. A finding that disappeared is not automatically fixed_                               |
| 7d. A regression                                      | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7d. A regression is a new file that cites the deleted one_                               |
| 7e. A category change                                 | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7e. A category change supersedes; it does not fork_                                      |
| 7f. An update                                         | `.agents/skills/analyze-code-issues/references/reconcile.md` § _7f. Update means add detail — it never overwrites judgment_                              |
| 7g. File format                                       | `.agents/skills/analyze-code-issues/references/record-format.md` § _7g. File format_                                                                     |
| 7h. Report the reconciliation                         | `.agents/skills/analyze-code-issues/references/record-format.md` § _7h. Report the reconciliation, not just the findings_                                |
| 8. Hand off                                           | § _8. Hand off_, below                                                                                                                                   |

Looking up how CRAP is computed, or how a finding sorts into dead code, missing tests or test-only:
`.agents/skills/analyze-code-issues/references/classification.md` § _CRAP formula_ and § _Dead code vs missing tests_.

## 8. Hand off

Stop here. Do **not** start `code-restructuring` inside this skill.

- The **targeting note** goes to the developer, and into the restructure changeset when one follows.
- The **issue files** are now read by planning: `/plan-red` and `/plan-pr-stack` Step 2b scan every
  in-scope package's `<package-dir>/docs/code-issues/` and give each hit a verdict in the changeset's
  `## Prerequisites`. An issue marked `Restructure: required` becomes that changeset's
  **Restructure Prerequisite**, executed by `/green` before any implementation.

When this analysis runs as [`code-restructuring`](../code-restructuring/SKILL.md) step 1.5, the
targeting note goes into that restructure changeset and its Plan row carries on from here.

## References

- [`deferred-work` skill](../deferred-work/SKILL.md) — the bar for deferring, and how planning
  consumes these records
- [The code-issue record](../deferred-work/references/code-issue-record.md) — file format, identity
  rules, reconciliation contract
- the code-analysis tool the profile names (`.agents/profile/tooling.md` § _Code analysis_)
- the CRAP method's documentation (the profile's code-analysis tool, `.agents/profile/tooling.md` § _Code analysis_)
- the coverage method's documentation
