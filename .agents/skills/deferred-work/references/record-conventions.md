# Deferred work — record conventions

Ownership, naming, lifecycle and the boundaries of the three records in `.agents/skills/deferred-work/SKILL.md`.

## Records have no index

Neither directory has an index. The directory listing **is** the index — an index file is a shared
append-point, so every branch that recorded a finding would edit the same lines and conflict on
merge. Same reason `docs/<area>/1-WIP/` and `{package}/docs/changesets/` have none.

**A TODO is owned by one package, and says which others it touches.** A code issue is per-package by
construction — it names a file. A deferral often is not: it can constrain two packages at once. The
owning package is the one the deferred work would land in, and every affected package is named in
the record's `**Packages:**` line. That line is load-bearing now rather than informational: Step 2b
finds a TODO filed under another package **only** by grepping for its own package names, so a
missing `**Packages:**` entry hides the item from the planner it was written for.

## A deferred answer is not a deferral of scope

A deferred answer is a decision that was made and built on,
waiting to be reviewed. It never stands in for the developer's consent to cut planned scope (the
four gates in `.agents/skills/deferred-work/SKILL.md` § _The rule that comes before every format_), which stays a ⛔ halt under `#yolo` too.

## Naming and lifecycle

Why the two naming conventions differ, since it looks like an inconsistency otherwise:

|           | Changeset TODO                                                                                             | Code issue                                                                                                                     |
| --------- | ---------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Filename  | `YYYY-MM-DD-<slug>.md`                                                                                     | `<category>-<file-slug>[-<symbol>].md`, **no date**                                                                            |
| Because   | a deferral is an **event** — it happened on a day, and a second deferral in the same area is a second file | a finding is a **standing property of the code** — re-running the analyzer must update the file that already names that symbol |
| Sorted by | the date prefix                                                                                            | category, then location                                                                                                        |

**A record exists only while its item is open.** All three are **deleted** when the item is fully
resolved: `git rm` the file in the commit that fixes it, say what closed it in that commit's message
and the PR body, and let git keep the history (`git log --diff-filter=D -- <path>`). There is no
`Resolved` state: a file in the directory is open work, so the directory listing is the open-items
list. A partly-addressed item stays, updated (`.agents/skills/deferred-work/references/rules.md`).

## What these records are not

| Not this                   | That is                                                                                                                                                                     |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| the TODO record            | `/tech-backlog` — GitHub issues labelled `tech-backlog`, for long-lived technical work nobody has planned. A TODO is a specific gap left by a specific changeset            |
| the TODO record            | an open TODO nested under a changeset's Green row — work `/green` **must** do once the implementation exists. Those are held, not deferred, and `/green` works through them |
| the TODO record            | `TODO(pr-<k>)` stub markers — a planning stub the owning stack node implements in its own `/green`                                                                          |
| the code-issue record      | `/analyze-clean-code` — the LLM heuristic pass at PR-wrap. Complementary; a code-issue file is tool-measured and carries numbers                                            |
| the deferred-answer record | **Decided without review** in a summary — a choice a review gate used to show (a cleanup, a split). A deferred answer is a question the developer would have been _asked_   |
| any record                 | a place to record something you have not told the developer about                                                                                                           |
