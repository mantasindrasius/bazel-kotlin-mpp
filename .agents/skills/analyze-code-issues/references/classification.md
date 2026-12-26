# CRAP formula and dead code vs missing tests

## CRAP formula

`CRAP = complexity² × (1 − coverage)³ + complexity`

Join key is `(file, declaration line)`, never function name. A covered function scores exactly its complexity.

## Dead code vs missing tests

Uncovered is not unused. `code-analysis dead-code` (also included in `issues`) joins unused-export
/ unused-member / unused-local checks to the CRAP function table and classifies each symbol:

| Bucket            | Meaning                                                            | Action                                                                                   |
| ----------------- | ------------------------------------------------------------------ | ---------------------------------------------------------------------------------------- |
| **Dead**          | No production refs, no test refs                                   | Delete candidate — confirm by hand, record before deleting (`code-restructuring` step 2) |
| **Missing tests** | Production refs, not entered by any of unit / it / component / e2e | Add tests — do not delete                                                                |
| **Test-only**     | Tests import it, production does not                               | Public API or test helper — check consumers                                              |

TypeScript unused detection is syntactic (`createSourceFile`): export/import graph, unused locals,
and class-member reachability via `this.X` / `Class.X`. That last one is the linter blind spot
`noUnusedLocals` / `no-unused-vars` do not see. Python and Rust unused detection is name-occurrence:
a name that appears elsewhere is treated as referenced, so collisions are missing-tests rather than
dead.

For each finding, inspect before acting. Dynamic dispatch, package `exports`, and other packages'
imports are invisible to a `--path` scan. Missing-tests against a single `coverage/` directory
overstates the gap whenever another tier exercises the code — collect every coverage script the
package has.
