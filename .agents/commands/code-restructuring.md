---
description: Restructure code without writing any of it by hand - split an oversized file, extract a method, move a symbol, rename across a codebase, via a reviewable plan of refactoring intents
---

## Code Restructuring

Run the `/code-restructuring` procedure from `.agents/skills/code-restructuring/SKILL.md`, in order:

1. `.agents/skills/code-restructuring/SKILL.md` § _Non-negotiables_
2. `.agents/skills/code-restructuring/references/workflow-row.md` § _Workflow row_
3. `.agents/skills/code-restructuring/references/rules.md` § _Rules_
4. `.agents/skills/code-restructuring/references/baseline.md` § _1. Establish a green baseline — before touching anything_
5. `.agents/skills/code-restructuring/references/baseline.md` § _1.5. Run code-issue analysis — before choosing seams_
6. `.agents/skills/code-restructuring/references/baseline.md` § _2. Remove dead code first — it is not yours to move_
7. `.agents/skills/code-restructuring/references/shape.md` § _3. Understand the shape before proposing a split_
8. `.agents/skills/code-restructuring/references/shape.md` § _3.5 List the callers and the hand seams — what the plan will not reach_
9. `.agents/skills/code-restructuring/references/changeset.md` § _4. Write the changeset — the plan belongs in a document, in plain language_
10. `.agents/skills/code-restructuring/references/executor.md` § _0. Build the executor and find the binary_
11. `.agents/skills/code-restructuring/references/plan.md` § _5. Take the snapshot_
12. `.agents/skills/code-restructuring/references/plan.md` § _6. Write the plan from the layout_
13. `.agents/skills/code-restructuring/references/apply.md` § _7. Check, dry run, correct, apply — then prove the baseline still holds_
14. `.agents/skills/code-restructuring/references/close.md` § _8. Close the changeset, then wrap it_

With `#cursor-subagent`, `#composer`, `#glm` or `#coder` in the request: `.agents/skills/code-restructuring/references/workflow-row.md` § _Cursor agent offload_
