---
description: Plan a PR streak - one effort split into several PRs that mixes one-off PRs (based on master, in no stack) with one or more registered gh stacks - in two passes, as /plan-pr-stack does for one stack. Nodes n1..nN are numbered across the whole streak exactly as pr-stack numbers them (green waves concatenated, blockers leading each wave); the placement rules decide which nodes share a stack (every unmerged dependency is an ancestor; join only what depends; one connected group, one linear stack); each stack gets a letter (a, b, c, ...) so a node reads n4 (stack b) and its title (#<slug> 4b/N), while a one-off node carries no letter. Every changeset carries the **Streak** header line. Ends with a cascade /pr-stack-rebase per stack
---


Run the `/plan-pr-streak` procedure. Load `.agents/skills/pr-stack/SKILL.md`, then `.agents/skills/pr-streak/SKILL.md`, then run `.agents/commands/plan-pr-stack.md` end to end with the changes in `.agents/skills/pr-streak/references/plan.md`, in order:

1. `.agents/skills/pr-streak/references/plan.md` § _Plan PR Streak_, § _Step 0 — preflight_
2. `.agents/skills/pr-streak/references/plan.md` § _Step 1 — the interview: two more questions, one changed_, over `.agents/skills/pr-stack/references/plan-pr-stack-interview.md` § _Step 1_
3. `.agents/skills/pr-streak/references/plan.md` § _Step 2 — analysis_, § _Step 3 — settle the plan_, over `.agents/skills/pr-stack/references/plan-pr-stack-analysis.md`, `plan-pr-stack-kinds.md` and `plan-pr-stack-pass1.md` § _Step 3_
4. `.agents/skills/pr-streak/references/plan.md` § _Pass 1 — per node, in streak order: branch, docs, PR_, § _Step 5 — pass 1 checkpoint_, over `.agents/skills/pr-stack/references/plan-pr-stack-pass1.md` § _Step 4_ and `plan-pr-stack-pass1-submit.md`
5. `.agents/skills/pr-streak/references/plan.md` § _Pass 2 — per node, in streak order: the red step its kind calls for_, § _Step 6h-streak_, over `.agents/skills/pr-stack/references/plan-pr-stack-pass2.md` and `plan-pr-stack-red-steps.md`
6. `.agents/skills/pr-streak/references/plan.md` § _Completion gate_, over `.agents/skills/pr-stack/references/plan-pr-stack-completion.md`

Throughout: `.agents/skills/pr-streak/references/plan.md` § _Rules_ and `.agents/skills/pr-stack/references/plan-pr-stack-rules.md` § _Rules_.
