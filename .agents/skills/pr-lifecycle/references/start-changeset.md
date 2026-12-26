## Start a changeset

Every command that creates a changeset follows these steps and points here rather than restating
them. The sections themselves are specified in `references/changeset.md`.

1. **Classify the change.** The `(Type, Behaviour)` pair (`references/changeset.md` §1) picks the
   preset (`references/presets.md` § _Presets_) and the template: `references/restructure.md` for Refactor · preserves,
   `references/changeset.md` for every other kind.
2. **Place it.** `docs/<area>/1-WIP/YYYY-MM-DD-<slug>.md`, in the owning area's `1-WIP/`
   (`.agents/profile/layout.md` § _Docs areas_); a cross-area change lives with the owning product and references the others.
3. **Discovery first.** Write `<slug>-initial-discovery.md` from the exploration before the
   changeset (`references/initial-discovery.md`). The exploration reads each in-scope package's
   **planning instructions**, `{group}/{package}/docs/02-PLANNING.md`, when the file exists, and
   applies every instruction to the plan (`planning/references/dev-doc.md` § _Planning Instructions_).
   It also reads each **migration plan** that applies — named by a migration tag in the invocation
   (`#mh-deep-modules` → `docs/*/migrations/mh-deep-modules.md`), or by an in-scope
   `02-PLANNING.md` — and chooses the step this change takes
   (`planning/references/migration-plan.md`).
   **Then the open PRs**: unless the creating command already ran it for this scope, run the
   concurrent-PR check (`.agents/skills/pr-coordination/references/concurrent-prs.md`) and carry its result into `## Concurrent PRs` — every command that
   creates a changeset (`/requirements-change`, `/plan-test-rebalance`, `/code-restructuring`,
   `/plan-to-context`, …) reaches it through this step. (Local edit — concurrent PRs and living PR descriptions: `.agents/profile/local-edits.md`.)
4. **Header.** Title, `Date`, `Status: 🚧 In Progress`, `Type`, `Behaviour`, and `Complexity` with
   the signals that set it (`references/changeset.md` §1); `Migration` when a migration plan applies.
5. **`## Workflow`.** The preset's `[wf]` rows (`references/workflow-rows.md` § _Workflow rows_), adjusted to the change: the
   creating command's own row ⏳, rows the branch already holds ✅ with their evidence, rows that
   cannot apply ➖ with the reason — and under each row the plan-derived TODOs it will work
   through (milestones under Green, wrap-time obligations under Wrap).
6. **The body the template requires for the kind** — always `## Initial Discovery`, State A /
   State B / Delta and `## Verification`; `## Prerequisites` when the deferred-work cross-check
   found anything; `## Concurrent PRs` (step 3); `## Migration` with its decisions when a migration plan applies
   (`references/changeset.md` §8.5); `## Deferred Answers` once a `#yolo` run records one
   (`references/changeset-prerequisites.md` §13.5); `## Stack Context` for a stack node.
7. **Commit** the changeset and its companion with the creating row's work.
