# /draft-pr — a fast, reviewable draft PR

## What /draft-pr does

User wants a fast, reviewable **draft** pull request from the current changes. This command
**intentionally skips all validation** — no changed-files lint, no type-check, no test run, no
`/pr-wrap` or any wrap/validation workflow. The point is to get eyes on work-in-progress quickly; the
draft state signals the branch is not merge-ready.

**Not a `## Workflow` row.** A draft PR closes no `[wf]` row of the changeset and does not wrap —
leaving draft is what requires the wrap (`pr-lifecycle` skill § _Lifecycle_); the
changeset stays in `1-WIP`. Its Wrap row readies it, as the wrap's last act
(`.agents/skills/pr-lifecycle/SKILL.md` § _Lifecycle_) — `/pr` (or `/pr-wrap`) is how the developer
asks for that; `/update-pr` pushes to the draft and leaves it a draft.

**Do NOT** run linting, type-checking, tests, or validation steps, and do not block on failing or
unfinished checks. Skipping them is the purpose of this command — do not silently run them anyway.

## Steps

1. Review the current changes (`git status`, `git diff --stat`) and stage the files relevant to this
   work. Only include relevant files; if unrelated changes are present, ask the user before including
   them.
2. **Bring the context documentation up to date** before committing, by conducting the
   `update-context-docs` workflow (`.agents/commands/update-context-docs.md`): update the PRD (in
   `docs/{product-area}/1-WIP/`) if one exists, otherwise the feature doc; update the active
   changeset in `docs/<area>/1-WIP/` (the TODOs under its `[wf]` rows, status sections,
   test-result counts, implementation evidence) to reflect the current implementation state. This is
   documentation sync, **not** a validation gate — do not run tests/lint/type-check to satisfy it;
   just make the docs match reality (including honestly noting anything WIP or not-yet-passing). Stage
   the updated docs so the draft PR ships with current context documentation.
3. Commit with a clear Markdown summary of what changed and why (use the repo's standard commit
   trailer conventions).
4. Push to a remote branch (create one if needed — see branch selection below).
5. Create a **draft** PR with `gh pr create --draft`:
   - **Title**: use conventional format `<type>(<scope>): <what the PR delivers>` on one line,
     subject ≤ 100 characters, without planning or TDD phase labels
     (`.agents/skills/pr-stack/references/pr-titles.md` § _PR titles_ — GitHub turns the PR title
     into the squash commit message on `master`, and CI enforces it once the PR is marked ready).
   - **Body**: Markdown summarizing the scope and explicitly noting this is a WIP draft with checks
     skipped (use the repo's standard PR body trailer conventions). When the branch has a changeset,
     the body also carries its `## Workflow` section, rows with their TODOs
     (`pr-lifecycle` skill § _PR description_).
6. Return the PR URL to the user.

## Working branch selection

1. **If on main/master**: create a new branch first (`git checkout -b <feature-branch-name>`), commit
   there, and push with tracking (`git push -u origin <feature-branch-name>`). Never push master to a
   differently-named remote branch.
2. **If on a different, unrelated branch**: ask whether to use it or create a new one.
3. **If on a branch the user created for this work**: use it as-is.

## Guardrails

- Never use `--no-verify`.
- This is a **draft** — never mark it ready-for-review (that is `/pr`, which wraps first) and never merge it.
- Keep the commit scoped to relevant files only.
