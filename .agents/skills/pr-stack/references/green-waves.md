# Green waves and the order of the line

## Order inside a green wave — blockers to the front

> **"Wave" means a group of PRs — nothing else in `/plan-pr-stack`.** Its two sweeps over the stack
> are **Pass 1** (plan and open every PR) and **Pass 2** (red every PR), renamed precisely so that
> `Wave 1` can only ever mean _the PRs that can be started immediately_. `/fix-pr-stack` and
> `/merge-pr-stack` still call their own landing sweeps waves; those are passes over an existing
> stack, never a grouping, and green waves barely arise there. Where either reading is possible,
> this skill spells the grouping **green wave**.

Topological order fixes only part of the line. For most positions several PRs are eligible, and
leaving that to the order the PRs happened to be named in during the interview is the default
mistake — it costs the stack throughput for nothing. Resolve it in three steps:

1. **Group into green waves.** Wave 1 is every PR that needs no predecessor _behaviour_ — the ones
   an implementer could start this minute. Wave _k_ is every PR whose unmet needs are all met by the
   waves below it. This grouping is **wider than the branch line**: several PRs share a wave, and a
   PR sitting sixth in the line can still be wave 1.
2. **Concatenate the waves** — all of wave 1, then all of wave 2, and so on. That much is forced by
   the real dependency edges.
3. **Sort inside each wave by what waits on the PR**: most transitive dependents first, PRs nothing
   depends on last. Break a remaining tie with the reading order you would have chosen anyway —
   usually the most foundational PR first.

Step 3 is free. Every PR's predecessors sit in a **strictly earlier** wave, so _any_ permutation
inside a wave is still a valid topological sort — which is exactly why nothing forces the order and
why it has to be chosen.

```
edges    n1 → n2, n3, n4, n5      n2 → n4      n5 → n6, n7, n8

waves    1: n1     2: n2, n3, n5     3: n4, n6, n7, n8
                      (n4 waits on n2; n6–n8 wait on n5)

                        · marks a wave boundary; bottom of the stack is on the left

✓ line   n1 · n5, n2, n3 · n4, n6, n7, n8
         wave 2 led by its blockers — n5 (three dependents), then n2 (one), then n3 (none)

✗ line   n1 · n3, n2, n5 · n4, n6, n7, n8
         n3 blocks nothing, yet six PRs now land behind it
```

Three reasons, all consequences of the stack landing bottom-up:

- **A blocker's position is how long everything above it waits.** n5 at the foot of its wave holds
  n6–n8 behind two unrelated merges; at the head of it, it clears first and its subtree follows.
- **A dependent's ancestor set stays honest.** Every PR below a dependent is in its history, so a
  leaf sorted low puts its commits in the history of PRs that consume nothing from it.
- **The PR that can merge first should be the one most work is queued behind** — not the one that
  happens to be smallest or was described first in the interview.

The `K/N` group in the PR titles _is_ this order, and each changeset's `**Wave:** k of m` is the
same decision seen from the other side. Settling both at planning time is what avoids renumbering
the whole stack later.
