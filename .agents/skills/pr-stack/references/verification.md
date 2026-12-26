# Verification of a node

## Verification — required in every node, whatever its kind

A code change with no way to tell whether it worked is not a reviewable PR. Every node's changeset
carries a **`## Verification`** section (`pr-lifecycle/references/changeset.md` §9.5) naming the method, and the method
is the highest rung of this ladder the node can actually reach:

| Rung   | Method                                                                                                                                                                                                                                                                                                           | Typical kind                    |
| ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------- |
| **V1** | **An executable test** — either **fail→pass** (an acceptance test, a reproduction, a new-contract test) or **characterisation**: green before and after, its value being that it _would have failed_ had behaviour changed (a preservation test, a baseline-gap test, a rebalance replacement). Name which shape | every kind, by default          |
| **V2** | **A recorded baseline that must still hold** — the existing suites, named and counted before the change and re-run after, _where they demonstrably cover the code that moves_                                                                                                                                    | refactor · mechanical migration |
| **V3** | **A deterministic command whose before- and after-output are recorded in the changeset** — a build, a type-check, a generated-artifact diff, an analyzer or coverage count, a benchmark. A reviewer must be able to re-run it                                                                                    | infra · toolchain · performance |
| **V4** | **A scripted manual procedure with recorded evidence** — numbered steps anyone can repeat, plus what was observed (log line, request id, dashboard panel, screenshot). For behaviour no harness in this repo can reach                                                                                           | rare, and it needs consent      |
| **V5** | nothing                                                                                                                                                                                                                                                                                                          | **never acceptable**            |

**Tests are the default, not the fallback.** Pick the highest rung the node can reach, and where a
lower rung is chosen, name in the changeset **what blocks the higher one**. "This code had no tests"
is not a blocker — it is the reason to write one, and for a behaviour-preserving node it is the
rhombus rule in the `testing` guide: coverage goes down a tier _before_ the code above it moves.

**V2 is a claim about coverage, so prove it.** A baseline only guards the change if it executes the
code that moves; name the suites and what they cover. An untested file's green baseline is not a
guardrail, it is a coincidence — so a V2 node that finds a gap writes the missing test (V1) for that
gap first, in its own pass-2 commit.

**V4 needs the developer's recorded consent** — `**Approved:** <who>, <date>` in the section — because
choosing an unautomated guardrail is a judgment call about what this repo is willing to carry, and
that is the developer's to make, not the planner's. Present what blocks V1–V3 and ask.

**V5 stops planning.** A node whose changeset has no `## Verification`, or whose method is "the
reviewer reads it", is not planned yet — do not cut its branch. Reviewing a diff is how a method is
checked; it is not a method.

The section is **executed, not just declared**: the node's Wrap row carries a
`Verification executed — result recorded` TODO, and the recorded result is what `/pr-wrap` reads
before the PR leaves draft. A `## Verification` nobody ran is the same as V5.
