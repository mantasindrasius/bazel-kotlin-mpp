# Changeset template — milestones, verification, tests (§§ 9–11)

Sections of the changeset template (`.agents/skills/pr-lifecycle/references/changeset.md`) that plan and prove the change.

#### 9. Implementation Milestones

Written as TODOs nested under the Green row (or the kind's implementing row), not as a section:

```markdown
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
  - [ ] Milestone 1: Description
  - [ ] Milestone 2: Description
```

**Purpose**: Break implementation into measurable milestones.

**Guidelines**:

- Milestones should be specific and verifiable
- Each milestone represents substantial progress
- Ticked `[x]` as completed during implementation, by the row's command or `/update-context-docs`

#### 9.5. Verification — how this change is proven

**Required in every changeset, for every `Type`.** A code change with no way to tell whether it
worked is not an acceptable PR outcome, and "the reviewer reads the diff" is how a method is
_checked_, not a method. This section names the proof; `## Testing Plan` and `## Acceptance Tests`
below are its usual instantiation, not a substitute for declaring it.

```markdown
## Verification

**Method:** V<n><, and for V1 the shape: fail→pass or characterisation> — <one line naming the proof>
**Command:** `<the exact command a reviewer re-runs>`
**Before:** <the recorded state before the change. A **failing** test for V1-fail→pass; for
V1-characterisation a **green** result plus what would have broken it; baseline counts for V2;
the command's output for V3>
**After:** <what the same command must produce for this change to be correct — for a
characterisation test that is _still green_, which is the whole claim>

<For V1-characterisation, say what the test would have caught, since "green → green" is not
self-evidently a guardrail. For V2, the evidence that the baseline covers the code that moves. For
V3, the recorded before-output in full. For V4, the numbered steps, the evidence captured, and the
consent line.>
```

**A green before-state is valid, and for a behaviour-preserving change it is the normal one.** Do
not write a failing test into `**Before:**` to satisfy the placeholder — a false red-before claim is
worse than an honest `green (would fail if <X> changed)`, because a reviewer who re-runs it finds
the section already untrue.

**The ladder — pick the highest rung this change can actually reach:**

| Rung   | Method                                                                                                                                                                                          | Fits                                        |
| ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| **V1** | **An executable test, in one of the two shapes below** — an acceptance test (adds), a reproduction test (changes), a characterisation / preservation test written _before_ the move (preserves) | the default for every `Type`                |
| **V2** | **A recorded baseline that must still hold** — the existing suites, named and counted before the change and re-run after, **where they demonstrably cover the code that moves**                 | Refactor · mechanical Migration             |
| **V3** | **A deterministic command whose before- and after-output are recorded here** — a build, a type-check, a generated-artifact diff, an analyzer or coverage count, a benchmark                     | Infra · toolchain · performance             |
| **V4** | **A scripted manual procedure with recorded evidence** — numbered steps anyone can repeat, plus what was observed (log line, request id, dashboard panel, screenshot)                           | behaviour no harness in this repo can reach |
| **V5** | nothing                                                                                                                                                                                         | **never acceptable**                        |

**V1 has two shapes, and only one of them fails first:**

| Shape                   | The transition                                                                                          | Fits                                                                                                                  |
| ----------------------- | ------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| **V1-fail→pass**        | red before the change, green after                                                                      | an acceptance test for new behaviour · a reproduction test for a defect · a new-contract test                         |
| **V1-characterisation** | green before, green after — its value is that it **would have failed** had the change altered behaviour | a preservation test before a migration · a baseline-gap test before a restructure · a replacement test in a rebalance |

**Say which shape it is, and never claim a transition the test cannot make.** A characterisation
test never fails, so describing it as "fails before, passes after" makes the section uncheckable.
And a characterisation test proves behaviour _survived_ — it proves nothing about **coverage
equivalence**. A claim that one test covers what another covered is a measurement, so it needs the
**V3** command beside it (here: `cov-acc unique --tier <tier>`, before and after). A test rebalance
therefore carries both rungs: V1-characterisation for the replacements, V3 for the equivalence.

**Guidelines**:

- **Tests are the default, not the fallback.** Where a lower rung is chosen, name **what blocks the
  higher one**. "This code had no tests" is not a blocker — it is the reason to write one.
- **V2 is a claim about coverage, so prove the claim.** A baseline guards the change only if it
  executes the code that moves; name the suites and what they cover. A green baseline over an
  untested file is a coincidence, not a guardrail — so a V2 change that finds a gap writes the
  missing test (V1) for that gap **first**, before the move. That is the rhombus rule in
  the profile's test-style section (`.agents/profile/tooling.md` § _Test style_): coverage goes down a tier
  before the code above it moves.
- **V4 needs the developer's recorded consent** — `**Approved:** <who>, <date>` in the section.
  Choosing an unautomated guardrail is a judgment call about what the repo is willing to carry, and
  that is the developer's to make. Present what blocks V1–V3 and ask.
- **One method per behaviour, not one per changeset.** A change that adds an endpoint and upgrades a
  toolchain records V1 for the endpoint and V3 for the toolchain; a single line covering both proves
  neither.
- **It must be executed, not only declared.** The Wrap row carries the TODO
  `Verification executed — result recorded`, and `/pr-wrap` reads the recorded result before the PR
  leaves draft. A `## Verification` nobody ran is V5 with extra words.
- Never delete the section because the tests below already say it. The tests say _what runs_; this
  says _what would have caught the change being wrong_, which is the question a reviewer of a
  behaviour-preserving diff has no other way to answer.

#### 10. Testing Plan

````markdown
## Testing Plan

### Testing Strategy

**Determine Appropriate Test Level:**

The appropriate test level depends on the changeset scope:

- **E2E tests** when: Building complete features, user workflows, full API flows
- **Integration tests** when: Changing component interactions, DAO methods, service integrations, package boundaries
- **Unit tests** when: Modifying individual functions, algorithms, isolated logic

**Primary Test Approach:**
[Describe the most appropriate test level for this changeset and why]

**Example 1** (Full Feature - Async Export):

- **Test Level**: E2E
- **Why**: Complete user-facing feature with API, async processing, and storage
- **Approach**: Trigger export via API → Poll with wix-eventually → Verify archive contents

**Example 2** (DAO Method - Batch Update):

- **Test Level**: Integration
- **Why**: Changes how data is written to database, not full feature
- **Approach**: Call DAO method → Verify database state → Check side effects

**Example 3** (Algorithm - Data Transformation):

- **Test Level**: Unit
- **Why**: Pure function with deterministic input/output
- **Approach**: Call function with test data → Verify output structure and correctness

### Testing Options Analysis

#### Option 1: [Primary Testing Approach]

**Test Level**: E2E | Integration | Unit (choose based on changeset scope)
**Description**: [Detailed description of the most appropriate testing approach for this changeset]

**Scope**: What this test covers

- [Describe what needs to be tested based on changeset scope]
- [For features: Full workflow from trigger to completion]
- [For components/DAOs: Integration with dependencies]
- [For functions: Input/output with edge cases]
- Success and error scenarios
- Edge cases and boundary conditions

**Assertions**:

- **Strong assertion 1**: Specific, deterministic verification (e.g., "Archive contains exactly 3 files: data.json, metadata.xml, summary.txt")
- **Strong assertion 2**: Content verification (e.g., "data.json contains valid JSON with expected schema")
- **Strong assertion 3**: State verification (e.g., "Database record status = 'COMPLETED'")

**Reliability Considerations**:

- Deterministic: Test produces same result every time
- No false positives: Passes only when feature truly works
- No false negatives: Fails only when feature truly broken
- Timeout handling: Appropriate `wix-eventually` timeout for async operations
- Cleanup: Proper test data cleanup to prevent interference

**Implementation Location**: `packages/{package-name}/tests/{test-name}.e2e.test.ts`

#### Option 2: [Alternative/Complementary Approach]

**Description**: [Alternative testing strategy or complementary integration test]

**Scope**: What additional coverage this provides

- Specific integration between Package A and Package B
- Performance characteristics verification
- Error handling and recovery

**Assertions**:

- **Strong assertion 1**: [Specific verification]
- **Strong assertion 2**: [Specific verification]

**Trade-offs**:

- **Pros**: [Benefits of this approach]
- **Cons**: [Limitations compared to Option 1]

#### Option 3: [Unit-Level Testing]

**Description**: [Granular unit testing for critical components]

**Scope**: Isolated component/function testing

- Core algorithm verification
- Edge case handling
- Input validation

**Assertions**:

- **Strong assertion 1**: [Specific verification]
- **Strong assertion 2**: [Specific verification]

**Note**: Unit tests complement but do NOT replace end-to-end acceptance tests.

### Testing Principles Applied

**✅ Appropriate Test Level:**

- Choose test level based on changeset scope (E2E for features, Integration for components/DAOs, Unit for functions)
- Test at the highest appropriate level that provides confidence without unnecessary complexity
- E2E: Entry point to final outcome including all integrations
- Integration: Component/service interaction with real dependencies
- Unit: Isolated function/logic with deterministic inputs

**✅ Strong Assertions:**

- Verify actual outcomes, not just status codes
- Check file/data contents, not just existence
- Validate data structure and correctness
- Use exact values where possible, avoid ranges/margins unless testing uncontrollable factors

**✅ Deterministic Tests:**

- Same input produces same output every time
- No flaky tests due to timing, randomness, or external factors
- Controlled test data and environment
- Proper async handling with `wix-eventually` for timing-dependent operations

**✅ Complete Scope Verification:**

- Verify the entire scope of the change, not just partial results
- E2E: From entry point to final outcome including side effects
- Integration: Component interaction and actual integration with dependencies
- Unit: Function behavior including all branches and edge cases
- Don't stop at "operation initiated" - verify actual completion and results

**❌ Anti-Patterns to Avoid:**

- Testing at wrong level (E2E for function changes, Unit for full features)
- Checking only status codes/return values without verifying actual effects
- Using wide tolerance ranges for deterministic operations
- Testing only the "happy path" without error scenarios
- Over-mocking in acceptance tests (mock only what's outside changeset scope)
- Weak assertions like "array has length > 0" instead of verifying specific contents
- Testing less than the full scope of the change

### Async Operation Testing

**For async operations (exports, processing jobs, webhooks):**

```typescript
// Example pattern for async operation testing
await wixEventually.expect(
  {
    timeout: 30000, // Appropriate timeout for the operation
    interval: 1000, // Polling interval
  },
  async () => {
    // 1. Check operation completion
    const status = await getOperationStatus(operationId);
    expect(status).toBe('COMPLETED'); // Not 'IN_PROGRESS' or 'PENDING'

    // 2. Verify the actual outcome
    const result = await getOperationResult(operationId);
    expect(result).toBeDefined();

    // 3. Verify contents/data (not just existence)
    expect(result.files).toHaveLength(3);
    expect(result.files).toContainEqual(
      expect.objectContaining({
        name: 'data.json',
        size: expect.any(Number),
        contentType: 'application/json',
      }),
    );

    // 4. Verify actual file contents
    const fileContent = await downloadFile(result.files[0].url);
    const parsedData = JSON.parse(fileContent);
    expect(parsedData.items).toHaveLength(expectedItemCount);
    expect(parsedData.metadata.version).toBe('2.0');
  },
);
```
````

### Coverage Requirements

**Acceptance tests MUST cover (at appropriate test level):**

- **Happy path**: Successful flow with typical inputs/data
- **Error scenarios**: Expected error conditions and recovery
- **Edge cases**: Boundary conditions, empty data, maximum limits
- **Integration points**: Dependencies and boundaries within changeset scope
- **Actual effects verification**: Real outcomes, not just return values/status codes
- **Side effects**: State changes, database updates, file creation (if in scope)

### Test Data Strategy

**Controlled test data approach:**

- Use deterministic test data (no random values unless necessary)
- Create isolated test data per test (no shared mutable state)
- Clean up test data after test execution
- Use realistic data volumes for performance testing

````

**Purpose**: Plan comprehensive, rock-solid testing approach before implementation.

**Guidelines**:
- **Analyze thoroughly**: Take time to identify testing options and challenges
- **Prioritize end-to-end**: Primary acceptance tests should test the full workflow
- **Strong assertions**: Verify actual outcomes and contents, not just status
- **Deterministic**: Tests must be reliable and repeatable
- **Multiple options**: Document primary and alternative testing strategies
- **Trade-off analysis**: Explain pros/cons of different approaches
- **Created during planning**: Completed during the planning workflow before implementation begins
- **Referenced during implementation**: Used by planning and TDD-oriented workflows to create actual tests

#### 11. Acceptance Tests

```markdown
## Acceptance Tests

### @wix/package-1
- **E2E**: Full workflow test from X to Y with content verification (feature.e2e.test.ts)
- **Integration**: Package-1 to Package-2 integration with data validation (integration.it.test.ts)
- **Unit**: Core algorithm with deterministic assertions (core-logic.test.ts)

### @wix/package-2
- **E2E**: End-to-end user workflow covering all integration points (workflow.e2e.test.ts)
- **Integration**: External API integration with response verification (api-client.it.test.ts)
````

**Purpose**: Define specific test implementations that verify State B is achieved.

**Types**:

- **E2E tests**: Complete workflows from entry point to final outcome (for full features)
- **Integration tests**: Component/service interactions with real dependencies (for integrations/DAOs)
- **Unit tests**: Isolated function/logic testing (for algorithm/function changes)

**Guidelines**:

- **Choose test level based on changeset scope** - use Testing Plan analysis to determine
- **Group by affected package** with test type and file path
- **Descriptive test names** that explain what behavior/scenario is being tested
- **Reference Testing Plan** - tests should implement the strategies defined in Testing Plan section
- **Include file paths** for traceability (e.g., `batch-update.it.test.ts`)
- **Each test is also a TODO under the Green row** (or the kind's implementing row), ticked when it
  passes — by `@test-acceptance` as tests are implemented and verified

**Relationship to Testing Plan**:

- Testing Plan (Section 10): Determines APPROPRIATE test level and HOW to test (strategies, approaches, analysis)
- Acceptance Tests (Section 11): WHAT specific tests to implement at the determined level
