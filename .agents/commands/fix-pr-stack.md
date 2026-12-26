---
description: "Prepare a registered gh stack for landing: wait for CI and the review bot on each PR's current SHA, sweep comments (whole threads), assess TODOs and code issues the stack added and plan with the user to rescope existing PRs or add tail PRs, then bottom-up rebase and local-gated fixes — never wait for CI after pushing"
---

Run the `/fix-pr-stack` procedure. Load `.agents/skills/pr-stack/SKILL.md` first, then run, in order:

1. `.agents/skills/pr-stack/references/fix-stack.md` § _Fix PR Stack_ (what the command is, its gates), § _The reaction protocol_, § _Step 0: Preflight_
2. `.agents/skills/pr-stack/references/fix-stack.md` § _Wave 0: Wait for CI and the review bot on the current SHA — BEFORE any rebase_
3. `.agents/skills/pr-stack/references/fix-stack.md` § _Wave 1: Sweep the comments, validate them, react, and write the plan_, steps 1a, 1b, 1c
4. `.agents/skills/pr-stack/references/fix-stack-plan.md` § _1c-bis. Assess the TODOs and code issues this stack added_, then § _1d. Write the plan_, then § _1e. Gate on the plan, then proceed_
5. `.agents/skills/pr-stack/references/fix-stack-fixes.md` § _Wave 2: Fix pass — PR-by-PR, bottom-up, local gates only, no CI wait after push_
6. `.agents/skills/pr-stack/references/fix-stack-fixes.md` § _Final report (this command)_, § _Rules_, § _Related_
