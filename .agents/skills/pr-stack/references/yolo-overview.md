# `/yolo-pr-stack` — what it adds to `/plan-pr-stack`, and the one interview

## YOLO PR Stack — `/plan-pr-stack`, and every ready node implemented while pass 2 keeps going

`/yolo-pr-stack` is `/plan-pr-stack` with one extra mode in **pass 2**. Run
`.agents/commands/plan-pr-stack.md` end to end — interview, decomposition question, pass 1, pass 2
with its per-PR guardrail verification, the completion gate — and add the **pipeline** below at the
two points named in `references/yolo-pipeline-dispatch.md` § _Hooks into pass 2_. Nothing in `/plan-pr-stack` is skipped, shortened or
relaxed. The pipeline only runs the rows each node's changeset already lists after its planning
rows.

**A Stash page as the input** works as it does for `/plan-pr-stack` (its Step 1, the
profile's plan-source skill, `.agents/profile/tooling.md` § _Plan sources_): the planning reads and verifies the page, and the Plan publish is
a TODO in each node's changeset. The ready publish is not a TODO: each node's `[W]` stage makes it,
`/pr-wrap` step 9 right after it readies the draft, so the page shows each node ready for review
once GitHub does, and reconciles the merged ones. `[F]` publishes nothing.

**Each node's changeset decides what runs on it.** Its `[wf]` rows
(`.agents/skills/pr-lifecycle/SKILL.md`) list the node's rows; `/plan-pr-stack` closes
the planning ones, and the pipeline runs every row after them, in order, exactly as `/yolo`
(`.agents/commands/yolo.md`) would on that branch — re-grepping the rows before every row, then
the post-wrap `/fix-pr` and `/yolo`'s **Approve** (`#skipreview`). With merge intent (`#automerge` in the
request, or the developer's words) it then runs `/yolo`'s **Land** on that node — `merge-async`, this PR
only, once its predecessors have merged (`references/yolo-completion.md` § _Landing — with merge intent, each node as it goes green_); without it, the stack lands later through
`/merge-pr-stack`. It
is run **row by row, one subagent per stage**, rather than as one
`/yolo` subagent per node, because the sizing rubric (`references/yolo-sizing.md`) gives the green row and the wrap row
different models and lets the post-wrap `/fix-pr` inherit the wrap agent's context — one `/yolo` agent would
run every row on a single model.

```
pass 2 closes PRₖ's planning rows (commit 2 pushed) → moves on to PRₖ₊₁
        └─ PRₖ ready? ──► ephemeral worktree ──► [G] Green row ──► [W] Wrap row ──► [F] post-wrap: /fix-pr · Approve ──► worktree removed
                                                   [G] and [W]+[F] = background subagents; [F] continues [W]'s agent, model sized to the node
```

```
pipelines drain → cascade → collect the stack's open TODOs + code issues → plan the SWEEP node (tail) → its pipeline
                                                                              └─ TODOs still open ──► ⛔ halt: continue the stack | defer, per TODO
                                          → stack reported ready; landing is /merge-pr-stack (merge-async)
```

The orchestrator is the session running pass 2. It owns the worktrees, picks each subagent's model,
starts the next stage when the previous one reports, runs the planning interview, and is the
**supervisor** of every stage. Subagents cannot ask the user anything, and under the step contract
no row's command asks. A row that needs the developer's word **halts** ⛔ (`.agents/skills/pr-lifecycle/SKILL.md` § _Halts_), the subagent reports 🔴, and that node stops. A row with a question ends its stage with
`❓ question`, and the orchestrator answers it (_Questions from a stage_).

## Section map

Every section of `/yolo-pr-stack`, and the file that holds it (all in `.agents/skills/pr-stack/references/`). A section named without a file in these references is located here.

| Section                                                                          | File                        |
| -------------------------------------------------------------------------------- | --------------------------- |
| What it adds to `/plan-pr-stack`; What stays interactive; Questions from a stage | `yolo-overview.md`          |
| Resume mode (Step R1–R3)                                                         | `yolo-resume.md`            |
| Sizing every subagent; Announce the choice                                       | `yolo-sizing.md`            |
| Hooks into pass 2; Dispatch; Ledger                                              | `yolo-pipeline-dispatch.md` |
| The pipeline per ready node (step 0, binding, Stage G, W, F, step 3)             | `yolo-pipeline-stages.md`   |
| Models on Cursor; Cursor agent offload                                           | `yolo-cursor-offload.md`    |
| The completion gate; Landing; What invoking decides                              | `yolo-completion.md`        |
| The sweep node                                                                   | `yolo-sweep.md`             |
| Subagent report format; Final report; Rules; Related                             | `yolo-reports.md`           |

## What stays interactive — one interview, then `#yolo`

The planning interview is the user's input, and it is the **only** time this command asks. Ask
**ahead**: the interview covers `/plan-pr-stack` Step 1 (requirements, the kind per slice, the
decomposition question with the concurrency cap, the host and the sweep node) **and every question
the run can foresee** asking later. That means a ground-softening restructure you would propose, a
routing that departs from the kind matrix, any slice that can only reach V4 verification (its
consent cannot be deferred), naming the user sees, an API shape between nodes, the migration
steps a migration tag in the request makes the stack take (`/plan-pr-stack` Step 1, _A migration
tag in the invocation_), and which of two behaviours wins (`behaviour-modifiers/references/yolo.md` § 1, _Ask everything you can ahead of
time_).

**Close the interview by asking for acceptance.** Show the settled answers in one block, one line
per decision, and ask the developer to accept or correct them. That is the last question. From the
moment they accept, the run is under **`#yolo`**:

- No further question to the developer, from the orchestrator or any stage. Each one is a deferred
  answer (`.agents/skills/deferred-work/references/deferred-answer-record.md`).
- The orchestrator's own questions during pass 1, pass 2 and the sweep's planning have no
  supervisor. It picks its recommendation and records it.
- A stage's question is relayed to the orchestrator (_Questions from a stage_, below).
- Every tool output is bounded (`behaviour-modifiers/references/yolo.md` § 3), in the orchestrator and in
  every stage.
- Halts that ask for the developer's word stay halts: a deferral of planned scope, the TODO gate,
  V4 consent the interview did not settle.

With `#ask` in the request, the questions after acceptance go to the developer instead, batched
(`behaviour-modifiers/references/yolo.md` § _#ask_).

Each node's guardrail is verified in pass 2's 6e and listed in the final summary under **Decided
without review**. A pipeline starts on a node whose guardrail rows are ✅. A guardrail that would
not hold has already halted that node ⛔.

### Questions from a stage — the orchestrator supervises

A stage that would ask writes the deferred-answer record, finishes and pushes whatever does not
depend on the answer, and reports `❓ question` with the record's path. Its ledger row reads
`<stage>:question`. The profile's offload driver relays its Cursor agent's question the same way
and never answers it. The orchestrator then:

1. **Reads the record** and decides with what the stage cannot see: the developer's interview
   answers, the other nodes' changesets, the epic. It decides **Answered** (one of the stage's
   options) or **Refined** (options rewritten, its own recommendation picked).
2. **Announces it** in one line, like a stage start:
   `❓ n3 #2402 [G] caption-store → refined: c) sidecar file — n5 reads the same store`.
3. **Continues the same agent** with `SendMessage`, carrying the _Supervisor review_ section
   verbatim. The stage pastes it into the record, commits it with the work that follows, and carries
   on. The asked and the reviewed versions both stay in the record.
4. When the same question reaches it from **several nodes**, it answers once and sends that answer
   to each of them, each record citing the first.

A question never stops pass 2 or another node. Only the asking node waits, and its dependents wait
as they would for its `[G]`.
