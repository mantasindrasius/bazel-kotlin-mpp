# `/yolo-pr-stack` — resume mode

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## Resume mode — a stack that is already partly done

Run this command at a stack that already exists — the user gives an epic (`#<n>` or URL), a PR in the
stack, the stack slug, or says "resume" while a stack branch is checked out — and it does **not**
re-plan. It reads where every node actually stands and starts each node at the first stage it has not
finished. Nothing that is already done is redone, and nothing is trusted that cannot be seen.

**Evidence, not memory.** A ledger file in the scratchpad is a _hint_ at what happened; git, GitHub and
CI are the truth. If they disagree, the evidence wins and the final report names the disagreement.

### Step R1 — locate the stack and its edges

`gh stack view` for topology; the epic's `kind: dependency` block and each node's changeset
`### Green wave` for dependencies (the same source Dispatch uses); the changeset at each branch head
(`git show origin/pr-<k>-<slug>:<path>`, or the wrapped docs if it is already gone from `1-WIP/`),
and its `[wf]` rows. A branch with no registered stack is not a stack: stop and say so.

### Step R2 — derive each node's status

Read-only, from the orchestrator, one node at a time. **The node's `[wf]` rows name its stage**:
the next row, by the `pr-lifecycle` skill's next-row grep — **after setting aside any row after
Wrap** (PR, Checks and threads, Approve, Land) that a node planned under the old workflow still
carries, open or not. Those are not stages; a node whose rows up to Wrap are done is post-wrap and
the table below reads it from GitHub. Being read-only, R2 only sets them aside, and a node whose PR body still
carries one is **never `done`**: it is `F`, so its `[F]` runs `/fix-pr`, whose Step 0 makes an open
legacy plan-page publish and then deletes the rows (step contract, step 2 _Rows after Wrap_). The evidence then confirms it, and
where the two disagree the evidence wins. **First row that matches wins:**

| Evidence on the node                                                                                                                                                                                                                   | Status         | Starts at                                                                                                                                            |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| PR merged                                                                                                                                                                                                                              | `landed`       | nothing — counts as delivered. If a successor is still based on its branch, say `/repoint` or `/fix-pr-stack` is needed; this command does not do it |
| A row is ⛔                                                                                                                                                                                                                            | `halted:<row>` | nothing, unless this invocation carries the developer's answer to that halt — then that row's stage                                                  |
| Every `[wf]` row ✅ / ➖ (changeset wrapped from `1-WIP/`), no legacy row after Wrap left in the PR body, PR ready, every check terminal-green and every thread addressed **on the current head SHA**, `#skipreview` approval standing | `done`         | nothing                                                                                                                                              |
| Every row is done (Wrap ✅, PR ready) but a legacy row after Wrap is still in the PR body, a check is red or running, a thread is open, or no `#skipreview` approval stands on the head — post-wrap state, read from GitHub            | `F`            | `[F]`                                                                                                                                                |
| First open row is the Wrap row; the Green row is ✅ and its commits are pushed                                                                                                                                                         | `W`            | `[W]`                                                                                                                                                |
| First open row is the Green row; commits exist after the red commit, tests **still red**                                                                                                                                               | `G:resume`     | `[G]`, told what exists                                                                                                                              |
| First open row is the Green row; nothing after the red commit                                                                                                                                                                          | `G`            | `[G]`                                                                                                                                                |
| First open row is a planning row (Plan, Red, Preservation tests), its PR exists                                                                                                                                                        | `plan:pass2`   | pass 2 for this node (6a–6g)                                                                                                                         |
| No branch or PR yet                                                                                                                                                                                                                    | `plan:pass1`   | `/plan-pr-stack` from the step that creates it                                                                                                       |

**The Green row** is the row that implements the node — _Green_, _Restructure_, _Migrate_ or
_Implement_ in the presets, whatever its command (`/green`, `/green-100`, `/code-restructuring`,
`/plan-tdd-migration`). A changeset with no `[wf]` rows is backfilled by the node's first row command
(step contract, step 2); the orchestrator derives the stage from the evidence alone and says so.

**"Tests green" comes from CI first.** A terminal-green test check on the head SHA is the evidence, and
it costs nothing. With no usable CI result (no run on that SHA, still running, only lint ran), probe
instead: create the node's ephemeral worktree (`references/yolo-pipeline-stages.md` § _0 — Ephemeral worktree_) and run the commands in its changeset's
`## Verification` for the packages it owns. Keep that worktree if the node goes on to `[G]` or `[W]`;
remove it if the node turns out `done`. A node whose Green row reads ✅ but whose tests are red on the
head is `G:resume` — the evidence wins, and the report names the disagreement. A node with **commits
after the red commit but no CI and no probe result** is `G:resume`, never `W` — a green row that
finds nothing red halts, so a wrong `W` is cheaper than a wrong `G`, and a wrong guess in either
direction is not acceptable; probe.

A branch **pinned** by another worktree is `stopped:0` (somebody is working on it), exactly as in `references/yolo-pipeline-stages.md` § _0 — Ephemeral worktree_.

### Step R3 — show the table, then dispatch

Print one table: node, PR, status, the evidence that decided it (a SHA, a check name, a thread count),
the complexity score, and the stage it starts at. Then run Dispatch as normal, with these changes:

- A node's **ledger row begins at its derived stage**, not at `queued`. `G:resume`, `W` and `F` rows
  start at that stage's subagent; a node ahead of the others never waits for them.
- A dependency counts as **delivered** when its Green row is ✅ — status `W`, `F`, `done` or `landed`.
- Each stage brief for a resumed node adds the facts the stage needs and says: **re-verify, do not
  redo.** A row that ended with TODOs open resumes at its first open TODO. `G:resume` gets the head SHA, the commits after red and the tests still failing, and builds on
  them. `W` re-runs its own validations rather than trusting that green was proven. An `[F]` with no
  `[W]` agent to continue is a **fresh** agent, sized by `[W]`'s row, that first reads the diff and the
  changeset.
- **Nodes with `plan:` statuses are planned first**, by the orchestrator, because pass 2 is
  bottom-up and runs in the planning worktree. The implementation pipelines of nodes already past
  red start alongside, as in the ordinary command — planning never waits on them and they never wait
  on it.
- If the stack already has its **sweep node**, it is an ordinary node with these statuses. If not, it is
  reserved and planned at the tail after the pipelines drain, as usual. The TODO gate lists only TODOs
  with no recorded decision; a TODO that already carries a `defer` consent line is not listed again,
  and the developer's answers carried by this invocation are applied first.
- Where the evidence is ambiguous (a probe that fails to run, a head that moved while reading), that
  node is not started: it goes in the final summary under **⛔ Needs you** with what was read.
  Every other node carries on. Do not stop to confirm the table.

The rest of the command — what the invocation decides, halts, the completion gate, the sweep — is
unchanged.
