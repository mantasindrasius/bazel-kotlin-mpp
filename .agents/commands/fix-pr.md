---
description: Fix a PR - address review threads (the full discussion, including human replies and reactions to bot comments) AND failing checks; signal verdicts with GitHub reactions (agree = thumbs-up, fix pushed = rocket) and disagreement with a reply that carries the evidence - never a thumbs-down, rebase a stacked branch first, and while checks are still running poll and fix failures as they appear instead of waiting for the full run
---

Run the `/fix-pr` procedure from `.agents/skills/pr/references/fix-pr.md`, in order:

1. `.agents/skills/pr/references/fix-pr.md` § _Fix PR_, § _Post-wrap_, § _Cursor agent offload_
2. `.agents/skills/pr/references/fix-pr-threads.md` § _The reaction protocol_
3. `.agents/skills/pr/references/fix-pr.md` § _Step 0_
4. `.agents/skills/pr/references/fix-pr.md` § _Step 1_
5. `.agents/skills/pr/references/fix-pr-threads.md` § _Step 2_
6. `.agents/skills/pr/references/fix-pr-checks.md` § _Step 3_
7. `.agents/skills/pr/references/fix-pr-threads.md` § _Step 4_
8. `.agents/skills/pr/references/fix-pr.md` § _Step 5_
9. `.agents/skills/pr/references/fix-pr-checks.md` § _Step 6_
10. `.agents/skills/pr/references/fix-pr.md` § _Step 7_, § _Report_, § _Rules_

Arguments: `$ARGUMENTS` — read per `.agents/skills/pr/references/fix-pr.md` § _Step 0_
