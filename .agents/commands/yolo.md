---
description: Run every [wf] row of the changeset in order, unattended, until all are done or one halts, then post skipreview once every gate holds so the PR is ready to merge. Lands it only with merge intent in the invocation (automerge), never past a failing check, optional ones included - waits for stack predecessors first, then posts automerge (ordinary PR) or merges through merge-async (registered stack)
---

## YOLO — every `[wf]` row, then `#skipreview` [→ `#automerge` | `merge-async`]

Follow the step contract in `.agents/skills/pr-lifecycle/SKILL.md` § _Step contract_. Run the `/yolo` procedure, in order:

1. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _YOLO_
2. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _The loop_
3. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Decisions the invocation hands to the agent_
4. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_
5. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _After the rows — post-wrap_, with `.agents/skills/pr-lifecycle/references/runners.md` § _Post-wrap_
6. `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Cursor agent offload_
7. `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Approve_
8. `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_
9. `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Report_
10. `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Rules_
