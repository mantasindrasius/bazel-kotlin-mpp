---
name: code-cleaning
description: Refine implementation, clean up documentation progress, and wrap a change into its final ready-to-share state. Use when the main feature work is done and the user wants cleanup, context docs updated, or a PR-wrap style finish before review.
---

# Code Cleaning

Tighten the implementation and bring docs and finish-state workflow up to date.

The `refactor` behaviour is folded into this skill. On Cursor the `refactor` subagent
(`.cursor/agents/refactor.md`) still exists and remains the preferred way to apply fixes there;
elsewhere this skill carries the same behaviour directly.

## Workflow

1. Refine the implementation.
   Apply user feedback, remove rough edges, and address clean-code issues before handoff. Inside
   `/pr-wrap` that is every issue the validators report, Minor included.

2. Keep context docs current.
   Update in-progress documentation with actual implementation progress and decisions.

3. Perform wrap-up cleanup.
   Use the PR-wrap style finish when the change is already close and needs coordinated cleanup, validation, and final context updates.
   `/pr-wrap` owns the changeset's **Wrap** row (`.agents/skills/pr-lifecycle/SKILL.md`) and
   decides cleanups, file splits, code issues and TODO dispositions itself.

4. Finalize docs at the correct stage.
   Stable package docs should only be updated during the wrap/finalization step, not during early planning.
   `/wrap-context-docs` also deletes `{changeset-slug}-initial-discovery.md` next to the changeset —
   that file is planning evidence, not State B.
   Deleting the changeset deletes its `[wf]` rows too; `/pr-wrap` step 8 carries the rows, with their TODOs, into
   the wrap commit's message and the PR body. Wrap is the last row; nothing after it adds a row or a TODO.

## Branches — read and run the one the work reaches

Each command is a pointer list into these files; a procedure runs only the file its branch names.

| When                                                                                    | Read and run                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `/refine` — the user is not happy with the last output                                  | `.agents/skills/code-cleaning/references/refine.md` § _Refine Implementation_                                                                                                                                                                                                                                                                                                                                                                                      |
| `/update-context-docs` — progress and decisions into the in-progress docs               | `.agents/skills/code-cleaning/references/update-context-docs.md` § _Update Context Documentation_                                                                                                                                                                                                                                                                                                                                                                  |
| `/wrap-context-docs` — wrap a changeset, PRD or restructure into the stable docs        | `.agents/skills/code-cleaning/references/wrap-context-docs.md` § _Wrap Context Documentation_, then `.agents/skills/code-cleaning/references/wrap-context-docs-process.md` § _For Changesets_, then `.agents/skills/code-cleaning/references/wrap-context-docs-modes.md` § _Stack Mode_                                                                                                                                                                            |
| `/pr-wrap` — the Wrap row: validate, clean up, verify, wrap the docs, open the PR ready | `.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, then its steps across `.agents/skills/code-cleaning/references/pr-wrap-file-length.md` § 4, `.agents/skills/code-cleaning/references/pr-wrap-reconcile.md` § _7.4. Migration score_, `.agents/skills/code-cleaning/references/pr-wrap-review-bot-policy.md` § _7.7. Review bot policy_ and `.agents/skills/code-cleaning/references/pr-wrap-docs-and-ready.md` § _8. Update & Wrap Documentation_ |
| `/pr-wrap-offload` — the same validation in an external clone                           | `.agents/skills/code-cleaning/references/pr-wrap-offload.md` § _PR Wrap Offload - External Validation_                                                                                                                                                                                                                                                                                                                                                             |

## Guardrails

- Prefer small, justified cleanup over churn.
- Cleanups keep behaviour unchanged. A bug found while cleaning is reported and fixed separately,
  never folded into a cleanup.
- Keep the doc workflow aligned with repo rules.
