# Migrate row of `/green`

## Step 0.9 — A Migrate Row (test-style): no red gate

A **Migrate** row has no red tests by design, so steps 1 and 2 do not apply and _nothing is red_ is
not a halt here. Instead (`.agents/skills/testing/references/fluent-style.md` § _Migrating a suite_):

1. **Before-state present.** The changeset's `## Verification` records, per suite, the test titles,
   count, coverage of the production files it exercises and the fluent score with per-test rows.
   Missing → halt ⛔: the Plan row is incomplete.
2. **Baseline green.** Run each suite; anything red that is not recorded as pre-existing is a halt ⛔.
3. **Rewrite** the suites to fluent with whatever toolkit fits — test files only; a production file
   in the diff is a halt ⛔ (that is another kind of change).
4. **After-state.** Same tests green, every before-title still asserted (a renamed test mapped to its
   old title), coverage not lower, each suite's score ≥ 8 with its per-test rows. Record it beside
   the before-state.

Then continue at step 3 (the row's TODOs) and close the row with the after-state in **Result**.
