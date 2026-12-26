---
description: Open a new ad-hoc draft PR at the tail of a registered stack (or a user-named parent that is that tail)
---

Run the `/add-to-pr-stack` procedure. Load `.agents/skills/pr-stack/SKILL.md` first. Arguments: `$ARGUMENTS` — read per `.agents/skills/pr-stack/references/add-to-stack.md` § _Add to PR Stack_. Then run, in order:

1. `.agents/skills/pr-stack/references/add-to-stack.md` § _Adding a layer_, § _Default parent: the tail_, § _If the user named a parent_
2. `.agents/skills/pr-stack/references/add-to-stack.md` § _Step 0: Preflight_, § _Step 1: Resolve the stack and the parent_, § _Step 2: Add the layer on top_
3. `.agents/skills/pr-stack/references/add-to-stack.md` § _Step 2b: Cross-check the deferred-work records for this layer_, § _Step 2c: Place this layer in a green wave_, § _Step 2d: Start the layer's changeset_
4. `.agents/skills/pr-stack/references/add-to-stack.md` § _Step 3: Commit the new work, then submit a draft PR_, § _Title the new PR, and renumber the ones below it_, § _Revise the stack's epic_
5. `.agents/skills/pr-stack/references/add-to-stack.md` § _Step 4: Report_, § _Rules_, § _Related_
