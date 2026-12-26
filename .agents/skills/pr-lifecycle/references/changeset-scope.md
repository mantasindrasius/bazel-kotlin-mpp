# Changeset template — packages, summary, background, scope (§§ 3–7)

Sections of the changeset template (`.agents/skills/pr-lifecycle/references/changeset.md`) that name what the change touches and why.

#### 3. Affected Packages

**CRITICAL**: List ALL packages with documentation changes.

```markdown
## Affected Packages

**CRITICAL**: List ALL packages with documentation changes:

- **@acme/package-1**: [README.md](../../{common,common-testing,packages}/package-1/README.md) - Description of changes
  - [architecture.md](./package-1/architecture.md) - Specific changes
  - [api-reference.md](./package-1/api-reference.md) - API updates
- **@acme/package-2**: [README.md](../../{common,common-testing,packages}/package-2/README.md) - Description of changes
  - [integration.md](./package-2/integration.md) - Integration changes
```

**Purpose**:

- Identifies which package documentation will be updated
- Provides links to READMEs and detailed docs that will change
- Used by `/wrap-context-docs` to know what to update

#### 4. Related Feature Documentation

**Optional but recommended**: Link to feature documents or PRDs that drive these technical changes.

```markdown
## Related Feature Documentation

References to feature docs (if applicable):

- [Feature Document](../ft/{product-area}/feature-name.md)
- [PRD Document](../ft/{product-area}/1-WIP/PRD-YYYY-MM-DD-*.md)
```

**Purpose**: Bidirectional linking between user requirements and technical implementation.

**`## Plan Page Tracker`** (after it) — required when the change was planned from a plan page
(`/plan-red`, or a `/plan-pr-stack` node whose input was a plan-page URL). It is the page's whole
policy for this PR: URL and item, when it was read, whether the agent may publish (_editable_) or
must advise the developer (_manual_), what each publish writes, the review threads and their
disposition, and the page's claims checked against the code. Template and rules: the profile's
plan-source skill (`.agents/profile/tooling.md` § _Plan sources_). The publishes
themselves are TODOs under the rows that make them; no step decides one on its own.

#### 5. Summary

```markdown
## Summary

Brief description of what is changing in the technical implementation.
```

**Guidelines**:

- 2-3 sentences
- High-level overview
- Focus on WHAT is changing, not WHY

#### 6. Background

```markdown
## Background

Why these technical changes are needed.
```

**Guidelines**:

- Explain motivation and context
- Reference architectural decisions
- Explain technical debt or limitations being addressed

#### 7. Scope

**CRITICAL**: High-level deliverables of the change — what it delivers, not where it stands.

```markdown
## Scope

- **Package Documentation**: Update package READMEs and dev docs
- **Implementation**: Complete code changes across affected packages
- **Testing**: All acceptance tests passing
- **Integration**: Cross-package integration verified
- **Technical Debt**: Production readiness gaps addressed
- **Code Quality**: Linting, type checking, and code review complete
```

**Purpose**:

- Names the deliverables; their progress is the TODOs the planner nests under the row that
  delivers each (`references/changeset.md` §1.5) — implementation under Green, documentation under Wrap — never a checkbox here
- Validated by `$code-cleaning wrap the context docs` before wrapping

**Update Responsibility**: See `.agents/skills/code-cleaning/references/update-context-docs.md` for the scope update responsibility matrix.
