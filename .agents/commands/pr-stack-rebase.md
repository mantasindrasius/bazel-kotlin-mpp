---
description: Rebase a stack branch onto the latest of its own base - this worktree's branch by default, or a bottom-up cascade over a PR range, each layer in a worktree that owns it
---

Run the `/pr-stack-rebase` procedure. Load `.agents/skills/pr-stack/SKILL.md` first, then run, in order:

1. `.agents/skills/pr-stack/references/rebase.md` § _PR Stack Rebase_ (what the command is, its hard gates), § _Step 0: Parse the argument_, § _Step 1: Preflight_
2. `.agents/skills/pr-stack/references/rebase.md` § _Step 2: Resolve each layer's base_, § _Step 2b: Reconcile with the remote PR base_
3. `.agents/skills/pr-stack/references/rebase.md` § _Step 3: Choose where each layer is rebased_
4. `.agents/skills/pr-stack/references/rebase-layer.md` § _Step 4: Rebase one layer_, § _Step 4b: Publish the rebased state_
5. `.agents/skills/pr-stack/references/rebase-layer.md` § _Step 5: Report successors as stale_, § _Step 6: Restore the borrowed worktree_, § _After the rebase_
6. `.agents/skills/pr-stack/references/rebase-layer.md` § _Rules_, § _Related_
