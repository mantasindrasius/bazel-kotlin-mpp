# Plan Feature Development — plan the technical implementation as a changeset

## Intent

The User intends to plan the technical implementation of a feature by creating a **changeset document** that describes the delta between current documentation state (State A) and target state (State B).

## Workflow row

This command follows the step contract in `.agents/skills/pr-lifecycle/SKILL.md`. It owns
the **Plan** row: of the infra preset always, and of any other preset when the changeset is planned
here rather than by that preset's row-1 command (the row's command then reads `/plan-ft-dev`). It
writes the changeset's `[wf]` rows from the preset for its `(Type, Behaviour)` pair, closes
**Plan** ✅ with the changeset path — for infra, plus the V3 command's recorded before-output; for
test-style, plus each suite's recorded V2 before-state (`testing/references/fluent-style.md`) — and
leaves every later row ⬜. It halts **Plan** ⛔ when the affected packages or State B cannot be
determined from the code and the interview, or when an in-progress changeset conflicts (§ _Error
Handling_).

Writing the rows, it nests the plan-derived TODOs under the row that does them: milestones (Step 5)
and acceptance-test checkoffs (Step 6.4) under Green (or Implement); for test-style, one TODO per
suite to migrate (`<suite>: before-state recorded → rewritten → after-state recorded`) under
**Migrate**, the row `/green` step 0.9 works through; under Wrap the wrap obligations
(always `Verification executed — result recorded`) plus the optional `/pr-wrap` steps this change
needs (`.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, _Row TODOs_), which `/pr-wrap` may extend if scope grows.

### Row TODOs

**Plan** — seeded when the row starts; a re-run resumes at the first open one:
`Record initial discovery` · `Cross-check <package-dir>/docs/todo/ and docs/code-issues/` ·
`State A, State B, Delta` · `Milestones and Testing Plan` · `Verification rung chosen` (infra: and
the V3 before-output recorded) · `Rows and their TODOs written`

## Key Concept: Changeset vs Development Docs

**Development Documentation** (`packages/{package-name}/docs/`, `packages/{package-name}/README.md`):

- **Read-only** stable technical reference
- Current state of implementation
- Modified ONLY through changeset wrapping

**Changeset** (`docs/<area>/1-WIP/YYYY-MM-DD-changeset-name.md`):

- **Write-during-development** delta document
- Describes State A → State B transition
- Updated as implementation progresses
- Wrapped into dev docs when complete

## Prerequisites

### 1. Feature Context (Optional but Recommended)

Feature or PRD document may exist according to `.agents/skills/planning/references/feature-doc.md`:

- **Feature document**: `docs/{product-area}/feature-name.md`
- **PRD document**: `docs/{product-area}/1-WIP/PRD-YYYY-MM-DD-feature-name.md`
- **Product area overview**: `docs/{product-area}/1-OVERVIEW.md`

If present, the changeset MUST reference these feature documents.

### 2. Existing Development Documentation

Read current state of affected packages:

- Package READMEs: `packages/{package-name}/README.md`
- Detailed docs: `packages/{package-name}/docs/*.md`
- Related changesets: `docs/<area>/1-WIP/*.md` (check for conflicts)

### 3. Package Identification

Identify which packages in `packages/` will be affected by this change:

- Primary packages: Core implementation changes
- Secondary packages: Integration updates, dependency changes
- Test packages: Test harness or helper updates

## Goals of this Step

### 1. Create Changeset Document

Start it per `.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_. Beyond
the skill's list, this command's changeset carries:

- **Affected Packages**: ALL packages with documentation changes
- **Related Feature Docs**: Links to feature/PRD documents
- **Architecture Diagram**: When the delta changes what a declared diagram depicts, the update
  spec (`pr-lifecycle/references/changeset.md` §8) — the diagram is never edited during development; `/wrap-context-docs`
  applies it
- **Implementation Milestones**: TODOs nested under the Green (or Implement) row
- **Complexity** stated in the planning summary too, so the developer can pick a model and effort level
- **Verification** at the highest rung it can reach (`pr-lifecycle/references/changeset.md` §9.5); a
  behaviour-preserving change records a **green** before-state — that is normal, not a gap
- **Testing Plan**: Determines appropriate test level (E2E/Integration/Unit) and HOW to test with strong assertions
- **Acceptance Tests**: Specific test list at the determined level (WHAT to test)
- **Technical Debt**: Production readiness gaps

### 2. Focus on Technical Delta

**Do describe**:

- What changes in architecture, APIs, implementation
- Why these technical changes are needed
- How State B differs from State A
- Which packages are affected and how

**Do NOT describe**:

- Development process steps ("first run tests, then...")
- Workflow instructions ("use TDD", "commit often")
- Timeline or deadlines

### 3. Close the Plan Row

Ask **before** writing the changeset — these gather input, they are not a review — only if:

- Unclear which packages are affected
- Missing technical details about State A or State B
- Uncertainty about acceptance criteria

Once it is written there is no review: close the **Plan** row, and list in the summary
under **Decided without review** the Type/Behaviour and preset chosen, the Complexity score, the
Verification rung and the acceptance-test list.

### 4. No Code Changes (Yet)

This is **planning only**. No code modifications during changeset creation.

## Changeset Creation Process

### Step 1: Discovery

**MANDATORY** — the discovery companion comes first (`.agents/skills/pr-lifecycle/SKILL.md` § _Start a changeset_, step 3).

**On Cursor**: launch the `explore` subagent via `Task` (`subagent_type: "explore"`) with the dump
contract from that reference. **On other harnesses**: use the equivalent Explore agent, or run
Grep / Glob / Read yourself. Combined conclusions go at the **top** of the discovery file; each
pass is a separate `## Exploration N` section at the **tail**. Further passes append; they do not
replace earlier ones.

**Identify affected packages**:

```bash
# List packages to understand scope
ls -la packages/

# Read affected package READMEs and dev docs
# Understand current implementation (State A)
```

**Check for existing changesets**:

```bash
# Look for related in-progress changesets
ls -la docs/<area>/1-WIP/
# Check if any might conflict with planned changes
```

State A is distilled from the companion — do not paste grep traces into the changeset.

### Step 2: Analyze Current State (State A)

For each affected package, document:

- How the package's planning instructions apply (from `{group}/{package}/docs/02-PLANNING.md`,
  when it exists — `planning/references/dev-doc.md` § _Planning Instructions_)
- Current architecture (from `{group}/{package}/docs/architecture.md`)
- Current APIs (from `{group}/{package}/docs/api-reference.md`)
- Current behavior and limitations
- Current integration points
- Whether a **declared architecture diagram** covers this change — resolved from the package's
  own `AGENTS.md`, then the group-level `{group}/AGENTS.md` (`planning-phase.md` Step 2). If
  State B alters the depicted architecture, the changeset's `## Technical Changes` carries an
  `### Architecture Diagram` block specifying the update (`pr-lifecycle/references/changeset.md` §8); the diagram
  file itself is updated only at wrap time

### Step 2b: Cross-check the Deferred-Work Records — MANDATORY

**Before writing the changeset**, and after State A. Load the `deferred-work` skill
(`.agents/skills/deferred-work/SKILL.md`) and scan the records for items sitting in this change's
path:

```bash
ls <package-dir>/docs/deferred-answers/ docs/<area>/deferred-answers/ 2>/dev/null   # #yolo decisions awaiting review
grep -rl -iE '(<module>|<service>|<area>)' <package-dir>/docs/todo/
grep -rL 'Status:\*\* Resolved' <package-dir>/docs/todo/
ls <package-dir>/docs/code-issues/ 2>/dev/null       # every affected package
grep -rl '<file-you-will-edit>' <package-dir>/docs/code-issues/
```

Give every relevant hit a verdict — ⛔ blocking / ⚠ during / ℹ answered / — unrelated — and write
them into the changeset's `## Prerequisites` (`pr-lifecycle/references/changeset.md` §2.5). A ⛔ blocking item also earns
a TODO under the row that clears it. Where the fix is a restructure, the section carries a **Restructure
Prerequisite** block that `/green` executes **before** any implementation — its own `Type: Refactor`
changeset, its own commit, implementing nothing.

Name the affected packages that have **no** `<package-dir>/docs/code-issues/` directory: that means nobody ran
`/analyze-code-issues` on them, not that they are clean.

**Then look beyond the records — suggest softening the ground.** Where the structure as it stands
would make _this_ change harder or riskier (a function no test can reach, a collaborator constructed
inline, an obvious seam about to gain a fourth responsibility), propose a preparatory
`/code-restructuring` pass: the difficulty it removes, the operations, the measured blast radius, the
cost, and what skipping it costs — then **ask**. The bar is a named difficulty in this changeset, not
tidiness. Approved → a Restructure Prerequisite with `**Source:** planner judgment`. Declined → file
the observation and note it in `## Decisions & Trade-offs`. See
`.agents/skills/deferred-work/references/planning-cross-check.md` § _Softening the ground_.

**A test suite the change will add to that is not fluent** — an open `non-fluent-tests` code issue,
or a quick score below 7 — is a softening candidate whose migration is its own PR placed below this
one (an oversized one, ≥ 1000 lines, is **Priority 1**: proposed first, recommended _do it_), never a
Restructure Prerequisite: it must not hold up this change's green. Propose and record it
the same way. `.agents/skills/testing/references/fluent-style.md` § _Migrating a suite_.

Discovering one of these during `/green` is late — by then the only options are to work around it,
silently make it worse, or stop.

### Step 2c: Check the open PRs — MANDATORY

After the State A analysis has named the scope, run the concurrent-PR check (`.agents/skills/pr-coordination/references/concurrent-prs.md`): one
`gh pr list` query against the planned scope, the risky PRs and their mitigations into the
changeset's `## Concurrent PRs`. (Local edit — concurrent PRs and living PR descriptions: `.agents/profile/local-edits.md`.)

### Step 3: Define Target State (State B)

For each affected package, document:

- Target architecture (how it will change)
- New/modified APIs
- New behaviors and capabilities
- Updated integration points

### Step 4: Map the Delta

**Per-package changes**:

```markdown
#### @acme/package-1

- **Architecture**: Component X will be split into Y and Z
- **API**: New function `processAdvanced()` added
- **Implementation**: Algorithm improved from O(n²) to O(n log n)
- **Integration**: Now depends on @acme/new-package

#### @acme/package-2

- **API**: Existing function `convert()` signature changes
- **Integration**: Must handle new data format from package-1
```

### Step 5: Define Milestones

Break implementation into measurable milestones, nested under the Green (or Implement) row:

```markdown
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
  - [ ] Milestone 1: Refactor package-1 component X into Y and Z
  - [ ] Milestone 2: Implement new algorithm in package-1
  - [ ] Milestone 3: Add `processAdvanced()` API in package-1
  - [ ] Milestone 4: Update package-2 integration with package-1
  - [ ] Milestone 5: Update acceptance tests
```

### Step 6: Plan Testing Strategy

**CRITICAL**: take extra time to plan rock-solid testing — read and run
`.agents/skills/planning/references/plan-ft-dev-testing-plan.md` § _Step 6: Plan Testing Strategy_ (test level, requirements, Testing Plan options, acceptance tests, validation).

### Step 7: Link to Feature Docs

If feature/PRD docs exist, reference them:

```markdown
## Related Feature Documentation

This changeset implements the technical changes for:

- [Feature: Advanced Processing](../ft/example-api/advanced-processing.md)
- [PRD: Performance Improvements](../ft/example-api/1-WIP/2025-01-06-performance.md)

See feature docs for user-facing requirements and business context.
```

## Changeset Document Structure

The full template, including cross-package changesets, is
`.agents/skills/pr-lifecycle/references/changeset.md`; its row 1 reads
`/plan-ft-dev` when this command plans it.

## After Changeset is Created

### 1. Output Critical Info

Output this line in chat (NOT in the document):

```
**CRITICAL FOR CONTEXT & SUMMARY**
Changeset created: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name.md
Initial discovery: docs/<area>/1-WIP/YYYY-MM-DD-changeset-name-initial-discovery.md

Affected packages:
- @acme/package-1
- @acme/package-2

Related feature docs:
- docs/{product-area}/feature-name.md

Workflow: <preset> — row 1 Plan ✅
```

### 2. Track During Implementation

The changeset is a **living document** during implementation:

- Tick the Green row's milestone TODOs as they're completed
- Tick its acceptance-test TODOs as they pass
- Add technical debt items discovered during implementation
- Document decisions and trade-offs made
- Update status from 🚧 to ✅ when complete

## Changeset Lifecycle

Created → in progress (each row's command closes its row) → `✅ Complete` → wrapped and deleted with
its companion — `pr-lifecycle/references/changeset.md` § _Changeset Lifecycle_.

## Best Practices

### Do's ✅

- List ALL affected packages (even minor changes)
- Describe State A and State B clearly
- Make milestones specific and measurable
- **Take extra time to plan testing thoroughly** - this is critical for production readiness
- **Determine appropriate test level** based on changeset scope (E2E/Integration/Unit)
- **Create comprehensive Testing Plan** with multiple testing options and strong assertions
- **Test at the right level**: E2E for features, Integration for components/DAOs, Unit for functions
- Define acceptance tests for each package with descriptive names
- Reference feature docs if they exist
- Use relative markdown links for cross-references
- Keep changeset timing-agnostic (milestones, not dates)

### Don'ts ❌

- Don't modify dev docs directly (use changeset)
- Don't include process instructions in changeset
- Don't skip "Affected Packages" section
- Don't create changeset without reading State A docs
- Don't forget to link to feature/PRD docs
- Don't guess at package scope (read the code/docs first; persist that exploration in the discovery companion)
- **Don't rush through testing planning** - take time to analyze testing options
- **Don't test at wrong level** - E2E for functions or Unit for full features
- **Don't define weak acceptance tests** - avoid vague assertions like "works correctly"
- **Don't skip Testing Plan section** - it's critical for rock-solid tests
- **Don't plan tests that only check return values** - verify actual outcomes and effects

## Error Handling

The unclear-packages and conflicting-changeset cases halt the **Plan** row ⛔ — the block below goes
in the summary's **⛔ Needs you**, its recommendations as the options. A missing State A doc is a
warning, not a halt.

**If affected packages unclear**:

```
❌ Cannot create changeset: unclear which packages are affected

Recommendation:
1. Review feature requirements
2. Search codebase for relevant implementations
3. Identify all packages that need changes
4. Re-run `/plan-ft-dev` with package list
```

**If State A documentation missing**:

```
⚠️  Warning: No existing dev docs found for @acme/package-1

Recommendation:
1. Check if package has README.md
2. Check packages/package-1/docs/ directory
3. If truly missing, document State A as "undocumented"
4. Plan to create full documentation when wrapping
```

**If conflicting changesets exist**:

```
⚠️  Warning: Existing changesets may conflict

Found: docs/<area>/1-WIP/2025-01-05-related-change.md
Status: 🚧 In Progress
Affects: @acme/package-1 (same package)

Recommendation:
1. Review existing changeset
2. Coordinate changes or merge into one changeset
3. Or wait until existing changeset is wrapped
```

## Related Rules and Commands

- `.agents/skills/pr-lifecycle/references/changeset.md` — complete changeset document structure and requirements
- `.agents/skills/pr-lifecycle/references/initial-discovery.md` — the Explore / Discovery companion file
- `.agents/skills/planning/references/dev-doc.md` — dev documentation structure and changeset workflow
- `.agents/skills/planning/references/feature-doc.md` — feature docs that drive changesets
- `.agents/skills/planning/references/requirements-change.md` — when to create feature PRDs
- `/wrap-context-docs` — apply the changeset to the dev docs when complete
