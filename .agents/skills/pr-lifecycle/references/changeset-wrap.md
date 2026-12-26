# Changeset template — results, wrap TODOs, lifecycle (§§ 15–17 and after)

Sections of the changeset template (`.agents/skills/pr-lifecycle/references/changeset.md`) that record results, the wrap obligations and the changeset's own lifecycle.

#### 15. Validation Results

```markdown
## Validation Results

### Change Validation (@validate-changes)

**Last Run**: YYYY-MM-DD
**Status**: ✅ Passed | ⚠️ Warnings | ❌ Issues Found

**Summary**:

- Files changed: X
- Test impact: Y tests affected
- Risk assessment: Low/Medium/High

**Critical Issues**:

- Issue 1: Description
- Issue 2: Description

**Recommendations**:

- Recommendation 1
- Recommendation 2

---

### Test Validation (@validate-tests)

**Last Run**: YYYY-MM-DD
**Status**: ✅ Passed | ⚠️ Warnings | ❌ Issues Found

**Summary**:

- Tests analyzed: X
- Anti-patterns found: Y
- Description-body mismatches: Z

**Critical Issues**:

- Issue 1: Description (file:line)
- Issue 2: Description (file:line)

**Recommendations**:

- Recommendation 1
- Recommendation 2

---

### Production Readiness (@prod-ready)

**Last Run**: YYYY-MM-DD
**Status**: ✅ Ready | ⚠️ Gaps | ❌ Blockers

**Summary**:

- Mock code in production: X instances
- Silent clamps: S
- Fallback code: Y instances
- Unimplemented features: Z

**Blockers**:

- Blocker 1: Description
- Blocker 2: Description

**Recommendations**:

- Recommendation 1
- Recommendation 2

---

### Code Quality (@analyze-clean-code)

**Last Run**: YYYY-MM-DD
**Overall Score**: X/10 ⭐

**Summary**:

- Critical issues: X
- Major issues: Y
- Minor issues: Z

**Critical Issues**:

- Issue 1: Description (file:line)
- Issue 2: Description (file:line)

**Recommendations**:

- Recommendation 1
- Recommendation 2
```

**Purpose**: Document findings from validation rules to track quality and readiness.

**Guidelines**:

- Update after each validation run
- Keep latest results at top
- Preserve historical results for audit trail
- Link to refactoring items when applicable
- Updated by: `/validate-changes`, `/validate-tests`, `/validate-prod-ready`, `/analyze-clean-code`

**Format for each validation**:

- **Last Run**: Date of validation
- **Status**: Overall pass/warning/fail indicator
- **Summary**: Key metrics and counts
- **Critical Issues**: Must-fix items
- **Recommendations**: Suggested improvements

#### 16. References

```markdown
## References

- Related changesets: [link]
- Design documents: [link]
- Feature requirements: [link]
```

**Purpose**: Link to related documentation.

#### 17. Wrap TODOs (formerly the Final Checklist)

**Required for the verification item (`references/changeset-verification.md` §9.5); otherwise include whenever there are tasks that must
run at wrap time.**

Concrete, self-contained tasks that `/wrap-context-docs` must execute before the changeset is archived, written as TODOs nested under the Wrap row — no `## Final Checklist` section. Items can be anything — documentation updates, changelog entries, file edits, external system changes. Not limited to any particular type. Tick each `[x]` only after it has been completed and verified.

```markdown
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] {Concrete task — specific enough to execute without re-reading the changeset}
```

**Examples of typical items:**

```markdown
- [wf 5] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs (and sync the Roadmap) ·
  - [ ] `src/stories/PDFVectorViewerRoadmap.mdx` — ProgressTable `{ id: 'F-4' }`: `status: 'planned'` → `'done'`
  - [ ] `src/stories/PDFVectorViewerRoadmap.mdx` — FeatureDemo F-4 rows: flip all `done: false` → `done: true`
  - [ ] `example/example-viewer/docs/changesets/YYYY-MM-DD-short-description.md` — write release-note file
  - [ ] `docs/example/example-editor/feature.md` — update API table with new endpoint
  - [ ] `example/README.md` — architecture diagram: apply the `### Architecture Diagram` update
  - [ ] `example/example-credits/README.md` — deep-module API section: apply the `### Deep-Module API` update
  - [ ] Notify #pdf-team Slack that F-4 has shipped
```

**When to add them:**

- **Always, for the one item every changeset owes**: `Verification executed — result recorded` (see
  `references/changeset-verification.md` §9.5). It is the item most easily lost between implementation and wrap, and the one that decides
  whether the PR proved anything
- Whenever there are tasks that can be forgotten between implementation and wrap
- The optional `/pr-wrap` steps this change needs (validate-tests, validate-prod-ready,
  analyze-clean-code, `/analyze-code-issues` — `.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, _Row TODOs_); `/pr-wrap`
  seeds its always-run steps itself and may add optional ones if the scope grows during the run. A
  step marked `(optional) … — run if <condition>` is decided by `/pr-wrap` at run time
- **`Full coverage and missing-tests analysis` — only for a significant surface of new
  behaviour.** It runs every coverage tier of each touched package (`/pr-wrap` 7.6a full mode), so
  the planner opts a PR in only when the PR **adds** a significant surface: a new module, service,
  endpoint, RPC, MCP tool, page or flow, or a new public API — where a dead path or an untested branch
  is likely and costly. A small incremental PR — a bug fix, a field, a branch or a parameter in
  existing code, a refactor, a test or docs change — does not carry it; its 7.6a runs PR-scoped,
  with no test run. Write it as a plain TODO (never `(optional)`), with the surface it covers:
  `  - [ ] Full coverage and missing-tests analysis (7.6a) — new <surface>`. `/pr-wrap` never adds
  it itself; the developer may add it to the Wrap row by hand at any time before the wrap runs
- `/story-red` always adds Roadmap sync TODOs from the MDX content
- `/stash-red` and a Stash-planned stack node always add the Stash publish (or manual-advice) TODOs `## Stash Tracker` lists
- A changeset with a `## Deferred Answers` section (`references/changeset-prerequisites.md` §13.5) always carries
  `Deferred answers carried into the history entries`, which is `/wrap-context-docs` step 7c
- A `Type: Refactor` changeset always carries them: a behaviour-preserving change wraps to a changelog entry plus only those dev-doc statements the move made false, and that list is derived at plan time — see the `code-restructuring` skill
- Any changeset can use them for any wrap-time obligation

**Guidelines**:

- Each item must be checkable without reading any other part of the changeset
- Be specific: name the exact file, field, or system to update
- Ticked `[x]` by `/wrap-context-docs` as each item is completed

## Changeset Lifecycle

**Nothing links to a changeset.** No stable document — `1-OVERVIEW.md`, a feature doc, a changelog
entry, a package `README.md` / `AGENTS.md` / `docs/` page — references a changeset or its
initial-discovery companion in `1-WIP/`, by link or by path (`.agents/profile/layout.md` § _Docs areas_ convention _Nothing links into `1-WIP/`_). Both are deleted at wrap; where a stable doc must name in-flight work, it names the PR
number.

### 1. Created (planning workflow)

**State**: New changeset document created
**Status**: `🚧 In Progress`
**Rows**: all ⬜ but the planning rows; every TODO `[ ]`

**Actions**:

- Companion `YYYY-MM-DD-feature-name-initial-discovery.md` already written (planning-phase Step 2)
- `<package-dir>/docs/todo/` and every in-scope `<package-dir>/docs/code-issues/` cross-checked (planning-phase
  Step 2b), with a verdict per relevant item in `## Prerequisites`
- Document created with full template, including `## Initial Discovery` linking to that companion
- Affected packages listed
- State A, State B, Delta defined
- Implementation milestones and acceptance tests planned as TODOs under the Green row, wrap
  obligations under the Wrap row

### 2. In Progress

**State**: Active development
**Status**: `🚧 In Progress`
**Rows**: ⬜ → ⏳ → ✅; each row's TODOs go `[ ]` → `[x]` (open or done, nothing between)

**Actions**:

- Milestone and acceptance-test TODOs ticked as completed / as they pass
- Each command seeds its _Row TODOs_ under its row when the row starts and ticks them
- Technical debt items added as discovered
- Decisions documented as made
- Under `#yolo`, each deferred-answer record listed in `## Deferred Answers` in the same commit
  that writes it (`references/changeset-prerequisites.md` §13.5)
- **Refactoring issues tracked** as discovered by validation rules
- **Validation results** added after each validation run

**Updated by**:

- `/green` - Fills each `## Prerequisites` row's **Outcome** cell (step 3.5a) and reconciles the
  deferred-work records to match (3.5b)
- `/update-context-docs` - Ticks the rows' TODOs the implementation completed
- Every step command - Marks its own `[wf <n>]` row ⏳ on start and ✅ / ⛔ / ➖ with evidence on
  finish ([the `pr-lifecycle` skill](../SKILL.md) § _Step contract_)
- The Red step (`/plan-red`, `/red`) - Creates acceptance tests, ticks its rows' TODOs, adds refactoring issues
- `tdd` - Adds refactoring issues from TDD phases and tracks test progress
- `coding` - Adds validation results and code quality findings
- `testing` - Adds test validation results and testing-related follow-up
- `code-cleaning` - Ticks completed cleanup/refactoring TODOs and adds results

### 3. Complete

**State**: All work finished
**Status**: `✅ Complete`
**Rows**: every row before Wrap ✅ or ➖, with no open TODO

**Prerequisites**:

- Every TODO under the rows before Wrap ticked `[x]` — milestones, Scope deliverables, acceptance tests passing
- Technical debt addressed or documented
- Every `## Prerequisites` row's **Outcome** cell filled (✅ resolved / ◐ partly / ➖ unchanged /
  ⛔ deferred), the restructure prerequisite executed, each record matching its Outcome — resolved
  records deleted, partly-addressed updated and left open with its remainder narrowed — and anything
  deferred carrying a TODO file with a named blocker and recorded consent
- Code quality validated
- **All validation results** show passing status
- **All refactoring issues** addressed or documented

**Actions**:

- Status changed to `✅ Complete`
- Ready for wrapping

### 4. Wrapped (`/wrap-context-docs`)

**State**: Applied to dev docs, deleted
**Status**: Deleted

**Actions**:

- Changeset applied to package READMEs and `packages/{pkg}/docs/`
- State B content merged into stable docs
- Delta, milestones, Scope sections removed from final docs
- **Refactoring Needed** section removed (issues should be resolved)
- **Validation Results** section removed (not preserved)
- Changeset **deleted**: `YYYY-MM-DD-changeset-name.md` (not archived)
- Companion **deleted**: `YYYY-MM-DD-changeset-name-initial-discovery.md` (not archived, not merged into package docs)
- Release note-style file written to `{group}/{pkg}/docs/changesets/YYYY-MM-DD-short-description.md`
- **Nothing links to that file.** A history entry is terminal: no stable document — an `AGENTS.md`,
  a `README.md`, a `docs/` page, a `docs/<area>/` feature doc — may reference an individual entry under
  the repository's release-note directory (named by the profile, `.agents/profile/layout.md` § _Package docs_) or `docs/<area>/*/changelog/`, in any form (a `See [changesets/…](…)` trailer, an
  `**Implementation**: see …` line, a parenthetical, a "Change History" list, or a **bare path in
  backticks** — the test is what it points at, not how it is spelled). An entry records one
  dated delta and is never revised, so a document stating current behaviour that links to one goes
  stale as soon as a later entry supersedes it. If the fact still matters, write the **fact** into
  the stable doc in State B. A single pointer at the repository's release-note **directory** (named by the profile, `.agents/profile/layout.md` § _Package docs_) is the
  permitted exception; links out of an entry — to PRs, stable docs, other entries — are free

## Cross-Package Changesets

A single changeset can span multiple packages:

```markdown
## Affected Packages

- **@wix/example-parser**: [README.md](../../example/pdf-native-parser/README.md)
  - [architecture.md](./pdf-native-parser/architecture.md) - Parser updates
  - [api-reference.md](./pdf-native-parser/api-reference.md) - New parse methods

- **@wix/example-server**: [README.md](../../example/example-server/README.md)
  - [integration.md](./example-server/integration.md) - Parser integration
  - [api-reference.md](./example-server/api-reference.md) - Updated endpoints

- **@wix/example**: [README.md](../../example/example/README.md)
  - [api-reference.md](./example/api-reference.md) - Client API updates
```

## Best Practices

### Do's ✅

- **Write the initial-discovery companion first** (`{slug}-initial-discovery.md`) and open the changeset with `## Initial Discovery`
- **List ALL affected packages** (even minor changes)
- **Describe State A and State B clearly** with technical specifics
- **Make milestones specific and measurable** (verifiable deliverables)
- **Define acceptance tests for each package** with file paths
- **Tick each row's TODOs** as work progresses
- **Document decisions and trade-offs** as they're made
- **Keep changeset timing-agnostic** (milestones, not dates)
- **Use relative markdown links** for cross-references

### Don'ts ❌

- **Don't modify dev docs directly** (use changeset workflow)
- **Don't include process instructions** in changeset (focus on technical outcomes)
- **Don't skip "Affected Packages" section** (required)
- **Don't create changeset without reading State A docs** (know current state)
- **Don't forget to link to feature/PRD docs** (maintain traceability)
- **Don't guess at package scope** (read code/docs first; persist that exploration in the discovery companion)
- **Don't skip Scope section** (required for tracking)
- **Don't skip Initial Discovery** (required; the companion file must exist)
- **Don't leave `Type` / `Behaviour` at a guess** (they decide whether a PRD is warranted, which
  template applies and what the first commit contains — settle them before writing the body)
- **Don't skip `## Verification`** (required for every `Type`; a change with no stated proof is not
  planned, and a reviewer reading the diff is not a method)
- **Don't declare a verification method and never run it** (`references/changeset-verification.md` §9.5 is executed and its result recorded
  — that is the Wrap-row TODO every changeset owes)
- **Don't merge discovery dumps into package docs** (wrap deletes the companion)

## Validation Checklist

**Before wrapping** (`/wrap-context-docs`):

- [ ] `{slug}-initial-discovery.md` exists next to the changeset (wrap deletes it; do not merge into package docs)
- [ ] Every row before Wrap ✅ or ➖, with no open TODO under it — milestones, Scope deliverables,
      acceptance tests passing — or each open one carrying its deferred-work record
- [ ] **`## Verification` executed and its result recorded** — the `Command` re-run, the `After`
      state observed and written down (for V4, the evidence attached and the consent line present)
- [ ] Technical debt addressed or documented
- [ ] Status changed to `✅ Complete`
- [ ] All affected packages listed with valid links
- [ ] State B clearly defined
- [ ] **All validation results show passing status**:
  - [ ] @validate-changes: ✅ Passed
  - [ ] @validate-tests: ✅ Passed
  - [ ] @prod-ready: ✅ Ready
  - [ ] @analyze-clean-code: Score ≥ 7/10
- [ ] **All refactoring issues** resolved or documented as acceptable technical debt

## Related Rules and Commands

**Related References**:

- `dev-doc.md` - Development documentation structure
- `feature-doc.md` - Feature documentation that drives changesets
- `pr-lifecycle/references/prd.md` - PRD documents that link to changesets
- `initial-discovery.md` - Explore / Discovery companion file next to the changeset

**Related Prompts**:

- `.agents/commands/update-context-docs.md` - Update changeset during development
- `.agents/commands/wrap-context-docs.md` - Apply changeset to dev docs when complete

**Related Skills**:

- `planning` - Create and maintain planning docs
- `tdd` - Drive implementation from failing tests
- `coding` - Review implementation and production readiness
- `testing` - Review test quality and failures
- `code-cleaning` - Perform cleanup and final wrap-up

**Workflow Integration**: the order of steps is this changeset's own `[wf <n>]` rows (`references/changeset.md` §1.5),
not a fixed chain. [the `pr-lifecycle` skill](../SKILL.md) § _Presets_ (read and run `references/presets.md`) holds the starting table for each kind
of change.
