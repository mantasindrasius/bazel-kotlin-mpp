# Story-driven development — the `/story-red` workflow

The flow `/story-red` runs and what the Wrap row does for the Roadmap.

## The `/story-red` Workflow

```
/story-red <{FeatureName}Roadmap.mdx> <todo-item>
  ↓
1. Reads {FeatureName}Roadmap.mdx      → finds the FeatureDemo section
2. Reads Guidelines.mdx            → finds the spec (Guidelines.mdx in same directory)
3. Reads package code           → identifies stubs vs implemented
4. Confirms scope with user (input, before any document is written)
5. Creates changeset with `## Workflow` (story preset), the Roadmap sync TODOs under its Wrap row
6. Writes failing acceptance tests (Cypress CT)
7. Writes failing integration tests (Vitest IT)
8. Closes row 1 ✅
  ↓  the later rows, as the `[wf]` lines list them:
Green row (/green)
  ↓
Wrap row (/pr-wrap)
  → Runs /wrap-context-docs
  → wrap-context-docs executes the Wrap row's TODOs before archiving:
      • Flips FeatureDemo done flags in {FeatureName}Roadmap.mdx
      • Updates ProgressTable status
      • Guidelines.mdx not touched — spec only changes when guidelines change, not when features ship
      • Writes `{package}/docs/changesets/YYYY-MM-DD-short-description.md`
  → Changeset archived
```
