# Plan Feature Development — Step 6: the testing strategy

Step 6 of the changeset creation process in `.agents/skills/planning/references/plan-ft-dev.md`: decide the test level, analyze the testing requirements, design the Testing Plan and the acceptance tests, and validate the approach.

## Step 6: Plan Testing Strategy

**CRITICAL**: Take extra time to analyze and plan rock-solid testing options. This is where you ensure production readiness on first deploy.

### 6.1: Determine Appropriate Test Level

**Question to answer**: "What is the appropriate test level for this changeset scope?"

**Determine test level based on changeset scope:**

- **E2E tests** when:
  - Building complete user-facing features
  - Full API workflows with multiple services
  - End-to-end user journeys

- **Integration tests** when:
  - Changing component interactions
  - Modifying DAO methods or database operations
  - Service-to-service integrations
  - Package boundary changes

- **Unit tests** when:
  - Modifying individual functions or algorithms
  - Pure logic changes with deterministic I/O
  - Isolated utility functions

### 6.2: Analyze Testing Requirements

For each affected package, analyze **at the determined test level**:

- **Scope boundaries**: What is being changed? (full feature, component, function)
- **Test entry point**: Where does the test start? (API, component method, function call)
- **Dependencies**: What other packages/services are involved?
- **Verifiable outcomes**: What are the concrete results? (data saved, state changes, return values)
- **Async operations**: Long-running processes? How to verify completion?
- **Data verification**: What specific data/content needs validation?

**Example 1** (Full Feature - Async Export):

```
Test Level: E2E (complete user-facing feature)

Entry point: POST /api/export
Scope: Full export workflow across multiple services
Dependencies: Export service, worker queue, storage service

Outcomes to verify:
  - Export status = COMPLETED
  - Archive exists at storage location
  - Archive contains expected files (data.json, metadata.xml)
  - File contents are correct and complete

Test approach:
  - Trigger export via API
  - Poll with wix-eventually (30s timeout)
  - Verify archive contents and data
```

**Example 2** (DAO Method - Batch Update):

```
Test Level: Integration (database interaction change)

Entry point: dao.batchUpdateUsers(users)
Scope: How data is written to database
Dependencies: Database, DAO layer

Outcomes to verify:
  - All records updated in database
  - Updated fields have correct values
  - Timestamps updated correctly
  - Transaction handling works

Test approach:
  - Call DAO method with test data
  - Query database directly to verify
  - Check transaction rollback on error
```

**Example 3** (Algorithm - Data Transformation):

```
Test Level: Unit (pure function change)

Entry point: transformData(input)
Scope: Data transformation logic
Dependencies: None (pure function)

Outcomes to verify:
  - Output structure matches schema
  - Edge cases handled (empty, null, special chars)
  - All input formats covered

Test approach:
  - Call function with various inputs
  - Assert exact output structure
  - Test all branches and edge cases
```

Whatever the level, the tests are **fluent** (`fluent-tests` skill,
`.agents/skills/testing/references/fluent-style.md`) — plan the builders, matchers or drivers they
need as part of the testing plan, including when the suite they join is not fluent.

### 6.3: Design Testing Options

**Create Testing Plan section** in changeset with multiple testing strategies **at the appropriate level**:

**Example A** (E2E Test for Full Feature):

```markdown
## Testing Plan

### Testing Strategy

**Test Level**: E2E
**Why**: Complete user-facing feature spanning multiple services

### Testing Options Analysis

#### Option 1: Full E2E Test (Primary)

**Test Level**: E2E
**Description**: Test complete export workflow from API trigger to archive verification

**Scope**:

- API call to initiate export
- Async processing with wix-eventually
- Archive creation and storage
- File contents verification

**Assertions**:

- Export status = COMPLETED
- Archive contains exactly 3 files: data.json, metadata.xml, summary.txt
- data.json contains all 10 expected records (deterministic)
- Database record status = 'COMPLETED'

**Implementation Location**: `packages/export-service/tests/export-workflow.e2e.test.ts`
```

**Example B** (Integration Test for DAO Method):

```markdown
## Testing Plan

### Testing Strategy

**Test Level**: Integration
**Why**: Changes how DAO writes to database, not a full feature

### Testing Options Analysis

#### Option 1: DAO Integration Test (Primary)

**Test Level**: Integration
**Description**: Test batch update DAO method with real database

**Scope**:

- Call DAO.batchUpdate() with test data
- Verify database state directly
- Check transaction behavior

**Assertions**:

- All 5 records updated in database
- Updated fields have exact expected values
- Timestamps updated within acceptable range (< 1s)
- Transaction rolls back on error

**Reliability Considerations**:

- Use test database with isolated test data
- Clean up test records after test
- Deterministic test data (5 specific users)

**Implementation Location**: `packages/user-service/tests/user-dao.it.test.ts`

#### Option 2: Unit Test (Complementary)

**Description**: Test SQL generation logic in isolation
```

**Example C** (Unit Test for Algorithm):

```markdown
## Testing Plan

### Testing Strategy

**Test Level**: Unit
**Why**: Pure function with deterministic input/output, no external dependencies

### Testing Options Analysis

#### Option 1: Unit Test (Primary)

**Test Level**: Unit
**Description**: Test data transformation function with various inputs

**Scope**:

- Call transformData() with test inputs
- Verify output structure and values
- Test all branches and edge cases

**Assertions**:

- Output matches expected schema for typical input
- Empty array input returns empty array output
- Null values handled correctly
- Special characters escaped properly
- All code branches covered

**Implementation Location**: `packages/export-service/tests/transform-data.test.ts`
```

### 6.4: Define Acceptance Tests

After planning testing strategy at the appropriate level, list specific tests to implement (each is also a TODO under the Green row, ticked when it passes):

**Example A** (E2E Feature):

```markdown
## Acceptance Tests

### @wix/export-service

- **E2E**: Complete export workflow from trigger to verified archive contents (export-workflow.e2e.test.ts)
- **E2E**: Export failure scenario with proper error handling (export-error-handling.e2e.test.ts)
- **Integration**: Export service to storage service integration (storage-integration.it.test.ts)
```

**Example B** (Integration DAO):

```markdown
## Acceptance Tests

### @wix/user-service

- **Integration**: Batch update DAO method with transaction verification (user-dao-batch-update.it.test.ts)
- **Integration**: Batch update error handling and rollback (user-dao-error-handling.it.test.ts)
- **Unit**: SQL generation for batch updates (batch-update-sql.test.ts)
```

**Example C** (Unit Function):

```markdown
## Acceptance Tests

### @wix/export-service

- **Unit**: Data transformation with typical input (transform-data.test.ts)
- **Unit**: Data transformation edge cases (transform-data-edge-cases.test.ts)
```

**Key Principles for Acceptance Tests**:

1. **Test at appropriate level**: Based on changeset scope (E2E/Integration/Unit)
2. **Descriptive names**: Test name explains the behavior being tested
3. **Reference Testing Plan**: Tests implement strategies defined in Testing Plan
4. **Strong assertions**: Specify what will be verified (not just "works correctly")
5. **File paths**: Include for traceability

### 6.5: Validate Testing Approach

Before finalizing, validate:

- [ ] Is the test level appropriate for the changeset scope?
  - Full features → E2E
  - Components/DAOs → Integration
  - Functions/algorithms → Unit
- [ ] Does primary test cover the complete scope of the change?
- [ ] Are we verifying actual outcomes (data, state, effects) or just return values?
- [ ] Are assertions deterministic or using loose ranges?
- [ ] Are we testing at the right level without over-mocking or under-testing?
- [ ] Do we handle async operations properly (wix-eventually if needed)?
- [ ] Does the test give confidence the change works correctly?

**If answer to any question is unsatisfactory, refine the Testing Plan.**
