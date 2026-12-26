# Handling difficult tests

## Overview

When you encounter a test that's challenging to make pass:

## Step 1 — Stop and Analyze

- What makes this test difficult?
- Is the API design problematic?
- Are there missing dependencies?
- Is the test exposing a design flaw?

## Step 2 — Halt the Row With the Analysis

When quality code cannot get past it, halt the row ⛔. Result names the test and the core issue; the
summary's _Needs you_ explains clearly:

- Which test is challenging
- Why it's difficult
- What the core issue is
- Potential approaches you've considered

## Step 3 — Put the Decision as Options

Phrase each decision as options the developer answers on re-invocation:

- "a) redesign the API to make this testable, b) …"
- "a) add a dependency injection point here, b) …"
- "a) split this into smaller units, b) …"

## Step 4 — Never Compromise

**Do NOT**:

- Skip the test "temporarily"
- Remove assertions to make it pass
- Add `any` types to bypass TypeScript
- Use ranges/tolerances unless testing uncontrollable factors
- Add test-only code branches in production code
- Mock away the actual behavior being tested
