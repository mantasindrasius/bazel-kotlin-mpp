# Investigate an Issue

A structured approach to investigating a technical issue. Run by `/investigate`. For the TDD troubleshooting workflow, read [tdd](../../tdd/references/tdd.md).

## Step 1 — Make analysis and plan

Analyze the possible causes:

- What is the issue symptom?
- What are the potential root causes?
- What are the possible fixes?

Create a fix plan with prioritized approaches.

## Step 2 — Create the investigation document

Create `tmp/investigation-<YYYY-MM-DD-HH-MM>.md`:

```markdown
# Investigation: [Issue Description]

**Date**: YYYY-MM-DD HH:MM
**Issue**: [Brief description]
**Severity**: Critical/High/Medium/Low

## Symptoms

- Symptom 1
- Symptom 2

## Possible Causes

1. Cause 1 (most likely)
2. Cause 2
3. Cause 3

## Investigation Plan

1. [ ] Test hypothesis 1
2. [ ] Test hypothesis 2
3. [ ] Implement fix

## Troubleshooting Steps

[Detail steps taken]

## Findings

[Document discoveries]

## Solution

[Final fix implemented]

## Prevention

[How to prevent in future]
```

The document has a header (date and time, issue description, severity), an analysis (symptoms observed, possible root causes prioritized, the investigation plan with checkboxes), a process (steps taken, tests created, findings discovered) and a resolution (solution implemented, verification steps, prevention strategies).

Output this to the user, so the document survives in a long-running conversation's context and summary:

```
**CRITICAL FOR CONTEXT & SUMMARY**
Investigation document: tmp/investigation-<YYYY-MM-DD-HH-MM>.md
```

## Step 3 — Choose the module for the investigation

Prefer creating a new module, so the investigation does not interfere with production. Use an existing module only when necessary. Do not interfere with production code unnecessarily.

## Step 4 — Troubleshooting sequence

Use the TDD methodology ([tdd](../../tdd/references/tdd.md)):

1. **Red**: write a failing test that reproduces the issue.
2. **Green**: fix it with a minimal implementation.
3. Iterate red and green for feedback.

Do not guess without testing.

## Step 5 — Create verbose output

Make a lot of verbose output, to assert what is succeeding, what is failing, and the progress through the investigation.

## Step 6 — Time the investigation

Take the time from the computer's time: the actual time spent, not the wall clock.

## Report formats

### Start of the investigation

```markdown
## 🔍 Investigation Started

### Issue

**Description**: [Issue summary]
**Severity**: [Critical/High/Medium/Low]

### Investigation Document

Created: `tmp/investigation-<YYYY-MM-DD-HH-MM>.md`

### Analysis

**Symptoms:**

- Symptom 1
- Symptom 2

**Possible Causes (prioritized):**

1. Most likely cause
2. Secondary cause
3. Tertiary cause

### Plan

1. [ ] Test hypothesis 1 - [description]
2. [ ] Test hypothesis 2 - [description]
3. [ ] Implement fix based on findings

### Approach

- **Module**: [new test module | existing module]
- **Method**: TDD (red-green cycle)
- **Output**: Verbose logging enabled

### Next Steps

1. Use `.agents/skills/tdd/references/tdd.md` to iterate through red-green cycles
2. Document findings in investigation document
3. Update progress as investigation proceeds

**Time tracking**: Started at [time]
```

### During the investigation

Track in the investigation document: each hypothesis tested (`- [x]`), the results observed, the conclusions drawn and the next steps identified. Update the document frequently with findings, and never leave it incomplete.

### After the investigation

Complete the investigation document, and record the prevention strategies:

```markdown
## ✅ Investigation Complete

### Root Cause

[Description of actual root cause]

### Solution Implemented

[What was fixed]

### Verification

- [x] Issue reproduced successfully
- [x] Fix implemented
- [x] Fix verified working
- [x] Tests passing

### Prevention

- Recommendation 1
- Recommendation 2

**Total Time**: [X hours/minutes]
```

Related: `/visual-inspection`, `/red`, `/green`, `/fix-tests`.
