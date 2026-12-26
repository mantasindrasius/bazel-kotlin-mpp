---
name: code-restructuring
description: Restructure code without writing any of it by hand — split an oversized file into modules, extract a method, move a symbol, rename across a codebase. Plans the split in plain language in its own Refactor changeset, then writes and executes a JSONL plan of named refactoring intents with `restructure`, which drives TypeScript's own language service, rust-analyzer and rope. Use whenever a change is a pure restructure rather than new behaviour.
---

# Code Restructuring

Restructuring by retyping code is slow, unreviewable, and risks silent behaviour changes. TypeScript,
Rust and Python all ship correct refactoring engines — the language service, rust-analyzer and rope;
this skill reaches them.

**The rule that shapes everything here: you never write the moved or extracted code.** You write a
plan of _intents_. `@wix/code-restructuring` resolves each intent through the language's own engine,
which produces every character of the result.

A restructure claims to preserve behaviour. That claim is only ever a **comparison between two
states**, so steps 1 and 7 — a green baseline before, the same green after — are not ceremony. Without
the "before" you have nothing to compare the "after" against, and cannot tell your split from
breakage that was already there.

Both the layout and that comparison live in a **changeset** (step 4) — `Type: Refactor`, no PRD, no
acceptance tests (`.agents/skills/pr-lifecycle/references/restructure.md`). It is
what a reviewer reads instead of a thousand-line diff, and it is what tells `/wrap-context-docs` the
narrow thing to do at the end: a changelog entry always, dev-doc edits only where the move made the
documentation false.

## Non-negotiables

- **Commands share one warm `restructure` instance per checkout.** It exits after 15 idle minutes;
  run `restructure daemon stop` in a worktree you are about to remove, and read its log (path in
  step 0) before anything else when a run stalls.
- **Migrate the touched test suites before the baseline** (step 1): the suites the plan changes
  beyond a mechanical edit, within the fluent bound, in test-only commits; after the baseline the
  tests change only mechanically. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)
- **A green baseline first, and the same green after** (steps 1 and 7). A red baseline **halts the
  row**, with one carve-out: running as another changeset's restructure prerequisite.
- **Run `/analyze-code-issues` first** (step 1.5) and read the target package's existing
  `<package-dir>/docs/code-issues/` records — some of the seams are already written down, with
  hand-verification notes. Close the ones this run resolves; file the ones it does not.
- **Never put code in a plan**, never declare a new file, and treat an unsupported operation as a
  hard error rather than a licence to retype by hand. Check the coverage table in
  `.agents/skills/code-restructuring/references/plan-schema.md` before planning against Rust or Python.
- **Delete the plan once it is applied** (step 8). It lives at
  `<source-package-dir>/restructure/<changeset-slug>/plan.jsonl` — under the package the code moves
  out of, never a new package's directory — only until the baseline is green again; a spent
  `plan.jsonl` never goes up for review and never reaches `master`.

## Workflow

Read and run `.agents/skills/code-restructuring/references/workflow-row.md` § _Workflow row_ first: the two rows this skill owns (**Plan**:
steps 1–4; **Restructure**: steps 0 and 5–8), their results, their Row TODOs and their halts. Then run
the steps in row order: 1 to 4 (Plan), then 0 and 5 to 8 (Restructure).

| Step                                                                        | Read and run                                                                                                                                                                                                             |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 0. Build the executor and find the binary (the Restructure row starts here) | `.agents/skills/code-restructuring/references/executor.md` § _0. Build the executor and find the binary_                                                                                                                 |
| 1. Establish a green baseline                                               | `.agents/skills/code-restructuring/references/baseline.md` § _1. Establish a green baseline — before touching anything_                                                                                                  |
| 1.5. Run code-issue analysis                                                | `.agents/skills/code-restructuring/references/baseline.md` § _1.5. Run code-issue analysis — before choosing seams_                                                                                                      |
| 2. Remove dead code first                                                   | `.agents/skills/code-restructuring/references/baseline.md` § _2. Remove dead code first — it is not yours to move_                                                                                                       |
| 3. Understand the shape before proposing a split                            | `.agents/skills/code-restructuring/references/shape.md` § _3. Understand the shape before proposing a split_                                                                                                             |
| 3.5. List the callers and the hand seams                                    | `.agents/skills/code-restructuring/references/shape.md` § _3.5 List the callers and the hand seams — what the plan will not reach_                                                                                       |
| 4. Write the changeset                                                      | `.agents/skills/code-restructuring/references/changeset.md` § _4. Write the changeset — the plan belongs in a document, in plain language_                                                                               |
| 5. Take the snapshot                                                        | `.agents/skills/code-restructuring/references/plan.md` § _5. Take the snapshot_                                                                                                                                          |
| 6. Write the plan from the layout                                           | `.agents/skills/code-restructuring/references/plan.md` § _6. Write the plan from the layout_; the operation vocabulary and the Rust/Python coverage table: `.agents/skills/code-restructuring/references/plan-schema.md` |
| 7. Check, dry run, correct, apply                                           | `.agents/skills/code-restructuring/references/apply.md` § _7. Check, dry run, correct, apply — then prove the baseline still holds_                                                                                      |
| 8. Close the changeset, then wrap it                                        | `.agents/skills/code-restructuring/references/close.md` § _8. Close the changeset, then wrap it_                                                                                                                         |

## Always in force

Read and run `.agents/skills/code-restructuring/references/rules.md` § _Rules_ before step 4, and keep it open to the end. The same file holds
the other limits, each a section to read and run when it applies:

- `.agents/skills/code-restructuring/references/rules.md` § _Python: forms rope can miss, and what to grep for_ — before planning against a `.py` file
- `.agents/skills/code-restructuring/references/rules.md` § _When this skill is the wrong tool_ — a split the vocabulary cannot express halts the row
- `.agents/skills/code-restructuring/references/rules.md` § _If you restructure by hand anyway_ — the fallback, once the row has halted

## Branches

| When                                                                        | Read and run                                                                                                                                                                                                                                                 |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Running as another changeset's restructure prerequisite (`/green` step 0.5) | `.agents/skills/code-restructuring/references/workflow-row.md` § _Workflow row_ (the last paragraph), then `.agents/skills/code-restructuring/references/baseline.md` § _1. Establish a green baseline — before touching anything_ (the known-red carve-out) |
| The request carries `#cursor-subagent`, `#composer`, `#glm` or `#coder`     | `.agents/skills/code-restructuring/references/workflow-row.md` § _Cursor agent offload_                                                                                                                                                                      |
| Looking for neighbouring commands and skills                                | `.agents/skills/code-restructuring/references/workflow-row.md` § _Related_                                                                                                                                                                                   |
