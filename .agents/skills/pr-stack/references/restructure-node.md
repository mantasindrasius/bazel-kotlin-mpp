# A restructure node in a stack

## A restructure node — and declaring the rewrite it inflicts

The behaviour-preserving family has one member with stack-specific consequences, so it gets its own
rules. Occasionally planning's Step 2b (see the
[`deferred-work`](../../deferred-work/SKILL.md) skill) finds a code issue that sits in the **seam every
node builds on**, or in a file more than one node has to edit. Absorbing that into a feature node is
forbidden by the boundary contract — it buries a reviewable change under a mechanical one — so it
becomes **its own node in this stack**, placed immediately before the first node that needs it
(PR₁ when it is the ground the whole stack builds on). `/plan-pr-stack` never opens a PR outside
the stack: a ground-softening or code-improvement change the user approved is `gh stack init` /
`gh stack add` like any other layer, not a sibling PR off the trunk. Landing it first is merge
order, not a second stack.

Its artifacts are the **Refactor / restructure** row of the kinds matrix (`references/node-kinds.md` § _Node kinds_) — no PRD, the
restructure changeset template, a pass-2 commit that is the plain-language layout plus the recorded
baseline rather than stubs and failing tests, and `/code-restructuring` as its `/green` — which writes
the `plan.jsonl` from the layout, checks and dry-runs it, applies it, and **deletes the plan in the
commit that applies it**, so successors inherit the applied tree, not a spent plan
(`code-restructuring` step 8). Its verification is
normally **V2**: the recorded baseline must still hold, `restructure apply` having changed no
behaviour. Where the baseline does not cover what moves, the missing test is written **first** (V1) —
that gap is the commonest reason a restructure lands broken.

What is specific to a stack is not the artifacts but the **blast radius**, and that is the rest of
this section.

**The rule that makes this work: a restructure node never blocks the planning of the nodes above
it.** They are planned, stubbed and red-tested against the structure **as it is today** — the
pre-restructure structure. Planning cannot wait for an execution that happens in `/green`, and
planning against a layout nobody has produced yet is guesswork.

The price is accepted up front rather than discovered: **when the restructure node greens, the nodes
above it break.** Stubs move, imports move, red tests fail differently. That is expected, and
repairing them is later-stage work — not a planning defect and not a reason to reorder the stack.

What keeps it orderly is the declaration. **Every node above a restructure node carries this
section**, next to its `## Inherited Dependencies`:

```markdown
## Inherited Restructure — expect rewrite

PR 2 (`pr-2-fill-flow-split`) restructures code this PR's surface and tests sit inside. This PR is
planned against the **pre-restructure** structure on purpose — planning could not wait for an apply
that happens in that PR's `/green`.

| What moves         | From → To                                                | Owned by | Effect here                                         |
| ------------------ | -------------------------------------------------------- | -------- | --------------------------------------------------- |
| `fillPdfFlow`      | `fill-pdf-flow-service.ts` → `flow/fill-orchestrator.ts` | PR 2     | this PR's stubs and 6 red tests import the old path |
| `AnalyzerFallback` | deleted; callers move to `analyzer-port.ts`              | PR 2     | 2 red tests construct it directly                   |

**Repair**: after PR 2's `/green` lands, run `/pr-stack-rebase` here, then fix the fallout in **a new
commit on this branch** — never an amend of the planning or red commit, and never an edit to PR 2
from here. Each red test must still fail **for this PR's own missing implementation** afterwards; one
that went green was satisfied by the restructure, which means it was never testing this PR — raise it.
```

Without that section the implementer reads the breakage as somebody's mistake and "fixes" it by
editing the restructure node, which is exactly the two-PRs-one-symbol collision the whole ownership
model exists to prevent.
