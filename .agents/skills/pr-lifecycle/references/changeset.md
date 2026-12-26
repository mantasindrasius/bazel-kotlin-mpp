---
description: Changeset document structure and requirements for tracking development changes
---

# Changeset Documentation

## Purpose

Changeset documents track **delta changes** (State A → State B) to development documentation across one or more packages. They are **living documents** during implementation and get wrapped into stable dev docs when complete.

**Key Concept**:

- **Development Documentation** = Read-only stable reference
- **Changeset Document** = Write-during-development delta tracker

## Changeset vs Development Docs

| Aspect        | Development Docs                                                           | Changeset Docs                         |
| ------------- | -------------------------------------------------------------------------- | -------------------------------------- |
| **Location**  | `{common,common-testing,packages}/*/README.md`, `packages/{package}/docs/` | `docs/<area>/1-WIP/YYYY-MM-DD-name.md` |
| **State**     | Read-only (State B only)                                                   | Writable (tracks A → B transition)     |
| **Purpose**   | Stable technical reference                                                 | Track changes during development       |
| **Lifecycle** | Permanent, updated via wrapping                                            | Temporary, deleted after wrapping      |
| **Content**   | Current implementation state                                               | Delta, milestones, acceptance tests    |

## Document Structure

### Required Sections

#### 1. Header Metadata

```markdown
# Changeset: {Feature/Change Name}

**Date**: YYYY-MM-DD
**Status**: 🚧 In Progress | ✅ Complete
**Type**: Feature | Bug Fix | Refactor | Migration | Infra | Test Rebalance | Test Style | Architecture Change
**Behaviour**: adds | changes | preserves
**Complexity**: 1–5 — <the signals that set it, in one line>
**Migration**: `#<name>` · advance | hold · budget S | M | L | XL · step <id> — only under a migration plan
**Streak**: `#<streak-slug>` · n<k> · stack `<letter>` | one-off — only on a node of a PR streak
```

**`Streak` is present only on a node of a PR streak** (`.agents/skills/pr-streak/SKILL.md`) —
one effort that mixes one-off PRs with registered stacks. Its fields:

| Field             | Value                                                                                                                       |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `#<streak-slug>`  | the streak's slug — the same on every node of the streak, stacked or one-off; the slug in its PR title group               |
| `n<k>`            | the node number across the **whole streak**, numbered as `pr-stack` numbers a stack's nodes (green waves, blockers first)   |
| `stack <letter>`  | the node's stack inside the streak — `a`, `b`, `c`, … in the order of each stack's lowest node number, stable afterwards    |
| `one-off`         | the node is in no stack: based on the trunk, registered in no `gh stack`, and carrying **no letter**                       |

So ``**Streak**: `#agent-tools` · n6 · stack `b` `` is node `n6 (stack b)`, title group
`(#agent-tools 6b/9)`; ``**Streak**: `#agent-tools` · n3 · one-off`` is `n3`, `(#agent-tools 3/9)`.
The same line sits in every changeset template's header, `restructure.md` included, and a renumber
of the streak updates it on each renumbered node's own branch. (Local edit — PR streaks:
`.agents/profile/local-edits.md`.)

**`Migration` is present only when a migration plan applies** — a migration tag in the invocation
or made implicit by an in-scope `<package>/docs/02-PLANNING.md` (advance), or a plan that an in-scope
`<package>/docs/02-PLANNING.md` only names (hold). With it comes the
`## Migration` section and its decisions (§8.5). Every later row reads the tag from this line, and
`/pr-wrap` step 7.4 scores the change against the plan
(`.agents/skills/planning/references/migration-plan.md`).

**Status progression**:

- `🚧 In Progress` - Active development
- `✅ Complete` - Ready for wrapping

**`Type` is the kind of change, and it decides the shape of the plan** — whether a PRD is warranted,
which template this document follows, what the first commit contains, and which command implements
it. Settle it **before** writing the rest of the document; a migration planned as a feature gets a
product-requirements document for a move nobody will observe, and a bug fix planned as a feature gets
acceptance tests instead of a reproduction.

**`Type` alone does not identify the kind — the `(Type, Behaviour)` pair does**, and every
dispatch reads the pair. `Type: Migration` covers both a contract change and a mechanical move, and
those two get opposite red steps; `Behaviour` is what separates them. Never route on `Type` alone:

| `Type`              | `Behaviour`                | The kind that dispatches                                                                                                                                                                                                                                                           |
| ------------------- | -------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Feature             | adds                       | Feature                                                                                                                                                                                                                                                                            |
| Bug Fix             | changes                    | Bug fix                                                                                                                                                                                                                                                                            |
| Migration           | **changes**                | **Contract change** — new-contract tests + preservation tests for what survives                                                                                                                                                                                                    |
| Migration           | **preserves**              | **Mechanical migration** — baseline + preservation tests                                                                                                                                                                                                                           |
| Refactor            | preserves                  | Refactor / restructure                                                                                                                                                                                                                                                             |
| Infra               | preserves                  | Infra / toolchain                                                                                                                                                                                                                                                                  |
| Test Rebalance      | preserves                  | Test rebalance                                                                                                                                                                                                                                                                     |
| Test Style          | preserves                  | Test-style migration — suites rewritten to fluent (`testing/references/fluent-style.md`)                                                                                                                                                                                           |
| Architecture Change | adds · changes · preserves | route on `Behaviour`; the `Type` is a scope label, not a workflow. **adds / changes** → Feature or Contract change. **preserves** → Refactor / restructure when the move is expressible as `code-restructuring` intents, else Mechanical migration (baseline + preservation tests) |

**`Behaviour` is the family `Type` belongs to**, and it is the field that actually governs:

| `Behaviour`   | `Type`                                                                                      | PRD                    | This document                                                                        | Proof, by default                                                                                                                                                                                   |
| ------------- | ------------------------------------------------------------------------------------------- | ---------------------- | ------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **adds**      | Feature                                                                                     | required               | this template                                                                        | failing acceptance tests                                                                                                                                                                            |
| **changes**   | Bug Fix · Migration (contract change) · Architecture Change                                 | only when user-visible | this template                                                                        | a reproduction test for a **defect**; for an intentional contract change, tests asserting the **new** contract plus preservation tests for the parts that survive — there is no defect to reproduce |
| **preserves** | Refactor · mechanical Migration · Infra · Test Rebalance · Test Style · Architecture Change | none                   | `Refactor` uses `pr-lifecycle/references/restructure.md`; the rest use this template | a recorded baseline that must still hold                                                                                                                                                            |

A change whose two halves land in different rows is **two changesets** — the moment a
behaviour-preserving diff alters an output, its baseline stops being a guardrail and becomes
something that has to be edited, which leaves nothing proving the move was safe. Full taxonomy,
including the boundary cases (a migration whose target API's semantics differ, a dependency upgrade,
performance work): `.agents/skills/pr-stack/references/node-kinds.md` § _Node kinds_, which is the same model whether or not the
change is part of a stack.

**`Complexity` is required on every changeset — stacked or standalone, whichever command planned it.**
It is a planning output, written for whoever sizes the implementer: an orchestrator, a subagent
launcher such as `/yolo-pr-stack`, or the developer choosing a model and effort for `/green`,
`/pr-wrap` or `/code-restructuring` by hand all read this one line instead of re-deriving the size of
the change from the diff. Score it when the changeset is written and re-score it in
the same commit as the red step if the failing tests showed the node is bigger or smaller than
planned. Take the **highest** score any row reaches, not an average:

| Score | The node, as planned                                                                                                                                                 |
| ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1** | ≤ 3 owned symbols, one package, unit-level tests, no Restructure Prerequisite, no inherited restructure                                                              |
| **2** | One package, a handful of owned symbols, still unit-level or in-memory tests                                                                                         |
| **3** | One package with integration tests, or an adapter / I/O seam, or a Restructure Prerequisite inside the package                                                       |
| **4** | More than one package, **or** concurrency / ordering semantics, **or** a data migration, **or** a proto / contract change, **or** an inherited restructure to repair |
| **5** | Several of the row-4 signals at once, or a design the changeset itself records as unsettled                                                                          |

The line names the signals (`3 — one package, integration tests, S3 adapter seam`), never just the
number: a score nobody can audit is a guess. It sizes the _implementer_; it does not change what the
node must prove. A score of 5 is a warning that the boundary may be wrong — say so in
`## Decisions & Trade-offs`.

**The changeset itself is never optional, for any `Type`.** It is what carries the background, State
A, State B and the verification method to whoever picks the work up without this conversation's
context. Only the PRD varies.

#### 1.5. Workflow

**Required, for every `Type`.** One `- [wf <n>]` line per step: its status, the command that runs
it, the step and one line of evidence. Commands never route to a successor and never parse a
section: they grep the rows, run their own and close it, and the next row says what comes next.
The line format, the grep one-liners, the presets per `(Type, Behaviour)`, the step contract and the
halt rules live in [the `pr-lifecycle` skill](../../pr-lifecycle/SKILL.md).

```markdown
## Workflow

- [wf 1] ✅ YYYY-MM-DD `/plan-red` Plan — PRD, changeset, initial discovery · PRD + this file
- [wf 2] ⬜ `/plan-red` Red — acceptance and failing lower-tier tests, committed ·
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
  - [ ] Milestone 1: Parser handles chunked PDFs
  - [ ] Acceptance: `feature.e2e.test.ts` passes
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `docs/example/example-editor/feature.md` — update API table with new endpoint
  - [ ] Validate tests (`/validate-tests`)
  - [ ] (optional) Production readiness validated (3) — run if the diff reaches server code
- …
```

**Guidelines**:

- **Every checkbox in a changeset is a TODO nested under the row that does it** (`  - [ ] …` /
  `  - [x] …`, two spaces, open or done only); no other section carries one. The planner writes the
  plan-derived TODOs — Scope deliverables, milestones (`references/changeset-verification.md` §9) and acceptance-test checkoffs (section 11 of the template, `references/changeset-verification.md`) under
  Green (or the kind's implementing row), the wrap obligations (§17) under Wrap **plus** the optional
  `/pr-wrap` steps this change needs (`.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_, _Row TODOs_; a small UI fix plans
  none, a production-code feature plans them; the full coverage analysis only for a significant
  surface of new behaviour, §17; `(optional) … — run if <condition>` leaves the call to
  `/pr-wrap`, which ticks a skip `— skipped: <reason>` and may add steps if scope grows) — and a command seeds
  its own _Row TODOs_ under its row when the row starts. A re-run resumes at the row's first open TODO
- The planning command writes the rows from the preset and adjusts them to the change. A row that
  cannot apply is ➖ with the reason, never dropped silently
- Keep them under `## Workflow`, directly after the header metadata, for people reading the file
- The developer may edit the rows at any time; commands follow them as written

#### 2. Initial Discovery

**Required.** First content section after `## Workflow`. Points at the companion Explore / Discovery
file in the same WIP directory. Full template and capture rules:
`.agents/skills/pr-lifecycle/references/initial-discovery.md`.

```markdown
## Initial Discovery

Full codebase exploration that grounded this plan: [initial-discovery.md](./YYYY-MM-DD-feature-name-initial-discovery.md).

State A below is distilled from that file. Do not duplicate grep traces or file dumps here.
```

**Purpose**:

- Make the planning exploration recoverable for later sessions without re-running the search
- Keep the changeset itself a delta document (State A / State B), not a tool-trace dump

**Guidelines**:

- The companion file is `docs/<area>/1-WIP/{changeset-slug}-initial-discovery.md`
- It must exist **before** this changeset is written (planning-phase Step 2)
- Combined conclusions live at the top of that file; each Explore pass is a separate section at the tail
- `/wrap-context-docs` deletes the companion with this changeset — do not merge it into package docs

#### 2.5. Prerequisites — Deferred TODOs, Code Issues, Open Deferred Answers, and Restructures

Read and run `.agents/skills/pr-lifecycle/references/changeset-prerequisites.md` § _2.5_.

#### 2.6. Concurrent PRs

**Required**, after `## Prerequisites`: the planner's concurrent-PR check result — a `Checked` line
and the risky open PRs with their mitigation (`.agents/skills/pr-coordination/references/concurrent-prs.md` § _Step 4_). (Local edit — concurrent PRs and living PR descriptions: `.agents/profile/local-edits.md`.)

#### 3. Affected Packages

Sections 3 (Affected Packages), 4 (Related Feature Documentation), 5 (Summary), 6 (Background) and 7 (Scope):
read and run `.agents/skills/pr-lifecycle/references/changeset-scope.md` § _3. Affected Packages_, then its other sections.

#### 7.5. Target size

**Required** when the change adds, moves or removes production code. One row for each target it touches, measured with
`python3 tools/flat-dependencies/lines.py <package>`; the plan estimates _After_, and the Wrap puts in what was measured.
The limit is 10,000 production lines (`docs/architecture/flat-dependencies.md` § _Size_). (Local edit — size of a target: `.agents/profile/local-edits.md`.)

```markdown
## Target size

| Target | Before | After | Treatment |
| ------ | ------ | ----- | --------- |
| `//crates/cad-x:cad-x` | 8,200 | 8,900 | none |
| `//crates/cad-y:cad-y` | 9,700 | 10,400 | ground-softening: #<PR> moves `<part>` first |
```

**Treatment** is one of: `none` (stays below) · `ground-softening` (the plan shows it would pass the limit: the split that
lands first, by its PR) · `sweep` (it passed the limit during the work: the plan PR of the split that follows).

#### 7.6. Edges that are not flat

**Required** when the change touches a `cad-*` crate. One row for each edge that is not flat in the code the work changes:
a line of the allowlist, or an edge from a target that implements something to the implementation of a deep module where its
`:api` or `-interface` belongs (`docs/architecture/flat-dependencies.md` § _Edges that are not flat_, planning rule 12). With no
such edge, the section is one line: `None: the work changes no code that uses an edge that is not flat.` (Local edit — flat dependencies, ground-softening and sweep: `.agents/profile/local-edits.md`.)

```markdown
## Edges that are not flat

| Edge | Code the work changes there | Treatment |
| ---- | --------------------------- | --------- |
| `//crates/cad-x:cad-x` → `//crates/cad-y:cad-y` | `src/z.rs`, the call of `Y::w` | ground-softening: #<PR> goes through `//crates/cad-y:api` first |
| `//crates/cad-x:cad-x` → `//crates/cad-v:cad-v` | `src/u.rs` | sweep: the cut needs the trait this PR adds to `cad-v:api`; plan PR #<PR> |
```

**Treatment** is one of: `ground-softening` (the cut lands first, by its PR) · `sweep` (the cut needs what this work brings,
or the edge came to light during the work: the plan PR of the cut that follows, named by the Wrap at the latest).

#### 7.7. Binary size

**Required** when the change touches a package with a `rust_binary` or `rust_test` target. The debug sizes (`fastbuild`) of
the binaries and test binaries of the packages the change touches, measured with
`python3 tools/flat-dependencies/binary_sizes.py <package>...`. **Before** is measured at the PR's first build of them — pass
2's build and baseline (`/plan-pr-stack` Step 6c), or `/plan-red` Step 7 — while the branch holds only its plan on its base; the Wrap
measures **After** with `--before <this changeset>`, and pastes the table it prints over this one. There is no threshold yet: the operator will add one later, as a
sign for a split (`docs/architecture/flat-dependencies.md` § _Size_, _The size of a binary_). (Local edit — binary size: `.agents/profile/local-edits.md`.)

```markdown
## Binary size

Debug build (`fastbuild`), `python3 tools/flat-dependencies/binary_sizes.py`. No threshold yet: the operator will add one as a split indicator.

| Target | Before | After | Change |
| ------ | ------ | ----- | ------ |
| `//crates/cad-x:cad-x_test` | 41.2 MiB | 41.9 MiB | +0.7 MiB (+1.7%) |
| `//crates/cad-x:boundary_test` | — | 38.0 MiB | new |
```

#### 8. Technical Changes

```markdown
## Technical Changes

### State A (Current)

Describe current implementation state:

- Current architecture
- Current APIs
- Current behaviors

### State B (Target)

Describe target implementation state:

- New architecture
- New APIs
- New behaviors

### Delta (What's Changing)

Specific changes per package:

#### @acme/package-1

- **Architecture**: Change description
- **API**: New endpoints/functions
- **Implementation**: Core algorithm changes

#### @acme/package-2

- **Integration**: How integration changes
- **Dependencies**: New dependencies
```

**Purpose**:

- **State A**: Document current implementation (before changes)
- **State B**: Document target implementation (after changes)
- **Delta**: Package-specific technical changes

**Guidelines**:

- State A and State B should be clear and specific
- Delta should map to affected packages
- Focus on technical details, not process

**Architecture diagram updates — when the delta changes what a diagram depicts.** A declared
architecture diagram (found per `planning-phase.md` Step 2 — package `AGENTS.md` first, then the
group-level `{group}/AGENTS.md`) is a stable doc like any other, so it is never edited during
development: the changeset is what _indicates_ the architecture is changing and _specifies_ the
update. When State B alters the depicted architecture — a component added, removed, split or
re-homed, a connection or data flow changing — add:

```markdown
### Architecture Diagram

- **Diagram:** `example/README.md` — group-level component topology (mermaid)
- **Update:** `example-training` gains a directed edge from `example-server`
  (training jobs stream per-page facts); no other nodes or edges change
```

The block names the diagram's file and format **exactly as declared** (`mermaid` is the default
when the declaration names no format) and states what changes in the diagram — specific enough
that `/wrap-context-docs` can apply it without re-reading the rest of the changeset. The wrap
applies the update to the diagram file and writes the diagram in State B (the topology as it now
is), never as a delta. A diagram update also earns a Wrap-row TODO (§17) so it cannot be
forgotten between green and wrap. Omit the block when the delta changes nothing a diagram depicts —
not every changeset owes a diagram update.

**Deep-module API updates — when the delta changes a deep module's exports.** A package whose
`README.md` carries the deep-module badge lists its API in an `## API` section: `### Deep Exports`
(the interface), `### Events` (the domain events it fires) and `### Shallow Exports` (every name outside code imports past it), one code block each — the contract is the `deep-modules`
skill (`.agents/skills/deep-modules/SKILL.md` § _The README — badge and API section_). When State B changes that interface or the events it fires, or adds, removes or
closes a shallow export — a moved symbol, a new caller of an internal module, a caller moved onto the
interface — or makes a package start or stop qualifying, add the block. It is **required** for every
package the change creates or extracts, or whose `__all__`, TypeScript index export, manifest dependencies, imports of other packages or boundary test it adds or changes: the verdict
against the skill's five criteria, a "no" included:

```markdown
### Deep-Module API

- **README:** `example/example-credits/README.md`
- **Verdict:** yes — badge added (all five criteria hold) | no — `<failed criterion>`; the README is left unchanged
- **Update:** `Deep Exports` — `model_hound_credits.usage` gains `CostEstimate`; `Events` — `EscrowOverdue`
  gains `overdue_since`; `Shallow Exports` — `model_hound_credits.usage.cost_estimate:CostEstimate`
  (server tests) leaves
```

The README's API section is updated during the Wrap, from this spec and re-measured against the tree,
so it earns a Wrap-row TODO (§17) like a diagram update. A "no" verdict is recorded in the block only.

#### 8.5. Migration — the decisions a migration plan took part in

**Required when the header has a `**Migration**` line**, at both levels, after
`## Technical Changes`. `### Decisions` records, one row each with the options not chosen and why:
the step this change takes and the steps in reach it did not take (advance), where in this
changeset the step is done (advance), the compliance check (both), and every design choice the
plan changed. `### Score` stays empty until `/pr-wrap` step 7.4 fills it. The rows and their rules:
`.agents/skills/planning/references/migration-plan.md` § _The changeset records the tag and the
migration decisions_.

```markdown
## Migration

**Plan:** `docs/<area>/migrations/<plan-name>.md` · **Level:** advance · **Budget:** M (Complexity 3)

### Decisions

| #   | Decision                   | Chosen                                                                              | Alternatives, and why not                                                                                                               |
| --- | -------------------------- | ----------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| M1  | Step                       | D1.5 — move `jobs/job_cost.py` to Credits                                           | D2.5 (L) — above budget · S2 — smaller, but the change edits `usage/usage_rates.py`, which imports `jobs.job_cost`, so D1.5 is in reach |
| M2  | Where the step is done     | Restructure Prerequisite                                                            | a Green-row TODO — the move is a pure restructure, so it runs before green and keeps the feature diff clean                             |
| M3  | Where the new setting goes | `UsageConfig` (module A)                                                            | `config.py` — against C2                                                                                                                |
| M4  | Compliance                 | C1–C8: none planned against; one new edge, `usage → credits`, which the plan allows | —                                                                                                                                       |

### Score

(filled by `/pr-wrap` step 7.4)
```

The step's work is a TODO under the row that does it (Green, or the Restructure Prerequisite),
like every other deliverable. Reference the plan by its path in backticks. A row that changes
during the work is edited in place with `— changed in <row>: <reason>`.

#### 9.5. Verification — how this change is proven

Sections 9 (Implementation Milestones), 9.5 (Verification), 10 (Testing Plan) and 11 (Acceptance Tests):
read and run `.agents/skills/pr-lifecycle/references/changeset-verification.md` § _9.5_, then its other sections as the change needs them.

#### 13.5. Deferred Answers — the questions this change decided under `#yolo`

Sections 12 (Technical Debt & Production Readiness), 13 (Decisions & Trade-offs), 13.5 and 14 (Refactoring Needed):
read and run `.agents/skills/pr-lifecycle/references/changeset-prerequisites.md` § _13.5_, then its other sections as the change needs them.

#### 17. Wrap TODOs (formerly the Final Checklist)

Sections 15 (Validation Results), 16 (References) and 17: read and run
`.agents/skills/pr-lifecycle/references/changeset-wrap.md` § _17_.

## Changeset Lifecycle

Read and run `.agents/skills/pr-lifecycle/references/changeset-wrap.md` § _Changeset Lifecycle_.
