---
description: 'Land every open PR of a PR streak, unit by unit in streak order: each registered stack through /fix-pr-stack then /merge-pr-stack (bottom-up, merge-async), each one-off PR through /fix-pr then /yolo Approve and Land (#automerge) - one confirmation for the whole streak, never past a failing or pending check, then one TODO reckoning for the streak'
---


Run the `/merge-pr-streak` procedure. Load `.agents/skills/pr-stack/SKILL.md`, then `.agents/skills/pr-streak/SKILL.md`, then run, in order:

1. `.agents/skills/pr-streak/references/land.md` § _Merge PR Streak_, § _Step 0 — preflight: the streak and its units_
2. `.agents/skills/pr-streak/references/land.md` § _Per unit, in order_ — `.agents/commands/fix-pr-stack.md` and `.agents/commands/merge-pr-stack.md` per stack; `.agents/commands/fix-pr.md` and `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Approve_, § _Land_ per one-off PR
3. `.agents/skills/pr-streak/references/land.md` § _Reckon once, after the last merge_, § _Final report_, § _Rules_
