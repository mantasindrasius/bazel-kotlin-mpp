---
name: story-driven-development
description: 'Explains the story-based development pattern: two paired MDX files ({FeatureName}Roadmap.mdx + Guidelines.mdx) that drive feature delivery via /story-red. Use when setting up the pattern for a new package, understanding the MDX file structures, or troubleshooting the workflow.'
---

# Story-Driven Development

A pattern for delivering incremental features in a Storybook-equipped package using two paired MDX files and the **story** preset of the changeset's `[wf]` rows
(`.agents/skills/pr-lifecycle/SKILL.md` § _Presets_): `/story-red`, then `/green`,
`/pr-wrap` — each closing its own row; `/pr-wrap` opens the PR ready, and `/fix-pr` follows as a post-wrap procedure with no row.

---

## File Naming Convention

Every package using this pattern has exactly two MDX files in its stories directory, both named after the feature they describe:

```
packages/{package}/src/stories/
  {FeatureName}Roadmap.mdx             ← live progress tracker (tracked state)
  Guidelines.mdx               ← implementation spec — one per package, fixed name
```

**Examples:**

| Package          | Tracker             | Spec             |
| ---------------- | ------------------- | ---------------- |
| `feature-viewer` | `ViewerRoadmap.mdx` | `Guidelines.mdx` |
| `icons`          | `IconsRoadmap.mdx`  | `Guidelines.mdx` |
| `parser`         | `ParserRoadmap.mdx` | `Guidelines.mdx` |

The Guidelines file is always named `Guidelines.mdx` in the same directory as the Roadmap — one per package.  
`/story-red` always resolves the spec as `Guidelines.mdx` in the same directory as the given Roadmap file.

---

## The Relationship Between the Two Files

```
Guidelines.mdx         {FeatureName}Roadmap.mdx
─────────────────────────────         ─────────────────────────────
Spec (what to build)             →    Tracker (what has shipped)
Written during package planning  →    Updated on every feature PR
Stable — only updated when spec  →    Living — status + done flags
  itself changes                       change with every delivery
Defines acceptance criteria      →    Reflects completion state
Read by /story-red for spec      →    Read by /story-red for task list
NOT touched when features ship   →    Updated by /wrap-context-docs
                                        (done flags + ProgressTable)
```

---

## Conventions

- **Filenames**: `{FeatureName}Roadmap.mdx` (feature-named) + `Guidelines.mdx` (fixed name, one per package)
- **Meta titles**: `"{Package}/{FeatureName} Roadmap"` and `"{Package}/Guidelines"`
- **Feature IDs** (F-1, I-2, E-1, etc.) appear in ProgressTable rows, FeatureDemo headings, Guidelines `#### {ID}` headers, commit messages, and PR titles — **never** in source file names or test `describe` blocks
- **`done: true` flags** are set only by `/wrap-context-docs` executing the Wrap row's TODOs — never manually during development

## Branches

Read and run the reference for the task in hand:

| When                                                                              | Read and run                                                                                                                                 |
| --------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| Updating or reading the Roadmap tracker (structure, key components, update rules) | `.agents/skills/story-driven-development/references/roadmap-file.md` § _{FeatureName}Roadmap.mdx — Live Progress Tracker_                    |
| Updating or reading Guidelines (structure, when it changes)                       | `.agents/skills/story-driven-development/references/guidelines-file.md` § _Guidelines.mdx — Implementation Spec_                             |
| Running or explaining `/story-red`, and what the Wrap row syncs                   | `.agents/skills/story-driven-development/references/story-red-workflow.md` § _The /story-red Workflow_                                       |
| Writing tests for a story PR, or verifying one before it is ready                 | `.agents/skills/story-driven-development/references/test-contract.md` § _Three-Layer Test Contract_, § _Test Integrity_, § _Per-PR Workflow_ |
| Adopting the pattern in a new package                                             | `.agents/skills/story-driven-development/references/setup-new-package.md` § _Setting Up the Pattern for a New Package_                       |

## Related

**Skills**: `story-red`, `plan-red`, `wrap-context-docs`  
**References**: `.agents/skills/pr-lifecycle/SKILL.md` (the story preset), `.agents/skills/pr-lifecycle/references/changeset.md` §17 (Wrap TODOs), `.agents/commands/wrap-context-docs.md`
**Example package**: `<package>/src/stories/` — `ViewerRoadmap.mdx` + `Guidelines.mdx`
