# `/yolo-pr-stack` — reports and rules

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## Subagent report format

```
## <stage> — n<k> #<PR>: ✅ done | 🔴 halted | ❓ question
model: <the family and version that ran this stage, with its effort>
rows: <k step ✅ evidence> · … (as committed in its [wf] lines)
head: <sha> (pushed: yes/no)
did: <≤5 bullets>
decided without review: <each row summary's Decided without review, one line each>
halted because: <only when 🔴 — the ⛔ row, its Result, and the options it lists>
question: <only when ❓ — the deferred-answer record's path; nothing built on it yet>
deferred answers: <every record this stage wrote or updated: path · kind · decision · asker | supervisor>
files left for a human: <stack-shared files not split, TODOs left, anything else>
```

The orchestrator reads only this, so a stage that finishes with "it seems to work" has not finished.

## Final report

The summary from the `pr-lifecycle` skill § _Summary_, for the whole stack: `/plan-pr-stack` Step 9's content
(including every node's guardrail under **Decided without review**), plus every stage report's
**Decided without review** lines, per node, plus the **pipeline table**, one row per node:

```
n1 #2401  ✅ done      G haiku·low  W+F sonnet·low (2 fix rounds)  worktree removed
n2 #2404  ✅ done      G sonnet·low W+F sonnet·med (1 fix round)   worktree removed
n3 #2402  🔴 stopped:F G sonnet·med W+F opus·low  — F: third push failing `test:it`   worktree kept at <path>
n4 #2403  ⏸ blocked:n3 (needs n3's behaviour)      never started
```

Then **Deferred answers**: one table for the whole run (`.agents/skills/behaviour-modifiers/references/yolo.md` § 4), the orchestrator's own records and every stage's, each with the stage's pick and the
orchestrator's review. Then every 🔴 with its ⛔ row and options under **⛔ Needs you**, every **blocked** node and what
unblocks it, the stack-shared files `[W]` declined to split, and the cascade verdict per layer. The
**sweep node** has its own row, then the backlog it took (code issues closed, TODOs closed) and the
TODO gate's table — under **⛔ Needs you** while unanswered, with the developer's answer per row once
given, and the pointer to `/merge-pr-stack` for landing. A node that is not ✅ is stated plainly — no
pipeline is "mostly done".

## Rules

- **Run `/plan-pr-stack` whole.** This command adds a mode; it removes nothing. 6e still verifies
  every node's guardrail, and a pipeline starts only after its node's planning rows are ✅ and
  commit 2 is pushed.
- **Each node's `[wf]` rows are what runs.** Its next row (the skill's grep) is its stage; ⛔ is a
  halted node. Re-grep before every row; a developer edit to the rows is honoured.
- **A worktree is created only after the planning worktree has left that branch** — never before 6g's
  checkout of the next node or Step 7's restore.
- **A node starts only when every dependency's Green row is ✅; one dependency still in `[G]`
  holds it back.** Wave 1 first; later waves as
  their predecessors' `[G]` stage reports, not when their red commit lands.
- **Stages run in row order: G → W → F.** `[G]` and `[W]` are separate fresh subagents; `[F]` **continues
  `[W]`'s agent** rather than starting another. The next stage starts on the previous one's
  report, never in parallel with it. The orchestrator chains them; subagents do not spawn the next.
- **Model and effort by the changeset's complexity score, always both.** On Claude Code `[G]` runs
  Haiku (low → xhigh) up to Sonnet · medium, `[W]` Sonnet · low up to Opus · medium, `[F]` inherits
  `[W]`'s agent. **On Cursor only the GLM and Composer families may be used**: Haiku-sized stages
  run Composer, Sonnet/Opus-sized stages run GLM (`inherit`), efforts unchanged; in **cursor agent offload** (`#cursor-subagent`, `#glm`, or `#coder` for a Coder workspace) every stage's work runs on the
  Cursor agent (`COMPOSER_MODEL` or `glm-5p3-flash`), driven by the smallest allowed subagent (Sonnet · low on Claude Code,
  GLM · low on Cursor). **Announce one line to the user at each subagent start** (node, stage,
  model · effort, why) and record it in the ledger.
- **Resume reads the rows, then the evidence.** A stack that is partly done restarts each node at its first
  unfinished row; nothing done is redone, nothing unseen is trusted, and the status table shows the
  evidence behind every row.
- **Cursor agent offload only on request** — the user's words, `#cursor-subagent`, `#glm`, or `#coder`. The
  orchestrator owns the host (Cursor agent install and login guidance, warm-up, restarts); drivers
  never start, stop or provision it.
- **Bind by prompt, verify by git.** A subagent confirms its toplevel and branch before writing, and
  the orchestrator confirms the head SHA is pushed before it starts the next stage.
- **Concurrency cap 3** by default, stated at the decomposition question.
- **A halt is local.** It stops that node and blocks only the nodes that need it. It keeps its
  worktree. Pass 2 and every unrelated pipeline carry on.
- **Remove a worktree only when its PR is green and nothing is unpushed.** Never delete a branch.
- **No cascade, no `gh stack sync` / `rebase` from a pipeline worktree**, and no `#automerge` comment
  from anywhere in this command; `#skipreview` only through a node's Approve. **`#automerge` in the
  request is merge intent**: each node's `[F]` ends with `/yolo`'s Land (`merge-async`, that PR only,
  predecessors merged, every check green). Without it, report the stack as ready and point at
  `/merge-pr-stack`.
- **Reserve a sweep node, plan it after the pipelines drain.** No code issue the stack added or
  reopened exits it; the sweep node closes them all or halts. Open TODOs halt the stack for the
  developer, and each one is _continue_ or _defer_ — never silently left, never deferred for them.
- **One interview, then `#yolo`.** Ask everything foreseeable up front and close with acceptance.
  After that, every question is a deferred answer, a stage's question is relayed to the
  orchestrator, and both versions are kept in the record.
- Never use `--no-verify`. Never amend.

## Related

**Commands**: `/plan-pr-stack` (the whole of planning and both passes; writes each node's `## Workflow`; scores each changeset's `Complexity`), `/yolo`
(the single-branch runner whose loop, halts and Approve this reuses), `/next`, `/green`,
`/code-restructuring`, `/pr-wrap`, `/fix-pr`, `/pr-stack-rebase`, `/add-to-pr-stack`, `/analyze-code-issues`, `/abandon-worktree`, `/fix-pr-stack`, `/merge-pr-stack`
**References**: `.agents/skills/pr-lifecycle/SKILL.md` (the `[wf]` rows, presets, step contract, halts, summary)
**Skills**: `behaviour-modifiers` (`#yolo`, `#ask`, the relay), the profile's offload and remote-workspace skills (`.agents/profile/tooling.md` § _Implementation offload_, § _Remote workspaces_), `deferred-work` (record formats, the bar for deferring), `pr-stack` (`.agents/skills/pr-stack/SKILL.md`) —
`.agents/skills/pr-stack/references/worktrees.md` § _Delete a temporary worktree as soon as its branch is pushed_,
`.agents/skills/pr-stack/references/green-waves.md` § _Order inside a green wave_
