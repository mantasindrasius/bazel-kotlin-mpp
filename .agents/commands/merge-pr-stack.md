---
description: 'Land every PR of a registered gh stack: CI-gated bottom-up async squash merge, review-gate comment, restack repair, and the TODO reckoning — after /fix-pr-stack has already rebased, swept comments, and pushed local-gated fixes'
---

> **PR streak** — when this stack is one unit of a streak (one-off PRs and several stacks as one effort, nodes numbered across the streak, each stack lettered `a`, `b`, …), run `/merge-pr-streak` instead; it runs `/fix-pr-stack` and this procedure per stack, and lands the one-off PRs on their own. See `.agents/skills/pr-streak/SKILL.md` (local edit — `.agents/profile/local-edits.md`).

Run the `/merge-pr-stack` procedure. Load `.agents/skills/pr-stack/SKILL.md` first, then run, in order:

1. `.agents/skills/pr-stack/references/merge-stack.md` § _Merge PR Stack_ (what the command is, its gates), § _Stay until merged_, § _Why this is not gh pr merge in a loop_
2. `.agents/skills/pr-stack/references/merge-stack.md` § _Step 0: Preflight_
3. `.agents/skills/pr-stack/references/merge-stack-wave.md` § _Wave 3: Merge — PR-by-PR, bottom-up, CI-gated_
4. `.agents/skills/pr-stack/references/merge-stack-wave.md` § _Wave 4: Reckon the deferred work — after the last merge_
5. `.agents/skills/pr-stack/references/merge-stack-wave.md` § _Final report_
6. `.agents/skills/pr-stack/references/merge-stack.md` § _Rules_, § _Related_
