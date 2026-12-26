# `/plan-pr-stack` — node kinds, routing, verification and the restructure node

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

### Node kinds — settle one per node — the kind picks its `## Workflow` preset

Every node carries the **kind** settled in Step 1 question 2. This command does not re-specify the
per-kind workflows — it uses the procedure of the command that owns each one, states what that
node's two commits must contain, and gives the node's changeset the `## Workflow` preset for its
kind (`.agents/skills/pr-lifecycle/references/presets.md` § _Presets_). The preset's rows after the
guardrail say what implements the node; this command never does. Authority for the taxonomy, the
boundary cases and the verification ladder: `pr-stack/references/node-kinds.md` § _Node kinds_ and
`pr-stack/references/verification.md` § _Verification_.

| Kind                                                                     | Pass 1 writes (commit 1)                                                   | Pass-2 commit (this node's "red" step)                                                                                                | Procedure it uses                                                                                                   | `## Workflow` preset          |
| ------------------------------------------------------------------------ | -------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | ----------------------------- |
| **Feature**                                                              | PRD + changeset + discovery                                                | owned stubs + failing acceptance tests + failing unit/it tests                                                                        | `/plan-red` Steps 7–9 (Steps 6d–6f, `references/plan-pr-stack-red-steps.md`)                                        | **feature**                   |
| **Bug fix**                                                              | changeset + discovery; PRD only when user-visible                          | the **reproduction test**, red _for the defect_, + any stub it needs                                                                  | `/reproduce` (Step 6c-ter)                                                                                          | **bugfix**                    |
| **Contract change** — behaviour-changing migration, deprecation, removal | changeset + discovery; PRD only when user-visible                          | tests asserting the **new** contract + preservation tests for what survives. **No reproduction**: an intentional change has no defect | `/plan-red`'s behaviour-changing path + `/plan-tdd-migration`'s preservation technique (Step 6c-ter, second branch) | **feature** (contract change) |
| **Refactor / restructure**                                               | changeset (restructure template) + discovery, **no PRD**                   | the layout, callers and hand seams in plain language + recorded baseline; **no** `plan.jsonl`, **no** acceptance tests                | `/code-restructuring` Steps 1–4 (Step 6c-bis)                                                                       | **restructure**               |
| **Mechanical migration**                                                 | changeset (`Type: Migration` · `Behaviour: preserves`) + discovery, no PRD | recorded baseline + behaviour-preservation tests wherever the baseline does not cover what moves                                      | `/plan-tdd-migration` (Step 6c-quater)                                                                              | **migration**                 |
| **Infra / toolchain**                                                    | changeset (`Type: Infra`) + discovery, no PRD                              | the verification command + its recorded before-state                                                                                  | `/plan-ft-dev` for the changeset (Step 6c-quater in pass 2)                                                         | **infra**                     |
| **Test rebalance**                                                       | changeset (`Type: Test Rebalance`) + discovery, no PRD                     | the lower-tier tests that must exist **first** (V1-characterisation) + the **V3** equivalence measurement                             | `/plan-test-rebalance` (Step 6c-quinquies)                                                                          | **rebalance**                 |
| **Test-style migration**                                                 | changeset (`Type: Test Style`) + discovery, no PRD                         | each suite's **V2** before-state — titles, count, coverage, fluent score with per-test rows                                           | `/plan-ft-dev` for the changeset; `.agents/skills/testing/references/fluent-style.md` § _Migrating a suite_         | **test-style**                |

**Which rows the two planning commits close.** Commit 1 closes the preset's **Plan** row (row 1).
Commit 2 closes the row that owns the guardrail — **Red** for feature and bugfix, **Preservation
tests** for migration, **Red — replacement tests** for rebalance — and, for restructure, infra and
test-style, whose row 1 _is_ the plan plus its baseline or before-output (for test-style, each
suite's recorded before-state), it is row 1 that closes in commit 2.
The draft is readied by the Wrap row (`/pr-wrap` step 9), so there is no PR row to write. A commit cannot name its own
SHA, so commit 2 back-fills commit 1's SHA into the Plan row's **Result**, and the guardrail row's
**Result** carries its evidence and `commit 2` (the PR's second commit is unambiguous by the
two-commit shape). Every row below those stays ⬜.

**The changeset is not one of the variables.** Every node of every kind writes its own changeset in
4b, because a stack node is picked up by an implementer — or an agent — with none of this planning
conversation in context, and the changeset is the only carrier of the background, State A, State B,
the boundary, the inherited dependencies and the verification method. What the kind varies is the
**PRD** (fiction for a behaviour-preserving node), the **template** the changeset follows, and the
**contents of commit 2**. A node without a changeset is not a node; it is a diff somebody will have
to reverse-engineer from a branch name.

**Mixed-kind stacks are the normal case, not an exception.** The commonest shape here is a
behaviour-preserving node at the bottom (softening the ground), a bug fix above it, then the feature
nodes — and each of those three is planned by a different command. Do not let the stack's purpose
decide a node's kind.

**A node whose kind cannot be settled has the wrong boundary.** Two families in one diff — a
refactor that also fixes a bug, a migration that changes an error type — is a split, and splitting
costs nothing before pass 1. It is not merely tidiness: the moment a behaviour-preserving diff alters
an output, its baseline stops being a guardrail and becomes something that has to be edited, which
leaves nothing proving the move was safe.

### The matrix is the default routing, not a gate — recommend, then follow the developer

The kinds matrix is what to do **when nobody said otherwise**. The developer is in charge of the
code, so a workflow they name wins — but they are entitled to the consequence _before_ they choose
it, not at review. Two directions this arrives from:

1. **They name a workflow up front** — "plan every node with `/plan-red`", "skip the PRD on the
   feature node too", "no restructure changeset, just fix it in `/green`", "use
   `/plan-tdd-one-shot`", "no tests on n4, it is config".
2. **The request fits no listed kind** — a spike, a revert, a docs-only node, a proto / API-definition
   node, a dependency bump, a generated-code refresh. Resolve it with the family question first
   (_what does the diff do to observable behaviour?_); that answers most of them. If it still does
   not resolve, **propose** a workflow, say which kind's shape it borrows, and ask.

**The response shape** — the same one `/skip-tests` uses, because it is the same situation:

- **Both readings, one line each.** What the kind implies, what they asked for. No lecture.
- **The mechanical consequence, in terms of this stack** — which artifact goes missing, which gate
  disappears, what a later command will not find. Not "best practice": _"a Refactor node planned
  with acceptance tests has no restructure layout, so `/code-restructuring` has nothing to write a
  plan from and its `/green` becomes hand-editing"_, or _"a Feature node with no PRD leaves `/wrap-context-docs` with
  no product doc to fold its State B into"_.
- **A recommendation, and the nearest option that keeps the guardrail.** Recommended first:

  ```
  A. <the kind's default> — recommended, because <the consequence avoided>
  B. <their ask, with the guardrail preserved some other way>
  C. <their ask as stated> — <what is lost>
  ```

- **Then do what they decide.** A reaffirmed request is a decision, not a disagreement to
  re-litigate; say so once and proceed with the full ask. Write it into that node's `[wf]`
  rows — the rows and commands their workflow needs, in place of the preset's — and record
  it in that node's `## Decisions & Trade-offs` — what was traded and why — so the next reader sees a **choice**
  rather than an omission, and so `/validate-changes` does not report the missing artifact as a
  defect.
- **Per node, never per stack.** An override on n3 says nothing about n4. Ask again if they meant all
  of them.

**Prefer a command that already implements what they asked for** over improvising a workflow:

| They ask for                                                 | Use                                                                                                                                                                                                                                                                                                 |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| plan and red in one pass, no stack                           | `/plan-tdd-one-shot`                                                                                                                                                                                                                                                                                |
| every line this node changed covered, not just the new tests | `/green-100` as the command of that node's Green row, instead of `/green`                                                                                                                                                                                                                           |
| work driven by a roadmap / story tracker                     | `/story-red`                                                                                                                                                                                                                                                                                        |
| an epic with no page yet, to plan from a Stash page          | `/plan-stash-epic` first — it publishes the page this command then plans from                                                                                                                                                                                                                       |
| work driven by a Wix Stash page                              | this command with the Stash URL as input (Step 1, the profile's plan-source skill, `.agents/profile/tooling.md` § _Plan sources_); one item, no stack: `/stash-red`                                                                                                                                 |
| a fix for a reported defect                                  | `/reproduce`                                                                                                                                                                                                                                                                                        |
| a migration with no feature change                           | `/plan-tdd-migration`                                                                                                                                                                                                                                                                               |
| measure the test shape first, then rebalance                 | `/plan-test-rebalance`                                                                                                                                                                                                                                                                              |
| something thrown away once it has taught us the shape        | `/prototype` — **not a stack node.** Its files carry `HOLD: PROTOTYPE, DO NOT MERGE`, and every node this command opens is a mergeable PR in a registered stack. Run it _before_ planning, on a throwaway branch, and let what it teaches shape the decomposition; never `gh stack add` a prototype |
| tests disabled with documented FIXMEs                        | `/skip-tests` — last resort, needs approval, and it is about _existing_ tests, never a substitute for `## Verification`                                                                                                                                                                             |

**One thing is not a preference: `## Verification` exists either way.** A workflow swap changes
_how_ a node is proven, never _whether_ it is. If the workflow they chose produces no automated
proof, that is the **V4** case — write the procedure, capture the evidence, and take the consent
line. "No verification at all" is the single answer to come back on, and not as the planner's
opinion: a code change with no way to tell whether it worked is not an acceptable PR outcome in this
repo, and the node does not get a branch until it has one.

### Verification — every node, whatever its kind, or its branch is not cut

Tests are the guardrail wherever they can reach, and in this repo they almost always can. But a
node's proof is not always a test — and a node with **no** proof is not an acceptable PR, however
small its diff. So every node's changeset carries a `## Verification` section
(`pr-lifecycle/references/changeset.md` §9.5) naming the highest rung it reaches:

| Rung   | Method                                                                                                                                                                                                                                                                                                                                              | Typical node                      |
| ------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------- |
| **V1** | an executable test — **fail→pass** (acceptance, reproduction, new-contract) or **characterisation**: green before and after, valuable because it _would have failed_ had behaviour changed (preservation, baseline-gap, rebalance replacement). Name which shape; a characterisation test that claims to "fail first" is a section nobody can check | the default for every kind        |
| **V2** | a recorded baseline that must still hold, **where it demonstrably covers the code that moves**                                                                                                                                                                                                                                                      | refactor · mechanical migration   |
| **V3** | a deterministic command whose before- and after-output are recorded in the changeset                                                                                                                                                                                                                                                                | infra · toolchain · performance   |
| **V4** | a scripted manual procedure with recorded evidence, plus the developer's recorded consent                                                                                                                                                                                                                                                           | rare                              |
| **V5** | nothing                                                                                                                                                                                                                                                                                                                                             | **never — do not cut the branch** |

- **Pick the highest rung the node can reach, and name what blocks a higher one.** "This code has no
  tests" is not a blocker; it is the reason to write one. For a behaviour-preserving node that is the
  rhombus rule — coverage goes down a tier _before_ the code above it moves.
- **V2 is a claim about coverage, so prove it in the changeset.** Name the suites and what they
  cover. A green baseline over an untested file is a coincidence, not a guardrail — a V2 node that
  finds a gap writes the missing test (V1) for that gap first, in its own commit 2.
- **V4 is settled with the user, in Step 1, not discovered at 6e.** It carries
  `**Approved:** <who>, <date>`. Choosing an unautomated guardrail is a judgment about what the repo
  is willing to carry, which is the developer's call.
- **A node at V5 is not planned.** Do not cut its branch, do not submit a draft for it: report it in
  the Step 1 approval as a node whose proof is unsettled, and settle it.

### A systemic restructure / ground-softening node — always in this stack

When the issue sits in the seam **every** node builds on, or in a file more than one node has to
edit, it is **its own node in this stack**, placed immediately before the first node that needs it
(PR₁ when it is the ground the whole stack builds on). There is no "prerequisite PR off `$TRUNK`"
shape here — that would be a PR this command created that is **not** in the stack.

| Shape                                                                          | When                                         | Cost                                          |
| ------------------------------------------------------------------------------ | -------------------------------------------- | --------------------------------------------- |
| **Its own stack node**, placed immediately before the first node that needs it | always, when `/plan-pr-stack` is planning it | every node above it gets rewritten under them |

Landing it first is the stack's merge order, not a second stack. Present the placement and the
accepted breakage; the developer still approves whether to do the restructure at all (Step 1 / the
ground-softening ask) — they do not choose a PR outside the stack.

Its artifacts are the **Refactor / restructure** row of the kinds matrix above — `Type: Refactor`,
**no PRD**, the restructure changeset template
(`.agents/skills/pr-lifecycle/references/restructure.md`), a pass-2 commit that is
the plain-language layout (callers and hand seams included) plus the recorded baseline rather than
stubs and failing tests, and `/code-restructuring` as its `/green` — which writes the `plan.jsonl`,
checks and dry-runs it, and applies it in that one row. It has **no acceptance tests**: a behaviour-preserving change
has nothing new to accept, so its verification is **V2** — the recorded baseline must still hold
after `restructure apply`. Where that baseline does not reach what moves, the missing test is
written **first** (V1), in this node's own commit 2; that gap is the commonest reason a restructure
lands broken.

What is specific to a stack is not the artifacts but the **blast radius**:

**Its planning does not block the nodes above it, and its execution is allowed to break them.**
This is the part to get right, and it is deliberate:

1. Nodes above it are planned, stubbed and red-tested against the structure **as it is today** — the
   pre-restructure structure. Planning cannot wait for an execution that happens in `/green`, and
   planning against a layout nobody has produced yet is guesswork.
2. **When the restructure node greens, the nodes above it break.** Their stubs move, their imports
   move, their red tests fail differently. That is expected, accepted up front, and **not** a
   planning defect. Refactoring them is later-stage work.
3. Every affected node's changeset carries an **`## Inherited Restructure — expect rewrite`** section
   (template: `pr-stack/references/restructure-node.md` § _A restructure node_) naming the restructure node, what moves, and that the repair is
   that node's own follow-up commit.
4. Each successor's next `/pr-stack-rebase` surfaces the conflict, and **its repair is a new commit**
   in that node — never an amend of its planning or red commit, and never an edit to the restructure
   node from a successor branch.
5. A successor's red tests must still be red **for their own missing implementation** after the
   repair. One that went green in the repair was satisfied by the restructure, which means it was
   never testing that node's behaviour — raise it, do not pocket it.

Report the placement and the accepted breakage in the Step 1 decomposition approval.
Do not decide the restructure silently: it changes how much rework the stack costs.
