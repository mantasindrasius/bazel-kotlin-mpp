---
description: "/plan-pr-streak with /yolo-pr-stack's implementation pipeline bolted onto pass 2, over every unit of a PR streak (one-off PRs plus registered stacks, nodes n1..nN numbered across the whole streak, each stack lettered a, b, c, ...) - as soon as a node's planning rows are closed and its behaviour needs are met, whatever its unit, run its [wf] rows in an ephemeral worktree ([G] Green, [W] Wrap, [F] /fix-pr and Approve), each stage a subagent sized to the node. Lineage checks and cascades only on stacked nodes; a sweep node per stack; one TODO gate for the whole streak. One interview, then #yolo. Resumes a partly done streak from git, GitHub and CI. With automerge (merge intent) each stacked node lands through merge-async after its stack predecessors, each one-off node through the automerge comment; without it the streak lands through /merge-pr-streak"
---


Run the `/yolo-pr-streak` procedure. Load `.agents/skills/pr-stack/SKILL.md`, then `.agents/skills/pr-streak/SKILL.md`, then run `.agents/commands/yolo-pr-stack.md` end to end — with `.agents/commands/plan-pr-streak.md` in place of `/plan-pr-stack` — and the changes in `.agents/skills/pr-streak/references/yolo.md`, in order:

1. `.agents/skills/pr-streak/references/yolo.md` § _YOLO PR Streak_, § _The interview_
2. `.agents/skills/pr-streak/references/yolo.md` § _Resume mode_, over `.agents/skills/pr-stack/references/yolo-resume.md`
3. `.agents/skills/pr-stack/references/yolo-sizing.md` § _Sizing every subagent_, § _Announce the choice_
4. `.agents/skills/pr-streak/references/yolo.md` § _Dispatch — over the whole streak_, over `.agents/skills/pr-stack/references/yolo-pipeline-dispatch.md`
5. `.agents/skills/pr-streak/references/yolo.md` § _The pipeline, per node_, over `.agents/skills/pr-stack/references/yolo-pipeline-stages.md` and `yolo-cursor-offload.md`
6. `.agents/skills/pr-streak/references/yolo.md` § _The completion gate_, § _Landing_, § _What invoking `/yolo-pr-streak` decides_, over `.agents/skills/pr-stack/references/yolo-completion.md` and `yolo-sweep.md`
7. `.agents/skills/pr-streak/references/yolo.md` § _Final report_, over `.agents/skills/pr-stack/references/yolo-reports.md`
