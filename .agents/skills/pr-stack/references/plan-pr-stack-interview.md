# `/plan-pr-stack` — Step 1: the interview

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

### Step 1: Interview — MANDATORY

**A Stash page as the input.** When the invocation names a Wix Stash page
(`https://bo.wix.com/stash/<slug>/`) — a roadmap, a spec, a plan someone published — load the
the profile's plan-source skill (`.agents/profile/tooling.md` § _Plan sources_) and read it
first: its items are the starting draft of
the slices, its order and stated dependencies the starting draft of the edges, and its open review
comments are requirements. **Its progress markers are claims** — check every item against the code
and GitHub (Rule 1) before the interview, and open the interview with the _Claims vs code_ table: an
item the page calls done but the code lacks is a slice or a prerequisite, an item the code already
has is not a slice. With an item after the URL (`/plan-pr-stack <stash-url> <item>`, typically
from `/stash-red`'s size check) the stack covers that one item and the rest of the page is context.
Settle the page's mode (editable / manual, Rule 2) here too, and say in the
decomposition question what the plan will publish to the page and when. The page never replaces a
question below.

**A migration tag in the invocation** (`/plan-pr-stack #mh-deep-modules …` — a `#tag` that names
`docs/*/migrations/<name>.md`; `.agents/skills/planning/references/migration-plan.md`), **or made
implicit** by an in-scope package's `<package-dir>/docs/02-PLANNING.md` (`**Tag:** implicit`). Read the
plan before the interview, and read the open PRs' claims (`.agents/skills/planning/references/migration-plan.md` § _Parallel work_):
a step or a file that another open PR or stack claims is not in reach for any node. The stack plans at the **advance** level with budget **L**: one plan
step as its own **migration node**, placed like a ground-softening node (`references/plan-pr-stack-kinds.md` § _A systemic restructure /
ground-softening node_), and M steps inside the nodes that touch their files. When the tag
is the **only** work in the invocation, the budget is **XL**: the stack's nodes are the next open
steps of the plan, in plan order, and the decomposition question settles how many. Open
`Missed migration step` TODOs of the tag come first in both cases. Show the chosen steps, their
sizes and the steps in reach that were not taken in the decomposition question. Every node's
changeset carries the `**Migration**` header line and a `## Migration` section with its decisions
(`.agents/skills/pr-lifecycle/references/changeset.md` §8.5). The stack-level decisions — which
step is the migration node, which steps were in reach and not taken, and why — go in the migration
node's `### Decisions`; every other node names the migration node there and records its own rows.
Each node's draft PR body carries its `## Migration` claim from the moment pass 1 opens it.
With no tag, a plan that an in-scope `<package-dir>/docs/02-PLANNING.md` names applies at the **hold** level: no
node may move against its _Compliance_ rules.

Run the interview from `.agents/skills/planning/references/planning-phase.md` **Step 1**
(What / Why / Where / Constraints / UX / Scope). Then ask the **stack-specific** questions:

0. **One PR, a stack, or a streak — before any slice.** One PR is a perfectly good outcome and the
   default; being invoked as `/plan-pr-stack` does not oblige a stack. Split only for a reason the
   rule names — two families in one diff, too large to review as one **and** a seam that ships a
   working capability per part, a part that must land first, or parallel work worth having — and say
   which. None holds → plan **one PR** through its kind's planning command (`/plan-red` for a feature)
   and stop here. Several PRs that are **not** all connected by dependency edges are a streak
   (`/plan-pr-streak`), not one stack. The criteria: `.agents/skills/pr-streak/SKILL.md` § _One PR, a stack, or a streak — plan the fewest PRs that do the job_. (Local edit — PR streaks: `.agents/profile/local-edits.md`.)
1. **Decomposition** — What are the natural, independently-shippable slices? (e.g. API/proto →
   server → client; or data layer → service → UI.)
2. **Kind, per slice — ask it before the edges.** For each slice, one question about the diff it
   will produce: _what does it do to observable behaviour?_ The answer is the slice's **family**, and
   the family decides which artifacts that node's pass 1 writes and what its pass-2 commit contains
   (`pr-stack/references/node-kinds.md` § _Node kinds_, and the matrix in `references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_).

   | Family                   | The diff                                                          | Kinds                                                                                                     |
   | ------------------------ | ----------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
   | **behaviour-adding**     | behaviour that does not exist yet                                 | Feature                                                                                                   |
   | **behaviour-changing**   | behaviour that exists and is wrong, or must become something else | Bug fix · contract change (behaviour-changing migration, deprecation, removal)                            |
   | **behaviour-preserving** | nothing observable changes; only the code that produces it moves  | Refactor / restructure · mechanical migration · infra & toolchain · test rebalance · test-style migration |

   Ask it per slice and **never infer it from the stack's overall purpose**. A stack that exists to
   ship a feature routinely carries a bug fix under it and a migration beside it; planning those as
   features is what produces a PRD for a move nobody observes and acceptance tests that accept
   nothing. A slice whose kind the user cannot settle is a slice whose **boundary is wrong** — two
   families in one diff — and splitting it here is free.

   **Propose the kind; the developer settles it.** State the family you read from the slice and the
   workflow that follows, per slice — then let them overrule it. If they name a different workflow,
   or the slice fits no listed kind, follow `references/plan-pr-stack-kinds.md` § _The matrix is the default routing, not a gate_:
   present the consequence, recommend, and record what they chose. What they may not overrule is
   that the node has **some** verification — that is the repo's rule, not the planner's preference.

   Settle, per slice, **how it will be proven** too — the highest rung of the verification ladder it
   can reach (V1 an executable test … V4 a scripted manual procedure with consent;
   `pr-stack/references/verification.md` § _Verification_). Where a slice can only reach V4, say so **now**: it
   needs the developer's consent, and that belongs with the decomposition rather than at 6e.

3. **Dependency edges** — for each pair of slices, does one _need_ the other, and at which level:
   only at the **compile** level (→ the other side publishes a stub; no ordering forced beyond the
   stub being below) or at **runtime / behaviour** level (→ it must be a real predecessor, and the
   dependent lands in a later green wave)? Record the edges as a graph, `a → b` meaning _b needs a_.
   **Do not ask which slice merges first** — that is derived in question 8, not volunteered.
4. **Ownership** — Which PR owns which API surface / files? (Each symbol has exactly one owning PR.)
5. **Stack size** — How many PRs? (Prefer the fewest that keep each PR independently reviewable and
   mergeable.)
6. **Trunk-merge safety — per slice, before green waves.** For each slice, answer: _if only this PR
   merged to `master`, would production deploy/runtime and local dev still work?_ Production and
   local dev **workflows** must stay intact (servers start, primary dev commands succeed, APIs the
   UI needs are served — even when behaviour is stubbed or empty). If the honest answer is no, name
   the mitigation in the plan (stub, servicer with safe default, dev-only dependency, deferred
   wiring) or split the slice — **do not** defer fixing production/local dev to a successor without
   documenting that successor as a hard merge blocker (which defeats independent merge). **Data:**
   breaking or wiping **local dev data** is fine — say so in the slice note so implementers know to
   reset. **Production data** (schema migrations, backfills, destructive transforms) is **not** fine
   to slip through: ask the developer explicitly here, and record approval or the agreed rollout in
   the node's changeset.
7. **Green waves** — for each PR, which predecessor-owned symbols does it _build on_? A stacked branch
   inherits its predecessors' **stubs, not their behaviour**, so a PR whose tests drive a
   still-stubbed predecessor cannot finish until that predecessor is green. Decide per symbol: code
   against the stub, inject a double at the test seam, or accept the sequencing. See the two
   independence properties in the `pr-stack` skill.

   Then group the PRs from the question-3 edges: **wave 1** is every PR that needs no predecessor
   _behaviour_ — the ones an implementer could start the minute the stack is planned; **wave k** is
   every PR whose unmet needs are all met by the waves below it. The grouping is **wider than the
   branch line** — several PRs share a wave, and a PR sitting sixth in the line can still be wave 1.

8. **The line, derived from the waves — do not skip this.** This is the step most easily skipped,
   and skipping it leaves each wave in whatever order its PRs happened to be named in above.
   Authority: `pr-stack/references/green-waves.md` § _Order inside a green wave_.

   - The line is the **waves concatenated**: all of wave 1, then all of wave 2, and so on.
   - **Inside a wave, blockers lead.** Sort by what waits on the PR — most transitive dependents
     first, PRs nothing depends on last. Break a tie with the most foundational PR first.
   - Every PR's predecessors sit in a strictly _earlier_ wave, so any intra-wave permutation is
     still a valid topological sort. Nothing forces this order, which is exactly why it must be
     **chosen** rather than inherited from the interview's phrasing.

   ```
   edges    n1 → n2, n3, n4, n5      n2 → n4      n5 → n6, n7, n8
   waves    1: n1     2: n2, n3, n5     3: n4, n6, n7, n8
   line     n1 · n5, n2, n3 · n4, n6, n7, n8      (bottom of the stack on the left)
                 wave 2 led by its blockers — n5 (3 dependents), n2 (1), n3 (none)
   ```

   **Everything about waves is written in node numbers `n1 … nN`, never PR numbers** — the whole
   grouping is decided here, before a single PR exists. `n<k>` is the `k` in branch `pr-k-<slug>`
   and the `K` in the title's `K/N`; it survives into the changesets and the PR descriptions
   unchanged. A PR number is used only to point at the **composition of an already-open PR**, which
   in a stack planned from scratch is nothing. See the `pr-stack` skill § _Node numbers_.

Present the **green waves first**, then the **stack order derived from them** (PR₁…PRₙ with one-line
scope + owned API + **kind** + **verification rung** each) and the predecessor/successor edges. The
kind belongs in the decomposition the user approves, not in the detail of pass 1: it is what says
this node gets no PRD, that one's commit is a restructure layout, and this third one is proven by a
baseline rather than by a test. Name the transitive-dependent count that
put each wave-leading PR where it is, and say what flattening the graph into a line cost — which PRs
could have been worked in parallel and now sit one above the other. **The decomposition is the
interview's last question, and nothing is created until the user has answered it** — it gathers
the input every later step plans from (slices, kinds, edges, rungs); it is not a review of produced
work, of which there is none yet. If they named a trunk
other than `master`, set `TRUNK` to that branch (the repo-default trunk stays `master` unless they
did).
