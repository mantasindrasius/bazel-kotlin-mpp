---
name: story-red
description: 'Plan and write failing tests for a specific TODO item in a {FeatureName}Roadmap.mdx tracker file. Takes the MDX file path and a reference to a TODO item inside it. Follows the plan-red workflow but derives the spec from the paired Guidelines.mdx, and produces a changeset whose Wrap row carries the populated Roadmap sync TODOs so wrap-context-docs knows exactly what to update in the MDX when the feature ships.'
---

# Story Red

Plan-red flow for a specific TODO item in any `{FeatureName}Roadmap.mdx` tracker file.

## Arguments

```
/story-red <mdx-file> <todo-item>
```

| Argument    | Description                                                                                                                                  | Examples                                                                                          |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `mdx-file`  | Path (relative or absolute) to the `{FeatureName}Roadmap.mdx` tracker, or just its filename if unambiguous in the repo.                      | `<package>/src/stories/ViewerRoadmap.mdx` · `src/stories/ViewerRoadmap.mdx` · `ViewerRoadmap.mdx` |
| `todo-item` | Feature ID, section heading, or task description that identifies the `FeatureDemo` section to target. Case-insensitive prefix match is fine. | `F-4` · `line attributes` · `"SVG serialiser: stroke paths"` · `bezier`                           |

If `mdx-file` matches more than one file in the repo, ask the user to confirm which one.  
If `todo-item` matches more than one `FeatureDemo` section, list them and ask the user to confirm.

## Workflow row

Follows the `pr-lifecycle` skill (`.agents/skills/pr-lifecycle/SKILL.md`). Writes
the `[wf]` rows from the **story** preset and owns row 1, **Plan and red**. Result:
`Wrap TODOs: <N> · <n> failing @ <sha>`. The questions above and the Step 4 scope
confirmation gather input, so they stay. Halts, beyond the skill's: a Prerequisite that does not
hold (a dependency not `done`, no `done: false` row); nothing red after Phase 4.

It nests the plan-derived TODOs under their rows (Step 5, below): the live-demo wiring under Green,
the Roadmap sync under Wrap with `Verification executed — result recorded` and the optional `/pr-wrap`
steps this change needs (`.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, _Row TODOs_).

**Row TODOs** (Plan and red) — seeded when the row starts; a re-run resumes at the first open one:
`Record initial discovery` · `Create/update PRD documentation` · `Create changeset` · `Scope confirmed
with the developer` · `Acceptance tests written and failing` · `Integration/unit tests written and
failing` · `Tests committed with the changeset`

## File Naming Convention

Story-based packages use two paired MDX files in the same directory:

```
{FeatureName}Roadmap.mdx    ← progress tracker (e.g. PDFVectorViewerRoadmap.mdx)
Guidelines.mdx              ← implementation spec — always named Guidelines.mdx, one per package
```

When resolving paths: the Guidelines file is always `Guidelines.mdx` in the same directory as the Roadmap file.

## Prerequisites

- The MDX file's `ProgressTable` shows the target feature's dependencies as `status: 'done'`
- The target `FeatureDemo` section has at least one `done: false` row
- `Guidelines.mdx` lives in the same directory as the Roadmap file

## Execution Flow

### Phase 1: Spec Extraction

**Step 1 — Resolve file paths**

1. Resolve `<mdx-file>` to an absolute path. If the user passed a bare filename, `find` it in the repo.
2. Derive the Guidelines file: same directory as the Roadmap, always named `Guidelines.mdx`.  
   e.g. `.../PDFVectorViewerRoadmap.mdx` → `.../Guidelines.mdx`
3. Confirm both files exist; fail fast with a clear message if either is missing.

**Step 2 — Read and locate the TODO item**

From the tracker (`{FeatureName}Roadmap.mdx`):

- Locate the `FeatureDemo` section matching `<todo-item>` (by `id` in ProgressTable, by matching `rows` task text, or by section heading).
- Extract every `done: false` task description verbatim — these become the acceptance-test checklist.
- Note the feature ID and section title for the changeset.

From the spec (`Guidelines.mdx`):

- Find the matching `#### {ID}` section and extract:
  - Operator list and domain-spec references
  - Component-test requirements (fixture name, visual-diff budget)
  - Semantic assertion requirements (whatever the feature's assertions are)
  - Unit/IT requirements
  - Dependency notes

Read `AGENTS.md` for the package's judgment boundaries.

**Step 3 — Read the code**

Identify what is stubbed vs implemented for this feature:

- Which operators are `TODO` stubs in the interpreter
- Which state fields are absent
- Which paint operations are missing from the CPU and SVG paths
- Existing test files — what patterns to follow

**Step 4 — Confirm scope with user**

Present a one-paragraph summary:

- What this feature implements
- What it builds on
- Key design decisions required

Ask the user to confirm or correct before writing any documents.

---

### Phase 2: Documentation

**Step 5 — Create changeset**

Start it per the `pr-lifecycle` skill § _Start a changeset_ (`.agents/skills/pr-lifecycle/SKILL.md`), slug
`{package}-{feature-slug}`, with the story preset and row 1 ⏳ until Phase 5 closes it. Two further
sections are mandatory for `/story-red` changesets:

**Related Documentation** — must name both MDX files explicitly:

```markdown
## Related Documentation

- **Progress tracker**: `{relative path to {FeatureName}Roadmap.mdx}` — `## {ID}` section
- **Spec**: `{relative path to Guidelines.mdx}` — `#### {ID}` section
```

**Wrap TODOs** (`.agents/skills/pr-lifecycle/references/changeset.md` §17, formerly the Final Checklist) — **fully populated from the MDX content, not
left as a template**, nested under the Wrap row and executed by `/wrap-context-docs` before archiving:

```markdown
- [wf 3] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs (a story also syncs its Roadmap) ·
  - [ ] Verification executed — result recorded
  - [ ] `{relative path to {FeatureName}Roadmap.mdx}` — **ProgressTable** `{ id: '{ID}' }`: `status: 'planned'` → `'done'`
  - [ ] `{Roadmap}` — **FeatureDemo `{ID}` rows** — _normally already flipped under Green; here just
        verify each satisfied row is_ `done: true`: `{task description copied verbatim from rows prop}`, …
  - [ ] _(only if this feature adds SVG operators)_ `{Roadmap}` — **E-1 FeatureDemo** `'SVG serialiser: {desc} ({ID} scope)'`: `done: false` → `done: true`
  - [ ] _(only if E-1 scope prose changes)_ `{Roadmap}` — **E-1 scope sentence**: add `{new operators}` to the operator list
  - [ ] _(only if E-1 has no remaining done:false rows after this)_ `{Roadmap}` — **E-1 ProgressTable**: `status: 'partial'` → `'done'`
  - [ ] `{package}/docs/changesets/` — write release-note file `YYYY-MM-DD-short-description.md` (date · type · summary)
```

**Green-row TODOs** (formerly _TODOs After the Green Phase_) — **mandatory.** The `FeatureDemo`s in the Roadmap
are **live, interactive components**: marking a row `done: true` is meaningless unless the demo
actually renders the new capability at runtime. That wiring depends on the finished implementation,
so it is held for the green phase rather than for `/wrap-context-docs` (which only does doc
bookkeeping). `/green` works through them after the implementation TODOs, once tests pass — they wire the
**live demos** so they render the new capability (not just doc flags). Populate them concretely:

```markdown
- [wf 2] ⬜ `/green` Green — implement until every red test passes ·
  - [ ] Point the `FeatureDemo` for `{ID}` in `{relative path to {FeatureName}Roadmap.mdx}` at the
        fixture(s) that exercise this feature (add to / update its `examples`).
  - [ ] Add any new fixture(s) the demo needs to `scripts/generate-storybook-fixtures.mjs` and
        regenerate them.
  - [ ] Pass any runtime props the demo needs so **both** the canvas renderer and the SVG toggle
        render without error (e.g. fonts to register, assets to fetch, render options). _(Omit if none.)_
  - [ ] Ensure the dev Storybook serves any new runtime assets the demo fetches (static route /
        middleware), mirroring the Cypress config. _(Omit if none.)_
  - [ ] Verify in Storybook (`yarn dev`): the `{ID}` demo renders in both panels, the SVG toggle and
        diff view work, and the browser console is clean.
  - [ ] Flip the `FeatureDemo {ID}` rows the implementation now satisfies → `done: true`; leave
        genuinely-deferred rows `done: false` with a short inline annotation of what's missing.
```

Copy task descriptions **verbatim** from the `FeatureDemo` `rows` prop — do not paraphrase.

**Step 6 — Tick the row's first TODOs** in the changeset:

- `[x] Record initial discovery` (`YYYY-MM-DD-feature-name-initial-discovery.md`)
- `[x] Create/update PRD documentation`
- `[x] Create changeset`

---

### Phase 3: Failing Acceptance Tests (Step 7)

For each acceptance test defined by the spec:

1. Write the test fully — not a placeholder — and **fluent** (`fluent-tests` skill; bar in
   `.agents/skills/testing/references/fluent-style.md`), including in Phase 4
2. Confirm it fails for the right reason (missing implementation, not a test bug)
3. Run it and capture the failure message

Organize as:

- `cypress/component/{feature-slug}.cy.tsx` — Cypress CT (browser canvas)
- `test/{feature-slug}.it.test.ts` — Vitest IT (Node WASM)

Record the titles, paths and failure reasons for the summary's **Decided without review** — no
review follows; go straight on to Phase 4.

---

### Phase 4: Failing Unit/Integration Tests (Step 8)

Write comprehensive failing tests covering the full operator set, state fields, q/Q save-restore, pixel diff vs pdf.js, and SVG output if applicable. Fully implement every assertion — no stubs, no placeholders. Run each test and confirm it fails for the right reason.

---

### Phase 5: Commit, Close the Row, Summarise (Step 9)

Commit the tests with the changeset and close row 1 ✅. The summary carries:

```
Tracker:   {FeatureName}Roadmap.mdx            →  ## {ID}
Spec:      Guidelines.mdx  →  #### {ID}
Changeset: docs/<area>/1-WIP/YYYY-MM-DD-{package}-{slug}.md
Wrap TODOs: {N} populated

Acceptance tests ({N} failing):
  cypress/component/{slug}.cy.tsx
    ✗  {test title}  —  {failure reason}

Integration tests ({N} failing):
  test/{slug}.it.test.ts
    ✗  {test title}  —  {failure reason}

All tests failing for the right reason: ✅
Row 1 Plan and red ✅ — next row: <2> <step> — `<Run with>` (the skill's next-row grep)
```

## Rules

- Never hardcode a specific MDX path — resolve it from the `<mdx-file>` argument every time
- Guidelines file is always `Guidelines.mdx` in the same directory as the Roadmap — never derive by string replacement
- Never skip the Wrap-row Roadmap sync TODOs
- Copy task descriptions verbatim from the MDX `rows` prop
- Confirm scope with the user before writing documents
- Tests must fully implement their assertions — no `expect(true).toBe(true)` stubs
- Do not use feature IDs (F-N) in test `describe` blocks or file names

## Related

**Skills**: `plan-red`, `green`, `pr-wrap`, `story-driven-development`  
**References**: the `pr-lifecycle` skill (the story preset), `.agents/skills/pr-lifecycle/references/changeset.md` §17 (Wrap TODOs), `{FeatureName}Roadmap.mdx`, `Guidelines.mdx`
