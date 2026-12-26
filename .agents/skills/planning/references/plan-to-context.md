# Plan to Context — adopt planning material into PRD and changeset documents

This command converts planning documents from `.cursor/plans` into structured PRD and changeset documents, bridging informal planning with formal documentation.

## Purpose

> **Harness note**: `.cursor/plans/` is Cursor's plan-mode output directory and is gitignored. On
> other harnesses, point this command at wherever the informal planning material lives — the
> distillation workflow below is otherwise identical.

**Problem**: Planning documents in `.cursor/plans` are informal, unstructured brainstorming.
**Solution**: Distill planning material into proper PRD and changeset documents with full structure and traceability.

**Benefits**:

- Preserves planning context and rationale
- Maintains link to original plan for historical reference
- Separates non-technical requirements (PRDs) from technical implementation (changesets)
- Integrates planning into formal documentation workflow

## Workflow row

This command is a planner: a changeset it creates is started per
`.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_, with row 1 (Plan) closed ✅ — command
`/plan-to-context`, **Result** the adopted plan's path — and every later row ⬜. Adopting into an existing changeset leaves its rows as they are, except that a
changeset without them is backfilled (the skill's step 2). Choosing which plan to adopt (§1) gathers
input, so those questions stay.

## Workflow

### 1. Discovery Phase

**Identify plan document:**

**If user specifies plan:**

- Use that specific plan document

**If user doesn't specify:**

1. **Analyze current context** to identify relevant plans:
   - Open files in editor
   - Current git branch name
   - Recent file changes (git status, git diff)
   - Working directory focus
   - Recent conversation topics

2. **Filter candidate plans** based on context:
   - Match plan filenames with branch names
   - Match plan content with open file paths
   - Match plan topics with conversation context
   - Match plan dates with recent activity

3. **Present candidates or ask for clarification:**
   - **If 1 clearly relevant plan found**: Use it automatically (inform user)
   - **If multiple relevant plans found**: List candidates with relevance reasoning, ask user to select
   - **If no relevant plans found**: List all available plans, ask user to specify or suggest creating new context docs
   - **If context is unclear**: List all plans with brief descriptions, ask user to specify

**Example context-aware selection:**

```
Context: User is on branch "feat/async-export", has open files related to export
Candidates found:
  ✓ 2025-01-15-async-export-plan.md (HIGH: matches branch + open files)
  ~ 2025-01-10-export-optimization-plan.md (MEDIUM: related to export)
  ✗ 2024-12-20-logging-standard-plan.md (LOW: unrelated)

Action: Automatically use 2025-01-15-async-export-plan.md (inform user)
```

**Example unclear context:**

```
Context: User on master branch, no specific files open, unclear intent
Action: List all available plans:
  1. 2025-01-15-signature-enhancement-plan.md - Signature toolbar with multi-color support
  2. 2025-01-10-async-export-plan.md - Background export processing with job queue
  3. 2024-12-20-logging-standard-plan.md - Standardized logging across all services

Prompt: "Which plan would you like to adopt into context documents? (1-3)"
```

**Example plan structure:**

```
.cursor/plans/
├── 2025-01-15-signature-enhancement-plan.md
├── 2025-01-10-async-export-plan.md
└── 2024-12-20-logging-standard-plan.md
```

**Read selected plan completely** before proceeding to analysis phase.

### 2. Analysis Phase

**Extract key information from plan:**

**For PRD (Non-Technical Requirements):**

- Product requirements and use cases
- User stories and workflows
- Acceptance criteria (user-facing)
- Success metrics
- UX/UI requirements
- Feature scope and boundaries
- Business context and rationale

**For Changeset (Technical Implementation):**

- Architecture and design decisions
- Component structure and interactions
- API contracts and interfaces
- Data structures and algorithms
- Integration patterns
- Testing strategy
- Technical acceptance criteria
- Performance requirements
- Dependencies and prerequisites

**Determine affected scope:**

- Which feature documents are affected (for PRD)?
- Which packages are affected (for changeset)?
- Is this a new feature or update to existing feature?

### 3. Distillation Strategy

**Non-Technical → PRD:**

```markdown
Plan Section → PRD Section

Problem/Context → Background
User Requirements → Proposed Changes
Use Cases → User Stories
Success Criteria → Acceptance Criteria (user-facing)
UI/UX Notes → User Experience Requirements
```

**Technical → Changeset:**

```markdown
Plan Section → Changeset Section

Explore / codebase reads → docs/<area>/1-WIP/{slug}-initial-discovery.md
(changeset `## Initial Discovery` links here; first content section after the header)
Technical Approach → Technical Changes (State A → State B)
Architecture → Technical Changes (Architecture section)
Implementation Steps → Implementation Milestones (TODOs nested under the Green row)
Testing Notes → Testing Plan & Acceptance Tests
Dependencies → Related Feature Documentation
Technical Details → Delta (What's Changing)
```

Focus lists and worked examples for both distillations:
`.agents/skills/planning/references/plan-to-context-distillation.md` § _Distillation Guidelines_ and § _Example Workflow_.

### 4. Document Creation/Update

#### PRD Document

**Location**: `docs/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md`

**If PRD exists:**

1. Read existing PRD
2. Merge plan material into appropriate sections
3. Preserve existing structure and content
4. Add reference to original plan

**If PRD doesn't exist:**

1. Create new PRD following `.agents/skills/pr-lifecycle/references/prd.md` template
2. Populate with distilled non-technical requirements
3. Add reference to original plan
4. Add "Adopted from Plan" section

**Reference to original plan:**

```markdown
## Adopted from Plan

This PRD was distilled from planning document:

- **Original Plan**: [YYYY-MM-DD-feature-name-plan.md](../../../.cursor/plans/YYYY-MM-DD-feature-name-plan.md)
- **Adoption Date**: YYYY-MM-DD
- **Planning Context**: Brief summary of what was planned

**Note**: Original plan will be archived when this PRD is wrapped via `/wrap-context-docs`.
```

#### Changeset Document

**Companion (mandatory)**: write or update the initial-discovery companion from the plan's
codebase reads and any Explore / Grep / Glob / Read done during distillation.

**If changeset exists:**

1. Read existing changeset
2. Merge plan material into appropriate sections
3. Preserve existing structure, milestones and `## Workflow` (backfill it when absent)
4. Add reference to original plan

**If changeset doesn't exist:**

1. Start it per `.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_
2. Populate with distilled technical details (Plan-mode / `.cursor/plans` discussion goes **after** Initial Discovery, not as the first section)
3. Add reference to original plan and PRD
4. Add "Adopted from Plan" section

**Reference to original plan:**

```markdown
## Adopted from Plan

This changeset was distilled from planning document:

- **Original Plan**: [YYYY-MM-DD-feature-name-plan.md](../../.cursor/plans/YYYY-MM-DD-feature-name-plan.md)
- **Adoption Date**: YYYY-MM-DD
- **Planning Context**: Brief summary of technical approach planned
- **Related PRD**: [PRD-YYYY-MM-DD-feature-name.md](../ft/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md)

**Note**: Original plan will be archived when this changeset is wrapped via `/wrap-context-docs`.
```

### 5. Bidirectional Linking

**PRD → Changeset:**

```markdown
## Related Development Documentation

Technical implementation planned in:

- [Changeset: Feature Name](../../dev/1-WIP/YYYY-MM-DD-changeset-name.md)
```

**Changeset → PRD:**

```markdown
## Related Feature Documentation

Requirements specified in:

- [Feature PRD](../ft/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md)
```

### 6. Validation

**Validate PRD:**

- [ ] All non-technical requirements extracted
- [ ] Affected features listed
- [ ] User-facing acceptance criteria defined
- [ ] Reference to original plan added
- [ ] Follows `.agents/skills/pr-lifecycle/references/prd.md` structure

**Validate changeset:**

- [ ] Started per `.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_, row 1 closed ✅
- [ ] Milestones and acceptance tests nested as TODOs under Green; wrap obligations (always
      `Verification executed — result recorded`) and the optional `/pr-wrap` steps it needs under Wrap
- [ ] All technical details extracted
- [ ] Affected packages listed
- [ ] State A, State B, Delta defined
- [ ] Testing plan complete
- [ ] Reference to original plan and PRD added
- [ ] Follows `.agents/skills/pr-lifecycle/references/changeset.md` structure

**Validate bidirectional links:**

- [ ] PRD links to changeset
- [ ] Changeset links to PRD
- [ ] Both link to original plan

### 7. Output

**If new files created:**

```
**CRITICAL FOR CONTEXT & SUMMARY**

Plan adopted from: .cursor/plans/YYYY-MM-DD-feature-name-plan.md

Created:
- PRD: docs/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md
- Companion: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name-initial-discovery.md
- Changeset: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name.md

Affected features: [list]
Affected packages: [list]

Workflow: <preset> — row 1 Plan ✅; next row: <2> <step> — `<Run with>`
```

**If existing files updated:**

```
Plan material adopted from: .cursor/plans/YYYY-MM-DD-feature-name-plan.md

Updated:
- PRD: docs/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md
- Companion: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name-initial-discovery.md
- Changeset: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name.md

Changes:
- [Summary of what was merged/updated]

Workflow: unchanged (or: backfilled) — next row: <k> <step> — `<Run with>`
```

## Plan Lifecycle

### 1. Planning Phase

```
User brainstorms → Creates plan in .cursor/plans/ → Informal, unstructured
```

### 2. Adoption Phase (THIS COMMAND)

```
/plan-to-context → Distill plan → Create/update PRD & changeset → Structured, formal
```

### 3. Implementation Phase

```
PRD & changeset guide implementation → Updated via /update-context-docs
```

### 4. Wrapping Phase

```
/wrap-context-docs → Apply to feature/dev docs → Delete changeset, PRD, and `{slug}-initial-discovery.md` → Archive original `.cursor/plans` file
```

## Integration with wrap-context-docs

**CRITICAL**: `/wrap-context-docs` **deletes** the WIP sources (changeset, PRD, and discovery companion). It does **not** archive them under `docs/<area>/1-WIP/1-ARCHIVE/` or `docs/*/1-WIP/1-ARCHIVE/`. The only archive this command still performs is the informal `.cursor/plans/` file.

When `/wrap-context-docs` is invoked:

1. **Detect plan reference:**
   - Check PRD and changeset for "Adopted from Plan" section
   - Extract original plan file path

2. **Delete the discovery companion** with the changeset (same step as wrap):
   - `docs/<area>/1-WIP/{slug}-initial-discovery.md` — delete, do not archive, do not merge into package docs
   - See `.agents/skills/pr-lifecycle/references/initial-discovery.md`

3. **Archive original `.cursor/plans` file only:**

   ```bash
   # After wrapping (WIP PRD, changeset, and companion are already deleted)
   if [ -f ".cursor/plans/YYYY-MM-DD-feature-name-plan.md" ]; then
     mkdir -p .cursor/plans/1-ARCHIVE
     git mv .cursor/plans/YYYY-MM-DD-feature-name-plan.md \
           .cursor/plans/1-ARCHIVE/
   fi
   ```

4. **Update plan reference in wrapped docs:**
   - When wrapping PRD: Update plan reference path to point to `.cursor/plans/1-ARCHIVE/`
   - When wrapping changeset: Update plan reference path to point to `.cursor/plans/1-ARCHIVE/`

5. **Git operations:**
   ```bash
   # Stage changes (WIP sources are deletions, not 1-ARCHIVE moves)
   git add docs/{product-area}/*.md
   git add docs/{product-area}/1-WIP/
   git add {group}/{package}/docs/
   git add docs/<area>/1-WIP/
   git add .cursor/plans/1-ARCHIVE/

   # Commit
   git commit -m "docs: wrap context docs and archive plan

   - Applied PRD PRD-YYYY-MM-DD-feature-name
   - Applied changeset YYYY-MM-DD-changeset-name
   - Deleted {slug}-initial-discovery.md with the changeset
   - Archived original plan YYYY-MM-DD-feature-name-plan
   - All documents updated to reflect final implemented state"
   ```

## Best Practices

### Do's ✅

- **Read entire plan** before distilling
- **Separate concerns** clearly (non-technical vs technical)
- **Preserve planning context** via "Adopted from Plan" section
- **Create bidirectional links** between PRD and changeset
- **Reference original plan** for historical context
- **Follow templates** strictly (`.agents/skills/pr-lifecycle/references/prd.md`, `.agents/skills/pr-lifecycle/references/changeset.md`)
- **Validate completeness** - ensure all relevant plan material adopted
- **Update existing docs** when they exist (don't duplicate)

### Don'ts ❌

- **Don't copy plan verbatim** - distill and restructure
- **Don't mix technical and non-technical** in same document
- **Don't lose information** - capture all relevant context
- **Don't forget bidirectional links** - PRD ↔ changeset
- **Don't skip "Adopted from Plan" section** - traceability is critical
- **Don't leave plan orphaned** - must reference from both docs
- **Don't duplicate existing content** - merge thoughtfully

## Related Rules and Commands

**Related Rules**:

- `.agents/skills/pr-lifecycle/references/prd.md` - PRD document structure and workflow
- `.agents/skills/pr-lifecycle/references/changeset.md` - Changeset document structure and requirements
- `.agents/skills/planning/references/feature-doc.md` - Feature documentation standards
- `.agents/skills/planning/references/dev-doc.md` - Development documentation structure

**Related Commands**:

- `/plan-ft` - Create feature or PRD from scratch
- `/plan-ft-dev` - Create changeset from feature/PRD
- `/update-context-docs` - Update context docs during implementation
- `/wrap-context-docs` - Apply context docs; delete PRD, changeset, and `{slug}-initial-discovery.md`; archive original `.cursor/plans` file

**Workflow Integration**:

```
Planning in .cursor/plans/
        ↓
/plan-to-context → Create/update PRD & changeset (with `## Workflow`)
        ↓
Implementation guided by the changeset's `## Workflow` rows
        ↓
/wrap-context-docs → Delete PRD, changeset, and `{slug}-initial-discovery.md`; archive original `.cursor/plans` file
        ↓
Clean final documentation + archived planning artifacts
```
