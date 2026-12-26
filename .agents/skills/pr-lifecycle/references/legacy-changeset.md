## Backfilling rows and converting legacy changesets

Run this from step 2 of the step contract (`.agents/skills/pr-lifecycle/SKILL.md` § _Step contract_) when the changeset has no rows, carries rows planned after Wrap, or is a legacy changeset.

- **Rows after Wrap** (PR, Checks and threads, Approve, Land — planned before the rows ended at
  Wrap) are deleted with their TODOs, from the changeset or, after the wrap, from the PR body;
  the summary says so. A pre-review obligation one of them carried is `/fix-pr` Step 7's work;
  an open `Plan page:` ready publish is made before the row is deleted (`/fix-pr` Step 0).
- **A legacy changeset** (no `Behaviour`, no workflow table, progress kept in `## Scope`,
  milestones, acceptance tests, a `## TODO` or `## Final Checklist`) is **converted** first:
  - **The pair.** `Behaviour` follows from `Type` where only one fits (Feature → adds, Bug Fix →
    changes, Refactor · Infra · Test Rebalance → preserves). It is written into the header with
    `(backfilled)`. A `Migration` or `Architecture Change`, or no `Type`, has no single answer.
    Then halt ⛔ asking for the pair (under `#yolo`, a deferred answer read from what the diff
    does to observable behaviour).
  - **The obligations.** Every checkbox moves under the row that does it, as a nested TODO, its
    state kept (`[~]` becomes `[ ]`): Scope deliverables, milestones and acceptance tests under
    the Green row, `## TODO` and Final Checklist items under the Wrap row (or under the row their
    text names). The old checkbox sections lose their boxes, so the rows stay the only progress
    record. Nothing is dropped. An item no row can own halts ⛔ naming it.
  - **The summary** lists the conversion under **Decided without review**: the pair, and the
    count of TODOs moved per row.
