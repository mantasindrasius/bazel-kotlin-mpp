# Testing standards

## Test Quality Requirements

- Tests must be **deterministic** - no random values, no timing dependencies
- Tests must be **isolated** - each test runs independently
- Tests must be **readable** - use BDD-style descriptions
- Tests must **validate real behavior** - no false positives

## What to Test

**Red Phase checklist**:

- [ ] Happy path scenarios
- [ ] Edge cases and boundary conditions
- [ ] Error conditions and validation
- [ ] Integration points if applicable

## Test File Naming

- Unit tests: `*.test.ts`
- Integration tests: `*.it.test.ts`
- E2E tests: `*.e2e.test.ts`
