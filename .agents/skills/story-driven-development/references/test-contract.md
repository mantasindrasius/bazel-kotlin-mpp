# Story-driven development — test contract, integrity and per-PR workflow

What every feature PR must ship and how it is verified.

## Three-Layer Test Contract

Every feature PR ships three test layers — all must be green before merge.

**Layer 1 — Component Tests (browser)**  
One CT spec file per feature. Runs in a real browser, exercises the live render path. Build fixtures in Node tasks; assert in the browser (e.g. `getImageData()`, canvas snapshot). When the package has multiple render modes (e.g. canvas + SVG export), use `RENDER_MODES.forEach` so both modes run identical assertions.

**Layer 2 — Integration Tests (headless export)**  
One IT spec file per feature. Imports the module directly — no browser, no task bridge — validating the CPU/export path in isolation. Faster and more diagnostic than CT; catches implementation bugs before they reach the browser.

**Layer 3 — Semantic Verification**  
Pixel diffs against a reference renderer confirm visual similarity but cannot confirm semantic correctness (correct logic, correct coordinate math). Each feature uses the strongest available semantic check:

| Strategy                                             | When to use                                        |
| ---------------------------------------------------- | -------------------------------------------------- |
| Decode/parse output (QR, barcode, structured format) | Rendered output encodes verifiable structured data |
| Text extraction (OCR)                                | Text-rendering features                            |
| Pixel sample at computed coordinates                 | Color, geometry, transform features                |
| Pattern / periodicity check                          | Tiling and repeating features                      |

**Strict layer separation**: CT tests must not assert on the export output; IT tests must not mount a browser component. Overlap creates false coverage — gaps look covered but aren't.

## Test Integrity

> A failing test is a collaboration tool. A passing test built on a fallback is gaslighting.

A failing test tells the truth about the current state of the system. A passing test built on a workaround, fallback, or silent catch creates false confidence and makes it impossible to know when the system actually works.

**Forbidden patterns:**

| Pattern                                                                 | Why it is forbidden                                                           |
| ----------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Signalling success from an error handler                                | Masks a broken implementation — the test "passes" while hiding a real failure |
| Falling back to a simpler code path when the primary path fails         | The test exercises different code from what ships to users                    |
| Asserting on the wrong layer's output                                   | Violates layer separation — coverage gaps appear covered                      |
| Widening a threshold to make a failing assertion pass                   | Threshold must reflect expected quality, not what happens to pass today       |
| A "zero diff" that passes because both sides return a blank/stub result | Not a valid pass — the feature must actually be wired                         |
| Returning early from an error without failing the test                  | Every error in the implementation pipeline must surface as a test failure     |

**Rules:**

- If the primary render/compute path is broken → leave the test red and fix the underlying issue
- If a test cannot be made to work yet → do not merge the PR
- If a semantic assertion passes trivially → break-and-verify before merging

## Per-PR Workflow

Every feature PR follows this sequence — skipping any step is not permitted.

**Before implementation:**

1. Build the affected packages — confirm clean builds
2. Run the baseline — the existing tests of the files the story will change, and the suites its
   tests land in, must be green (`.agents/skills/testing/references/test-scope.md` § _Baselines_).
   The full suite is CI's

If any pre-existing test is failing, halt the row ⛔ with the failing test in **Result** — new code is
not written on a red baseline.

**After implementation:**

1. Run the test suite — all new tests must be green
2. **Break-and-verify**: temporarily revert or stub the feature and confirm new tests turn red, then restore
3. Inspect the output visually — confirm it matches the expected appearance
4. Run type-checking — no new type errors
5. Produce a side-by-side comparison of the new output vs the reference and attach it to the PR

**Storybook story rules:**

- A story must not be shown to the developer until `Stories.cy.tsx` (or equivalent smoke test) passes for it
- Story names use purpose-oriented naming — never PR numbers or feature IDs (F-N)
- CT assertions must be added and passing before the story is presented
