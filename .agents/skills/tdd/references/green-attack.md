# `/green-attack` — Exploratory Green Implementation

## Workflow row

Follows the `pr-lifecycle` skill (`.agents/skills/pr-lifecycle/SKILL.md`). It owns no
preset row: it runs as a row only when the developer swaps it into a Green row, and invoked by hand
outside a row it changes no `## Workflow` row. As a row, it closes per its outcome:

- **✅** only when every red test the row is responsible for passes **and** the diff is
  production-quality — the diagnostics and temporary checks removed. Result: the commit SHA and the
  red → green count.
- **⛔** otherwise — the normal outcome of an exploration. Result: the likely root cause in one line;
  the options go in the summary's _Needs you_ (for example a) swap the row back to `/green` with these
  findings, b) another `/green-attack` on approach X, c) re-plan). The findings are written into the
  changeset (_Documentation Updates_ below) and committed with the row; exploratory diagnostics are
  reverted, and only production-quality progress is committed.
- **⛔** also for the stack gates in step 0, with the evidence in Result.

**Row TODOs** (as a row only):

- Stack rebased, ancestor-functionality gate passed (step 0 — stack branch only; `.agents/skills/tdd/references/green-stack-gate.md`)
- Failures identified (1)
- Findings written into the changeset (_Documentation Updates_)
- Diagnostics reverted, production-quality progress committed

Step 0 and its sub-steps 0a and 0b (stack branch only) run before step 1, from `.agents/skills/tdd/references/green-stack-gate.md` (§ _Step 0_, § _Step 0a_, § _Step 0b_, and § _Step 0 in /green-attack_ for the differences).

### Step 1 — Run Tests to Identify Failures

**Run the test suite to see current state:**

```bash
# one test file through the runner — `yarn test <file>` runs whole tiers (testing/references/test-scope.md)
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```

Capture:

- Which tests are failing?
- What error messages appear?
- What functionality is missing?
- What edge cases are broken?

### Step 2 — Switch to Plan Mode

**CRITICAL**: Switch to Plan mode for exploratory thinking:

```
On Cursor: use the SwitchMode tool to switch to 'plan' mode.
On other harnesses: enter the harness's plan mode (in Claude Code, `/plan`).
```

**Reason for Plan mode:**

- Need to explore multiple approaches without committing
- Can think through complex scenarios collaboratively
- User can guide exploration direction
- Better for discussing trade-offs and unknowns

### Step 3 — Exploratory Implementation (in Plan Mode)

**This differs from `/green`**: The explicit goal is **not actually to make the tests pass**. The purpose is to:

- Dig into the failure and understand root causes
- Exercise plausible fixes and see what happens
- Learn how close we are to a solution
- Uncover assumptions and constraints

**Spend maximum effort and maximal iterations**:

- Modify code with different approaches
- Add diagnostics and logging
- Adjust dependencies
- Try real, production-quality adjustments
- Do **everything** you can to dig into the root cause

**Important**: Don't stress about finishing all the way to a passing suite. Try real adjustments that might unblock the failure.

### Step 4 — Success Metrics

It is **perfectly acceptable** if tests still fail at the end. The success metric is:

- **What did we uncover?**
- **How much progress toward the root cause?**
- **What assumptions were validated or busted?**
- **What lessons were learned?**

### Step 5 — Critical Rules

**STRONGLY FORBIDDEN**:

- ❌ Skipping tests
- ❌ Deleting tests
- ❌ Commenting out failing tests
- ❌ Using `.skip` or `.only`
- ❌ Starting exploration on a stack branch without `/pr-stack-rebase` and the ancestor-functionality gate
- ❌ Implementing a predecessor-owned symbol (even as an experiment)

**Better to keep tests failing** to convey real status of implementation.

## Output Format

````markdown
## 🔬 Green-Attack Exploration Report

### Test Status

**Initial state:**

```bash
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```

- X tests failing
- Y tests passing
- Key failures: [list main issues]

**Final state:**

```bash
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
```

- X tests failing (changed from initial)
- Y tests passing (changed from initial)
- Progress: [improvement percentage or description]

### Plan Mode Exploration ✅

**Switched to Plan Mode**: ✅

**Approaches Explored:**

1. **Approach A**: [description]
   - What was tried
   - What happened
   - What was learned

2. **Approach B**: [description]
   - What was tried
   - What happened
   - What was learned

3. **Approach C**: [description]
   - What was tried
   - What happened
   - What was learned

### Changes Made

**Files Modified:**

- `src/feature.ts` - [what was changed and why]
- `src/helpers.ts` - [what was added for diagnostics]

**Diagnostics Added:**

- Logging at key points
- Debug output for state inspection
- Temporary validation checks

**Dependencies Adjusted:**

- [Any dependency changes attempted]

### Key Lessons Learned

**Assumptions Validated:**

- ✅ [Assumption that turned out correct]
- ✅ [Another validated assumption]

**Assumptions Busted:**

- ❌ [Assumption that was wrong]
- ❌ [Another incorrect assumption]

**Unexpected Behavior:**

- [Surprising behavior discovered]
- [Another unexpected finding]

**Useful Insights:**

- [Technical insight gained]
- [Another learning point]

### Root Cause Progress

**Understanding Level**: [None → Partial → Good → Complete]

**What we know now:**

- [Key finding 1]
- [Key finding 2]
- [Key finding 3]

**What's still unclear:**

- [Unknown 1]
- [Unknown 2]

**Likely root cause**: [Best hypothesis based on exploration]

### Next Steps Recommended

**Immediate Actions:**

1. [Next experiment to try]
2. [Code area to focus on]
3. [Missing instrumentation to add]

**Alternative Approaches:**

- Option A: [description and pros/cons]
- Option B: [description and pros/cons]

**⛔ Needs you** (when the row halts):

- [Decision about requirements/constraints, with options a) … b) …]
- [Decision about approach preference, with options a) … b) …]

### Documentation Updates

**If changeset exists**, add exploration findings:

```markdown
### Green-Attack Exploration (YYYY-MM-DD)

**Goal**: Explore [feature] implementation approaches

**Findings**:

- [Key lesson 1]
- [Key lesson 2]

**Progress**: [X% toward passing tests]

**Next Actions**:

- [Recommended next step]
```

### Summary

**Technical Outcome**: [Tests still failing | Some progress | Closer to solution]

**Learning Journey**: [High-level summary of what was discovered and value gained]

**Row**: [✅ <commit>, N/N green | ⛔ <likely root cause>] — inside the skill's summary
````

## Workflow Summary

```
/green-attack invoked
       ↓
0. If stack branch: /pr-stack-rebase, then ancestor-functionality gate
   (halt ⛔ if a required ancestor is still a stub)
       ↓
1. Run tests to see failures (Agent mode)
       ↓
2. Switch to Plan mode (Cursor: SwitchMode tool; Claude Code: `/plan`)
       ↓
3. Explore implementation approaches (Plan mode)
       ↓
4. Try multiple approaches, add diagnostics
       ↓
5. Document findings and learnings
       ↓
Close the row ✅ / ⛔ and report exploration results (tests may still fail ✓)
```

**Key Difference from `/green`**:

- `/green`: Plan → Implement → Tests must pass
- `/green-attack`: Plan → Explore directly → Tests may still fail (learning is the goal)

## When to Use

Use `/green-attack` when:

- Tests are complex and you need to explore
- Root cause is unclear and need investigation
- Want to try multiple approaches collaboratively
- Learning and discovery is more valuable than immediate passing tests
- Need user guidance on which direction to pursue

Use `/green` when:

- Tests are straightforward
- Implementation approach is clear
- Ready to commit to an approach
- Want tests to pass in one go

**Stack branches:** both `/green` and `/green-attack` run `/pr-stack-rebase` and the
ancestor-functionality gate before doing anything else. See `/green` and the `pr-stack` skill.
