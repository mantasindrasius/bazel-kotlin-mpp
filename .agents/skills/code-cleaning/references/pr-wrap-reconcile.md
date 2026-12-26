### 7.4. Migration score — under a migration plan, or editing a plan file

```bash
grep -m1 '^\*\*Migration\*\*' docs/*/1-WIP/<changeset>.md   # tag · level · budget · step — empty for a plan-file-only PR
mb=$(git merge-base "origin/$(gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || echo master)" HEAD)
git diff "$mb"..HEAD --name-only -- 'docs/*/migrations/'    # the plan files this PR edits, header or not
```

Skip this step only when the changeset has no `**Migration**` header line **and** the plan-file
diff above printed nothing. A plan-file-only PR is scored here too: its outcome is ✅ Compliant
with the correction named, and its traceability is repaired below. Otherwise the change was
planned under a migration plan (`.agents/skills/planning/references/migration-plan.md`), and this
step scores what the PR did to the architecture **before** 7.5 and 7.6 run, so that a missed step
is a TODO that 7.6 decides.

1. **Read the plan** the tag names (`docs/*/migrations/<name>.md`): its _Compliance_ rules, its
   _Micro-steps_ and _Steps_, and the changeset's `## Migration` section with its decisions. The
   tag comes from the `**Migration**` header line; when the changeset has none (the plan-file-only
   case above), take it from the plan file the diff touches — `git diff "$mb"..HEAD --name-only --
   'docs/*/migrations/'` names the path, and its file name without `.md` is the tag. Read
   the open PRs' claims again (`.agents/skills/planning/references/migration-plan.md` § _Parallel work_, item 3): when an earlier claim
   that is not stale names the same step or the same files, **halt the row ⛔** with the options
   there.
2. **Compliance.** Check every rule against `git diff "$mb"..HEAD`, with the command or guard test
   the rule names. A move against the plan is fixed **in place**, like a code issue this PR added
   (7.6a): the same discipline, then re-run steps 1–7 over the fix. If it does not close after two
   attempts, **halt the row ⛔** with what was tried.
3. **Score** — one outcome, Against first:

   | Outcome      | When                                                                   | Action                                                                                                                                                                                                                                                               |
   | ------------ | ---------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | ⛔ Against   | a rule still fails after step 2                                        | the halt above                                                                                                                                                                                                                                                       |
   | ⬆️ Advanced  | the planned step, or another step within the budget, is done           | at this step, mark the plan step ✅ with this PR's number in the plan file (a micro-step has no status), and update the plan's _Measures_ and any map row, compliance rule or step the work showed was wrong — the plan file is not edited for this PR anywhere else |
   | ➖ Held      | advance level: no step was in reach within the budget                  | write why: the steps in reach and why each was not in the budget                                                                                                                                                                                                     |
   | ⚠️ Missed    | advance level: a step was in reach within the budget and was not taken | write one TODO record per missed step, `**Category:** Missed migration step`, with the tag in `**Source:**` (`deferred-work/references/todo-record.md`)                                                                                                              |
   | ✅ Compliant | hold level: no rule fails                                              | write the rules checked — the hold level has no budget, so it cannot advance, hold or miss                                                                                                                                                                           |

   "In reach" uses the plan's step sizes, the budget in the header and the rules in
   `.agents/skills/planning/references/migration-plan.md` § _Budget_ — a step above the budget is never a miss.

4. **Record the score in the changeset.** Write the outcome and its evidence into the changeset's
   `### Score`, and correct any `### Decisions` row that the branch no longer matches
   (`— changed at wrap: <reason>`). Step 8 carries the whole `## Migration` section into the
   package history entry (`/wrap-context-docs` step 7d) and the PR body's `## Migration` section
   (`.agents/skills/planning/references/migration-plan.md` § _The wrap score_); the summary reports it.
5. **Make the PR traceable, and bring the plan up to date here.** The PR body must carry a
   `## Migration` section that names `#<name>` — at every level, with a step or without one, and
   also when the PR's only migration act was editing the plan file (which this step reaches even
   without a `**Migration**` header, per the skip rule above). The `#<name>` text in the body
   is the back-trace index (`gh pr list --state all --search '"#<name>" in:body'` reconstructs the
   migration's history), so when the body has no section, or a section without the tag, this step
   writes or completes it from the outcome above instead of letting the PR merge untraceable. When
   the changeset itself has no `## Migration` section (the plan-file-only case), create it here
   with the tag derived in step 1, the correction as a `### Decisions` row and the outcome as the
   `### Score` — `/wrap-context-docs` step 7d reads the changeset's section, not the PR body's, and
   skips the history entry when it is absent, so without this the deletion of the changeset loses
   the tag, the correction and the score from package history. This step is also the only point
   where the plan file is updated for this PR: the ✅, the _Measures_ that moved and the
   corrections are written here, not while the work ran — until now, the PR body's claim was the
   only migration tracking.

A ⚠️ Missed TODO is a TODO this PR added: step 7.6b lists and decides it like any other. On a stack
branch its decision is **Follow-up PR — the sweep node** (`.agents/skills/pr-stack/references/yolo-sweep.md` § _The sweep node_).

### 7.5. Reconcile the Deferred-Work Prerequisites — before wrapping

The changeset is about to be **deleted**. Its `## Prerequisites` section is the only place the
mapping from _this change_ to the records it addressed is written, so this is the last point at which
that knowledge can be moved. Load the `deferred-work` skill
(`.agents/skills/deferred-work/SKILL.md`). Both records live under the package they describe:
`<package-dir>/docs/todo/` and `<package-dir>/docs/code-issues/`.

If the changeset has no `## Prerequisites` section, skip this step.

**7.5a. Every Outcome cell must be filled.** `/green` step 3.5a fills them; this is the gate.

```bash
# rows whose Outcome cell is still the planning placeholder
grep -n 'filled by `/green`' docs/<area>/1-WIP/<changeset>.md
```

A blank or placeholder Outcome is **indistinguishable from work nobody did**, and wrap treats it that
way: determine what actually happened to that item, and fill it. Do not guess from the
diff — if you cannot tell, **halt the row ⛔** and name the item.

**7.5b. Check each record matches its Outcome.** The two can drift, because `/green` writes them in
separate steps and a later refactor pass may have moved the numbers again:

| Outcome says     | The record must say                                                                                                                                                                  | If it does not                                                                             |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------ |
| ✅ **Resolved**  | the file is **deleted** (`git rm`), its closing line and — for a code issue — the new measurement in the commit message                                                              | delete it now                                                                              |
| ◐ **Partly**     | still **open**, with the improved numbers as a `Measurement history` row (or a `**Progress:**` line for a TODO) and _What is left_ / _What would close it_ narrowed to the remainder | update it now                                                                              |
| ➖ **Unchanged** | untouched                                                                                                                                                                            | nothing to do                                                                              |
| ⛔ **Deferred**  | a TODO file exists with a named blocker and the developer's recorded decision (their answer to a ⛔ halt)                                                                            | **halt the row ⛔** — an unrecorded deferral is a silent scope cut, not a wrap-time detail |

**Re-measure before believing a ✅ on a code issue.** The refactor passes in steps 1–6 of this
command move exactly the numbers these records track — a file split in step 4 or a cleanup in step 5
can have closed an issue nobody credited, or brought back one whose record was deleted. Where it is cheap, re-run
the relevant `/analyze-code-issues` slice for the touched package and update the record's
`Measurement history`. Where it is not, say in the summary that the ✅ rests on green-phase numbers
rather than a re-measurement.

**A ◐ Partly is a legitimate wrap state and often the honest one.** A partial fix whose record is
deleted as ✅ Resolved is worse than no fix recorded at all: the next planner's Step 2b never sees the
remainder.

**7.5c. Delete exactly the records this PR resolved.** They live in
`<package-dir>/docs/{todo,code-issues}/`, not in `docs/<area>/1-WIP/` (which wrap empties). A ✅
Resolved row means its record is `git rm`'d in this PR. ◐ Partly and ➖ Unchanged records, and every
record the PR did not touch, stay. A ✅ row whose file is still present, or a deleted file whose row
is not ✅, is a failed step.

Report in the step-10 summary: per prerequisite, its Outcome and what happened to its record; every
record file touched; and anything left ◐ Partly or ⛔ Deferred, with a visual indicator.

### 7.6. Unresolved TODOs and code issues this PR added — decided here

**Before wrapping docs or marking ready**, every deferred-work record **this PR introduced or left
open** gets a decision. Code issues this PR added are **solved in place**; open TODO rows take this
command's own recommendation. Nothing waits for the developer: the table and every decision go into
the summary under **Decided without review**, and into the PR body. The developer did not see them
before the PR went up, so they have to be visible after.

Load the `deferred-work` skill (`.agents/skills/deferred-work/SKILL.md`).

```bash
base=$(gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || echo master)
git fetch origin "$base" --quiet
mb=$(git merge-base "origin/$base" HEAD)

# Records this PR added (new files) or edited, still open
git diff --name-only --diff-filter=A "$mb"..HEAD -- '*/docs/todo/*.md' '*/docs/code-issues/*.md'
git diff --name-only "$mb"..HEAD -- '*/docs/todo/*.md' '*/docs/code-issues/*.md'
```

**7.6a. Code issues: measured, then refactored away.** This PR leaves the code no worse than it
found it. That holds for an issue added in the implementation row just as much as one added here:
the gate runs over the whole PR range (`$mb..HEAD`), not over the last step. It is measured, not
judged from the diff.

1. **Analyze and persist.** Run `/analyze-code-issues` (`.agents/skills/analyze-code-issues/SKILL.md`)
   on every package this PR touched, in the mode its step 2 picks: **PR-scoped** (no test run —
   oversized files, type escapes, hot files, non-fluent suites, over the files this PR changed) by
   default; **full** (coverage merged across every tier, with CRAP, missing-tests, dead-code and
   test-only) only when the Wrap row carries the planned TODO _Full coverage and missing-tests
   analysis_. Never upgrade the mode on your own. Its step 7 **writes** the
   records to `<package-dir>/docs/code-issues/` in the record convention
   (`<category>-<file-slug>.md`, no date, `deferred-work/references/code-issue-record.md`),
   reconciling against what is there. The tool writes them; you do not hand-write a finding.
2. **Attribute each record**, using the diff against `$mb`:

   | Record                                                                                                                                                                  | Belongs to                                                                                                 | Action                                                                                                                                                               |
   | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | **added** since `$mb`, or its symbol is in a file this PR created or overlaps lines this PR added or changed — **including anything the implementation row introduced** | this PR                                                                                                    | **refactor it away now**                                                                                                                                             |
   | existed at `$mb` but its numbers got worse since                                                                                                                        | this PR                                                                                                    | **refactor it away now**                                                                                                                                             |
   | existed at `$mb`, on code this PR did not touch, same numbers                                                                                                           | pre-existing                                                                                               | leave the record as the analyzer wrote it and list it in the summary                                                                                                 |
   | `non-fluent-tests` on a suite that **existed at `$mb`** — added or updated now, even though this PR added tests to the file                                             | pre-existing (the legacy tests it scores were already there; step 2 already holds the PR's own tests to 8) | keep it, list it in the summary — it bubbles up to the stack's sweep or a softening node (`.agents/skills/testing/references/fluent-style.md` § _Migrating a suite_) |

3. **Refactor** each "this PR" record at its root: split the function or file, cover the branch at
   the tier the rhombus rule picks, remove the `any`, delete the dead code. Same discipline as step 5.
   Never use a suppression comment, a threshold tweak or an ignore list. Where the fix is a
   restructure, it goes through `/code-restructuring` with the same green before and after.
4. **Delete the record in the fixing commit.** Once the code is fixed, `git rm` its record in that
   commit and put the before → after numbers in the message. Never mark it `Resolved`, never leave it.
5. **Re-run** `/analyze-code-issues` on the touched slice, in the same mode. The gate passes only when it writes no
   record attributable to this PR, and
   `{ git diff --diff-filter=A --name-only "$mb" -- '*/docs/code-issues/*.md'; git ls-files -o --exclude-standard -- '*/docs/code-issues/*.md'; } | sort -u`
   is **empty** (the first half compares the working tree and index to `$mb`, the second finds
   untracked files; a record added and deleted inside the PR leaves no trace, which is the point) —
   bar `non-fluent-tests` records on suites that existed at `$mb`, which the row above attributes
   pre-existing. The check that applies the carve-out:

   ```bash
   # Records added since $mb that count against this PR — a non-fluent-tests record on a suite that
   # existed at $mb is pre-existing and is skipped. Must print nothing.
   { git diff --diff-filter=A --name-only "$mb" -- '*/docs/code-issues/*.md'
     git ls-files -o --exclude-standard -- '*/docs/code-issues/*.md'; } | sort -u | while read -r r; do
     case "$(basename "$r")" in non-fluent-tests-*)
       pkg=${r%/docs/code-issues/*}
       suite=$(sed -n 's/^\*\*Location:\*\* `\([^`]*\)`.*/\1/p' "$r")
       # a suite this PR renamed lives under its old path at $mb
       base=$(git diff -M --name-status "$mb" -- | awk -F'\t' -v n="$pkg/$suite" '$1 ~ /^R/ && $3 == n {print $2}')
       git cat-file -e "$mb:${base:-$pkg/$suite}" 2>/dev/null && continue ;;
     esac
     echo "$r"
   done
   ```

6. **Convergence:** if a record survives **two** refactor attempts, or a fix keeps creating another,
   **halt the row ⛔**. The record stays on the branch as the analyzer wrote it; **Result** says what
   was tried and why it would not close. A code issue this PR added is never filed as accepted debt
   to let the row finish.

**7.6b. TODO rows: the recommendation is the decision.** Build **one table**:

| Include                                            | How to find it                                                                                                              |
| -------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| TODO files this PR **created** that are still Open | new paths under `<package-dir>/docs/todo/` (a TODO file this PR created and also resolved is never listed — it was deleted) |
| Prerequisite rows left ◐ Partly or ⛔ Deferred     | step 7.5 — even if the file pre-existed, this PR owns the remainder                                                         |
| Unchecked changeset boxes with no TODO file        | a deferral that was never recorded — **halt the row ⛔**, do not wrap over it                                               |

Decide each row by its recommendation. **Recommend, do not just enumerate**: a small remainder
inside this PR's own files usually belongs in this PR; a remainder that would grow a reviewed diff
late, or that belongs to another stack node, usually belongs in a follow-up.

| Recommendation             | Effect on this command                                                                                                                                      |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Solve in this PR now**   | implement it here, then re-run steps 1–7.5 over the change. **At most once per run** — a second "solve now" becomes recorded debt                           |
| **Follow-up PR**           | write the plan pointer into the TODO file (`**Progress:**` / a one-line plan pointer — whether it is stacked or off `master` after this lands) and continue |
| **Leave as recorded debt** | continue, and mark the row ⚠️ accepted debt in the summary                                                                                                  |

An unrecorded deferral of **planned** scope is not a disposition choice: it is the skill's
planned-scope halt. `/fix-pr-stack` later reads the TODOs this step records.

**Do not bury this in the quality-score paragraph.** Lead the summary's **Decided without review**
with it when the table is non-empty:

```markdown
### Unresolved TODOs and code issues this PR added

| Kind       | Path                                  | What remains | Decision                                            |
| ---------- | ------------------------------------- | ------------ | --------------------------------------------------- |
| TODO       | `example/…/docs/todo/YYYY-MM-DD-….md` | …            | follow-up PR / ⚠️ recorded debt / solved in this PR |
| Code issue | `example/…/docs/code-issues/….md`     | CRAP 42 → 8  | solved in place (`abc1234`)                         |
```

If the table is **empty**, say so in one explicit line — _"This PR added no open TODOs or code
issues."_ — so silence cannot be mistaken for a skipped step.
