---
description: Split a PR (or unpushed branch) into a stacked PR sequence with correct bases - A→B→C split B becomes A→B1→B2→C
---

Run the `/split-pr-to-stack` procedure. Load `.agents/skills/pr-stack/SKILL.md` first. Arguments: `$ARGUMENTS` — read per `.agents/skills/pr-stack/references/split-to-stack.md` § _Split PR to Stack_. Then run, in order:

1. `.agents/skills/pr-stack/references/split-to-stack.md` § _Splitting a layer_, § _Topology this command produces_
2. `.agents/skills/pr-stack/references/split-to-stack.md` § _Step 0: Preflight_, § _Step 1: Resolve B, A, the successor chain, and local refs_, § _Step 2: Agree the two slices_
3. `.agents/skills/pr-stack/references/split-to-stack.md` § _Step 3: Backup and split document_, § _Step 4: Git split_, § _Step 5: Point the GitHub bases_
4. `.agents/skills/pr-stack/references/split-to-stack-register.md` § _Step 6: Register the stack_, § _Step 7: Update changesets_
5. `.agents/skills/pr-stack/references/split-to-stack-register.md` § _Step 8: Retitle B1 and B2, and renumber the whole stack_, § _Step 8b: Revise the stack's epic_
6. `.agents/skills/pr-stack/references/split-to-stack-register.md` § _Output_, § _Recovery_, § _Rules_, § _Related_
