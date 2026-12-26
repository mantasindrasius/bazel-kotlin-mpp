# Validate Production Readiness

This command validates that code is ready for production deployment by checking for mock code, development fallbacks, silent clamps, TODO markers, and unused code.

## Context Documents

**Expect in context**:

- Changeset document (`docs/<area>/1-WIP/YYYY-MM-DD-*.md`) - tracks implementation progress
- PRD document (`docs/*/1-WIP/YYYY-MM-DD-*.md`) - tracks requirement changes

**Use these documents to**:

- Review "Technical Debt & Production Readiness" section
- Validate all tracked debt is addressed
- Update "Validation Results" section in changeset
- Tick the row's technical-debt TODO, if it has one

## When Invoked

1. **Check for context documents**:
   - Read changeset if provided
   - Review "Technical Debt & Production Readiness" section

2. **Identify changed files**:
   Run `.agents/skills/coding/references/changed-files.md` § _Identify the changed files_ (no filter: every changed file).

3. **Scan for production readiness issues**.

## Checks to Perform

### Mock/Fake Code in Production

Search for patterns that indicate test code leaked into production:

- `mock`, `Mock`, `MOCK`
- `fake`, `Fake`, `FAKE`
- `stub`, `Stub`, `STUB`
- `spy`, `Spy`
- `jest.fn()`, `vi.fn()`

**Exception**: Files in `test/`, `__tests__/`, `*.test.*`, `*.spec.*`

### Development Fallbacks

Look for fallbacks that bypass production behavior:

- `|| 'default'` without proper configuration
- `process.env.NODE_ENV === 'test'` in production code
- `if (isDevelopment)` blocks with different behavior
- A default that silently picks an environment, endpoint, region or mode when its setting is
  missing — fail at startup instead (the review bot rates this P1)

### Failure Reported as Success

The review bot rates these P0, so they block like mock code:

- A `catch`/`except` that logs and returns a success value, an empty result or `None`
- A refusal or error mapped to an OK status, a `200`, or a tool result without its error flag
- A cleanup or rollback that runs only on the success path

### Silent Clamps

A **silent clamp** cuts a caller's input down to a cap and goes on as if the request were met. The
caller is an agent tool call, an MCP tool call or an RPC/REST request; the caller never learns that
part of the request was dropped. The target: an input over a cap is **refused** with a validation
error that names the field, the cap and the remedy (`row_ids holds 420 ids; one job takes at most
200 — split them into 3 calls`). Look in changed production code for:

- `min(<caller value>, <CAP>)`, `max(1, min(...))`, `[:limit]`, `islice`, a loop that `break`s or
  marks the rest "skipped" once `len(...) >= limit`
- A cap applied on one code path and refused on another (a hosted and a local branch)
- A schema bound (`maxSize`, `max`) above the server's own cap — the schema then invites the
  request the server cuts
- A per-item outcome (skipped, not found) that is recorded but never reaches the caller's result

Report each as 🔴. A clamp is acceptable only when the response says what happened: a page size
capped on a paged read that returns a next cursor, or a result that names the clamped value
(`limit_clamped_to: 200`). Internal arithmetic (backoff, derived defaults) is not a clamp.

**Origin:** conversation `01a249cb`, 2026-12-06 — `annotate_column` took 420 `row_ids` per job,
labelled 200 and dropped 220 with no error; the agent found the gap only from a blank-row count.

### Data in Logs, URLs and Telemetry

- New log lines, telemetry fields, URLs or query strings that carry user input, model output,
  tokens or secrets
- A secret read from a source that non-master environments can write

### TODO/FIXME Markers

Find unresolved work items:

- `TODO:`
- `FIXME:`
- `HACK:`
- `XXX:`

Determine if they should be:

- **Resolved before merge** — the default. A marker in code this changeset wrote is unfinished work,
  not documentation.
- **Recorded as deferred work** — a `<package-dir>/docs/todo/` file naming the blocker, the refuted
  alternatives and, for **planned** scope, the developer's recorded decision (their answer to a ⛔
  halt — `.agents/skills/pr-lifecycle/SKILL.md` § _Halts_). Cross-check: every
  marker this changeset introduced should either be gone or traceable to a file in `<package-dir>/docs/todo/`
  (`deferred-work` skill). A marker with neither is a silent scope cut — report it as ⚠, not ✅.
- **Pre-existing debt in code this changeset only passed through** — a
  `<package-dir>/docs/code-issues/` record and somebody's future Step 2b problem, not a blocker here.
- **`TODO(pr-<k>)`** — a stack planning stub. Owned by PR _k_; a hit for **this** PR's own `k` is a
  blocker, a hit for another `k` is not this PR's business.
- Converted to a tracked issue (`/tech-backlog`) when it is long-lived technical work rather than a
  gap this changeset left.

### Unused Code

Identify dead code:

- Unused imports
- Unused variables
- Unreachable code
- Commented-out code blocks

### Console Statements

Find debug output:

- `console.log`
- `console.debug`
- `debugger` statements

## Output Format

````markdown
## Production Readiness Report

### Files Analyzed

- X production files
- Y test files (excluded from checks)

### Issues Summary

| Category                        | Count | Status |
| ------------------------------- | ----- | ------ |
| Mock code                       | X     | 🔴/✅  |
| Dev fallbacks / silent defaults | X     | 🔴/✅  |
| Failure reported as success     | X     | 🔴/✅  |
| Silent clamps                   | X     | 🔴/✅  |
| Data in logs, URLs, telemetry   | X     | 🔴/✅  |
| TODO/FIXME                      | X     | ⚠️/✅  |
| Unused code                     | X     | ⚠️/✅  |
| Console statements              | X     | ⚠️/✅  |

### Issues Detail

#### 🔴 Must Fix Before Merge

1. **[file:line]** Mock implementation in production
   ```typescript
   // problematic code
   ```

#### ⚠️ Should Address

1. **[file:line]** TODO marker
   - Content: "TODO: implement validation"
   - Recommendation: Create issue or implement

#### ✅ Acceptable

1. **[file:line]** TODO with issue reference
   - Content: "TODO(#123): optimize query"
2. **[file:line]** TODO backed by a deferred-work record
   - Content: "TODO: analyzer port wiring"
   - Record: `<package-dir>/docs/todo/2026-09-02-analyzer-port-wiring.md` — blocker named, consent recorded
3. **[file:line]** `TODO(pr-3)` — a stub owned by another stack PR, not this one

### Verification

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)
# the PR's tests only — .agents/skills/testing/references/test-scope.md
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```
````

## Update Changeset

If changeset document exists:

1. **Update Validation Results** section:

```markdown
### Production Readiness (`/prod-ready`)

**Last Run**: YYYY-MM-DD
**Status**: ✅ Ready | ⚠️ Gaps | ❌ Blockers

**Summary**:

- Mock code in production: X instances
- Silent clamps: S
- TODO/FIXME markers: Y (of which Z backed by a `<package-dir>/docs/todo/` record, W unaccounted for)
- Unused code: Z

**Blockers**:

- [List must-fix items]

**Added to Technical Debt**:

- [List items added]
```

2. **Tick the row's technical-debt TODO**, if it has one, when all items are addressed.

3. **Add issues** to **Refactoring Needed** section under `### From `/prod-ready``.

## Reference

- **Command**: `/validate-prod-ready`
- **Rules**: `.agents/skills/coding/references/coding-practices.md`, `.agents/skills/pr-lifecycle/references/changeset.md`
- **Correctness classes beyond readiness** (wiring, races, boundaries, state): `/review-bar`,
  `.agents/skills/coding/references/review-bar.md`
