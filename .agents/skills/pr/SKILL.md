---
name: pr
description: Prepare, update, and land pull requests, including branch hygiene and merge workflows. Use when the user wants help creating a PR, updating an existing PR, merging changes, splitting work across branches, splitting a PR into a stacked sequence, adding a new draft PR on top of a registered stack, preparing a stack to land (`/fix-pr-stack`), landing it (`/merge-pr-stack`), or cleaning up local branches.
---

# PR Workflow

Handle the branch and pull-request lifecycle cleanly: open, update and ready a PR, work its review
threads and checks, land it, and reorganize the branches around it. Each command's procedure lives
in a reference of this skill; the command file lists the sections to run.

## Workflow

1. Check branch and diff state.
   Understand what changed, what is staged, and whether the branch is appropriate for the requested action.

2. Prepare the update.
   Run the expected validation commands, compose a clean summary, and make sure the branch reflects the intended scope.

3. Create or update the PR.
   Use the repo’s normal PR flow without bypass flags or hidden shortcuts. Pick the command by the
   state the PR should be left in:

| Command      | Leaves the PR                                                           | Validation                                                                                                                                                                   | Wraps the docs                                                                                                                    |
| ------------ | ----------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `/pr`        | **ready for review** — opened ready, or the branch's draft turned ready | none of its own — on a planned branch the Wrap row (`/pr-wrap`) runs what its changeset plans; on an ad-hoc branch nothing, beyond fixing what a commit or push hook rejects | yes: on a planned branch it runs the Wrap row (`/pr-wrap`) first; readies nothing while a `1-WIP/` document of the branch remains |
| `/draft-pr`  | draft — fast, every check skipped                                       | none, by design                                                                                                                                                              | no — the changeset stays in `1-WIP/`                                                                                              |
| `/update-pr` | as it was — pushes new commits, never changes draft or ready            | the changed-files lint                                                                                                                                                       | no                                                                                                                                |

4. Land or reorganize the work.
   When asked, merge carefully, split branch contents intentionally, split a PR into a stacked
   sequence (`/split-pr-to-stack`), add a draft PR on top of a registered stack (`/add-to-pr-stack`),
   or clean up branches that are no longer needed.

## Branches — read and run

Read and run the reference that holds the branch the request takes. Every file sits in
`.agents/skills/pr/references/`.

| When the request is                                                                                    | Read and run                                             |
| ------------------------------------------------------------------------------------------------------ | -------------------------------------------------------- |
| a ready-for-review PR (opened ready, or the draft turned ready), wrapped first on a planned branch     | `.agents/skills/pr/references/pr.md`                     |
| a draft PR, checks skipped, no wrap                                                                    | `.agents/skills/pr/references/draft-pr.md`               |
| a push to the existing PR, its draft/ready state unchanged                                             | `.agents/skills/pr/references/update-pr.md`              |
| the latest of a branch's actual base merged into it (base-aware merge; not master-locked)              | `.agents/skills/pr/references/merge.md`                  |
| a stacked branch repointed onto master after its predecessor lands                                     | `.agents/skills/pr/references/repoint.md`                |
| a PR squash-landed to master, or folded into its base PR (detects the stacked-base ambiguity and asks) | `.agents/skills/pr/references/squash-pr.md`              |
| a new branch based on a referenced branch or PR, no PR opened                                          | `.agents/skills/pr/references/follow-up-branch.md`       |
| sibling branches split from current work, typically both off master                                    | `.agents/skills/pr/references/split-branch.md`           |
| local branches already pushed, removed                                                                 | `.agents/skills/pr/references/cleanup-local-branches.md` |
| unpushed work saved to the remote and the worktree cleared                                             | `.agents/skills/pr/references/abandon-worktree.md`       |
| review threads and failing checks of a PR worked to green (`/fix-pr`)                                  | `.agents/skills/pr/references/fix-pr.md`                 |
| a PR about to get `#skipreview`, merge, or a "ready to land" report                                    | `.agents/skills/pr/references/pr-gate.md`                |
| a comment or reply posted on the user's behalf                                                         | `.agents/skills/pr/references/agent-comments.md`         |
| git usage practices and repository integrity                                                           | `.agents/skills/pr/references/git-usage.md`              |

The stack commands have their own procedures in the `pr-stack` skill: `/add-to-pr-stack`
(`.agents/commands/add-to-pr-stack.md`, a new draft PR at the tail of a registered stack),
`/fix-pr-stack` (`.agents/commands/fix-pr-stack.md`, rebase, comment sweep and local-gated fixes
before landing), `/merge-pr-stack` (`.agents/commands/merge-pr-stack.md`, land a whole registered
stack bottom-up — async merge, GitHub restacks), `/split-pr-to-stack`
(`.agents/commands/split-pr-to-stack.md`, split one PR into a stacked sequence; `A→B→C` →
`A→B1→B2→C`).

## Stacked PRs

For any stacked-PR work — planning a stack, splitting an existing PR into stacked slices,
implementing one of its PRs, rebasing a single stack branch, keeping a branch current with its base,
repointing after a predecessor lands, squash-landing, preparing a stack to land (`/fix-pr-stack`)
then landing it (`/merge-pr-stack`), branching a follow-up
off an open PR, or adding a new draft PR on top of a registered stack — use the **`pr-stack` skill**
(`.agents/skills/pr-stack/SKILL.md`). It is the shared model behind `/plan-pr-stack`,
`/add-to-pr-stack`, `/split-pr-to-stack`, `/pr-stack-rebase`, `/fix-pr-stack`, `/merge-pr-stack`, `/green`,
`/validate-changes`, `/merge`, `/repoint`, `/squash-pr`, and `/follow-up-branch`.

Inside a stack, each PR is implemented in its own worktree, in the order its changeset's
`[wf]` rows set. `/pr-wrap` runs the `/validate-changes` procedure itself, and both
**always** run `/pr-stack-rebase` (this branch only — never `gh stack sync` from a per-PR worktree)
**before any code diff**, not only when the base has visibly moved.

## The `## Workflow` rows this skill's commands own

`/pr-wrap` (the `code-cleaning` skill) owns **Wrap**, the last row, under
`.agents/skills/pr-lifecycle/SKILL.md`; opening the PR ready, or `gh pr ready` on the draft, is its
closing act, through `/pr`'s _Open ready_ procedure
(`.agents/skills/pr/references/pr.md` § _Open ready_). `/pr` owns no row: on a planned branch it runs
the Wrap row, on an ad-hoc branch it opens the PR ready on its own. `/fix-pr` is a post-wrap
procedure with no row and no TODO (`pr-lifecycle` skill § _Post-wrap_); reacting to and replying on review threads is
`/fix-pr`'s own work.

## Guardrails

- Never use `--no-verify`.
- Keep destructive branch actions explicit and intentional.
