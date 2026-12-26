---
description: Plan a stack of dependent PRs in two passes - interview each slice for its KIND (behaviour-adding / changing / preserving - feature, bugfix, migration, refactor, infra, test rebalance) and the verification method it can reach, group the PRs into green waves (wave 1 = startable immediately, wave k = unblocked once the waves below are green), derive the branch order from those waves with blockers leading each wave, then open every draft PR (including ground-softening / code-improvement nodes) with its changeset, discovery and - only where its kind warrants one - a PRD (commit 1), then revisit each PR bottom-up for the red step ITS kind calls for: stubs and failing tests for a feature, a reproduction for a bugfix, a plain-language layout and a baseline for a refactor, a recorded proof for a migration or infra node (commit 2) - and finish with a cascade /pr-stack-rebase. Every node carries a changeset and a mandatory ## Verification section; a code change with no way to tell whether it worked does not get a branch. Every PR this command opens is a stack member. Each node must stay mergeable to trunk without breaking
production or local dev (local dev data may break; production data only with explicit planning consent).
---

> **PR streak** — when this stack is one unit of a streak (one-off PRs and several stacks as one effort, nodes numbered across the streak, each stack lettered `a`, `b`, …), run `/plan-pr-streak` instead; it runs this procedure with the streak changes. See `.agents/skills/pr-streak/SKILL.md` (local edit — `.agents/profile/local-edits.md`).

Run the `/plan-pr-stack` procedure. Load `.agents/skills/pr-stack/SKILL.md` first, then run, in order, the sections below (all in `.agents/skills/pr-stack/references/`; the step map is `.agents/skills/pr-stack/references/plan-pr-stack-overview.md` § _Step map_):

1. `.agents/skills/pr-stack/references/plan-pr-stack-overview.md` § _Plan PR Stack_, § _Step 0_, § _Execution Flow_
2. `.agents/skills/pr-stack/references/plan-pr-stack-interview.md` § _Step 1_
3. `.agents/skills/pr-stack/references/plan-pr-stack-analysis.md` § _Step 2_, § _Step 2b_, § _Softening the ground_
4. `.agents/skills/pr-stack/references/plan-pr-stack-kinds.md` § _Node kinds_, § _The matrix is the default routing, not a gate_, § _Verification_, § _A systemic restructure / ground-softening node_
5. `.agents/skills/pr-stack/references/plan-pr-stack-pass1.md` § _Step 3_, § _Pass 1_, § _Step 4_ (4a–4c)
6. `.agents/skills/pr-stack/references/plan-pr-stack-pass1-submit.md` § _4d_, § _Step 5_
7. `.agents/skills/pr-stack/references/plan-pr-stack-pass2.md` § _Pass 2_, § _Step 6_ (6a–6c-route); the red step of the node's kind: `.agents/skills/pr-stack/references/plan-pr-stack-red-steps.md`; then `.agents/skills/pr-stack/references/plan-pr-stack-pass2.md` § _Step 6g_
8. `.agents/skills/pr-stack/references/plan-pr-stack-completion.md` § _Completion gate_, § _Step 6h_, § _Step 7_, § _Step 8_, § _Step 9_, § _Step 10_, § _Out-of-Scope Ideas_

Throughout: `.agents/skills/pr-stack/references/plan-pr-stack-rules.md` § _Rules_.
