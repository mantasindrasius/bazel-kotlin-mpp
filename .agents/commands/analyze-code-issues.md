---
description: Run tool-backed code issue analysis (CRAP, coverage gaps, git hot-files, dead-code vs missing-tests) before restructuring
---

## Analyze Code Issues

Run the `/analyze-code-issues` procedure from `.agents/skills/analyze-code-issues/SKILL.md`, in order:

1. `.agents/skills/analyze-code-issues/SKILL.md` § _Analyze Code Issues_
2. `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _1. Identify the target_, § _1.5. Read the existing record first — this is a re-measurement, not a first look_
3. `.agents/skills/analyze-code-issues/references/target-and-scope.md` § _2. Pick the mode — full or PR-scoped_, § _3. Collect coverage from every test tier (full mode)_, § _4. Build the analysis toolchain (once per session)_
4. `.agents/skills/analyze-code-issues/references/targeting.md` § _5. Run targeting_, § _5b. Judged category: non-fluent tests_, § _6. Produce a targeting note_
5. `.agents/skills/analyze-code-issues/references/reconcile.md` § _7. Reconcile and persist — one file per issue, next to the package's dev docs_, § _7a. Reconcile against the record — never write before matching_
6. `.agents/skills/analyze-code-issues/references/reconcile.md` § _7b. Match a moved identity before concluding "new"_, § _7c. A finding that disappeared is not automatically fixed_, § _7d. A regression is a new file that cites the deleted one_, § _7e. A category change supersedes; it does not fork_, § _7f. Update means add detail — it never overwrites judgment_
7. `.agents/skills/analyze-code-issues/references/record-format.md` § _7g. File format_, § _7h. Report the reconciliation, not just the findings_
8. `.agents/skills/analyze-code-issues/SKILL.md` § _8. Hand off_
