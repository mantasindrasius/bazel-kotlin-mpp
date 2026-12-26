# Step 7 — reconcile and persist

## 7. Reconcile and persist — one file per issue, next to the package's dev docs

The targeting note is for the developer reading it now. The **record** is what planning reads months
later, and it lives with the package it describes. Reconciling this run's findings against the
existing record (7a–7e) comes **before** any file is written; one open file per symbol, ever.

```
<package-dir>/docs/code-issues/<category>-<file-slug>[-<symbol>].md
```

```
example/example-server/docs/code-issues/
  crap-doc-edit-service-apply-operations.md
  missing-tests-subasset-processing-service.md
  oversized-file-pdf-fill-flow-service.md
  type-escapes-asset-mapper.md
  dead-code-legacy-page-index.md
```

Categories mirror the sections above: `crap`, `missing-tests`, `dead-code`, `test-only`,
`oversized-file`, `type-escapes`, `hot-file`, `duplicate-tests`, `non-fluent-tests` (5b — identity
`(non-fluent-tests, <test file>, —)`).

**No date prefix, deliberately.** A code issue is a standing property of the code, not an event, so
re-running this skill must **find and update** the file that already names that symbol rather than
deposit a second copy of the same finding. The identity is `(category, file, symbol)` and the
filename encodes it.

**There is no index file.** The directory listing is the index; an index would be a shared
append-point that conflicts on every parallel branch.

### 7a. Reconcile against the record — never write before matching

Every finding this run produced is matched against the step-1.5 map **before** any file is written.
Duplicate issue files are the failure mode this step exists to prevent: two files describing the same
function, with different numbers and only one of them carrying the hand-verification note, and no way
for a later reader to tell which is current.

| The finding                                  | The record                                                           | Action                                                                                                              |
| -------------------------------------------- | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| present                                      | **no match**                                                         | **new file** — but only after 7b's moved-identity check says it is genuinely new                                    |
| present, numbers moved                       | open file matches                                                    | **update in place**: `Metrics`, a `Measurement history` row, and any new detail. Keep the file                      |
| present, numbers unchanged                   | open file matches                                                    | **touch the history only** — one row saying `unchanged`. Do not rewrite the prose; churn in this directory is noise |
| **absent** (tool no longer reports it)       | open file matches                                                    | **verify, then delete the file.** Confirm by hand that the code changed rather than the measurement — see 7c        |
| present                                      | no file, but `git log --diff-filter=D` shows a deleted record for it | **new file** citing the deleting commit (7d)                                                                        |
| present, **different category**, same symbol | a file for the old category                                          | **new file** for the new category, and **delete** the old one (7e)                                                  |

Say in the targeting note how many findings fell into each row. That count is the run's headline for
anyone who has seen the package before.

### 7b. Match a moved identity before concluding "new"

The identity is `(category, file, symbol)`, and **all three move**. A renamed file, a renamed symbol,
or a function relocated by a `/code-restructuring` run all present as "no match" to a filename lookup
— and filing a new file then leaves two records for one problem, the older one now pointing at a path
that no longer exists.

So before writing any new file, search the record by each part of the identity independently:

```bash
D=<group>/<package>/docs/code-issues
grep -rl 'applyOperations' "$D"                       # by symbol, wherever it now lives
grep -rl 'doc-edit-service' "$D"                      # by file stem, ignoring the path
grep -rn 'Location:' "$D" | grep -i 'edit'            # by neighbourhood
git log --follow --oneline -3 -- src/services/doc-edit-service.ts   # was this file renamed?
ls <group>/<package>/docs/changesets/ | tail -5       # did a restructure land recently?
```

A hit means **rename the existing file** to the new identity (`git mv`, so the history follows),
update its `Location`, and add a `**Moved:**` line saying where it came from and what moved it. It
does **not** mean a new file.

If the symbol is genuinely gone rather than moved, that is 7c, not a new file.

### 7c. A finding that disappeared is not automatically fixed

When the tool stops reporting something the record has open, **do not resolve it on that basis
alone.** The measurement can vanish for reasons that are not a fix, and each has a different answer:

| Why it vanished                                    | How to tell                                                 | Action                                                                                                                                                                             |
| -------------------------------------------------- | ----------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| The code was genuinely fixed                       | the symbol is there, the numbers are good                   | **`git rm` the file.** The commit message carries the new measurement and what closed it                                                                                           |
| A coverage tier that ran last time did not run now | step 3 recorded fewer tiers than the file's `Metrics` names | **leave open**, and add a history row saying the run was not comparable. Resolving here is the worst outcome this skill can produce: it retires a real gap on a weaker measurement |
| The symbol moved                                   | 7b's searches hit                                           | **rename the file**, keep it open                                                                                                                                                  |
| The symbol was deleted                             | no references anywhere                                      | **`git rm` the file**; the message says `code removed`                                                                                                                             |
| mypy / the authoritative pass could not run        | step 5 said so                                              | **leave open**; "not measured" is not "clean"                                                                                                                                      |

A resolved issue's file is **deleted**, so a directory listing is always the open set. History lives
in git (`git log --diff-filter=D -- <path>`).

### 7d. A regression is a new file that cites the deleted one

Fixed issues are deleted, so a returned issue finds no file. Before writing it as a first discovery,
check `git log --diff-filter=D --oneline -- '<package-dir>/docs/code-issues/<category>-<slug>*.md'`.
On a hit, write the new file with a `**Regressed:** <deleting commit> (<date>)` line and a line in
_Why it matters here_ on what let it back in, if the run can tell. The fact that it was fixed once
and came back **is** the finding. Still exactly one file per symbol.

### 7e. A category change supersedes; it does not fork

The same symbol can change category — a `missing-tests` symbol whose last production caller goes away
becomes `dead-code`; a `dead-code` symbol somebody wires up becomes `missing-tests`. Identity includes
the category, so this is a **new file** — but leaving the old one open would give the symbol two live
records that contradict each other.

Write the new file with `**Supersedes:** <old-filename> — <what changed>` and **delete** the old
one in the same commit. Exactly one file per symbol exists.

### 7f. Update means add detail — it never overwrites judgment

When updating an existing file, tool output replaces tool output. **Human content is appended to, not
replaced.** This is the rule that makes the record worth re-reading:

| Field                                          | On update                                                                                                                                                                                                   |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Metrics`, `Location`, `Detected` tooling line | **overwrite** with the current run's values                                                                                                                                                                 |
| `Measurement history`                          | **append a row.** Never rewrite or prune earlier rows — the trend is often the finding (a CRAP score climbing across three runs says the file is being actively made worse)                                 |
| `What the tool found`                          | rewrite to the current measurement                                                                                                                                                                          |
| `Verified by hand`                             | **append**, dated. Never delete an earlier verification: it records what the tool got wrong, which a fresh run cannot rediscover. If a new run contradicts it, add the contradiction and say which is right |
| `Why it matters here`, `What would close it`   | **refine** when the run learned something — a seam identified, a consumer found, a blind spot confirmed. Leave alone when it learned nothing                                                                |
| `Restructure:`                                 | change only with a stated reason. Flipping it to `required` makes the issue a planning prerequisite; flipping it away removes one                                                                           |
| Anything a developer wrote by hand             | leave it. If it is now wrong, add the correction next to it rather than deleting their reasoning                                                                                                            |

**A run that learned nothing new writes nothing but a history row.** Rewriting prose to say the same
thing differently is churn a reviewer has to read and cannot verify, and it buries the one file that
did change.
