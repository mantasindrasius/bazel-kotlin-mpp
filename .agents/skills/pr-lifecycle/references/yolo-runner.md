## YOLO — every `[wf]` row, then `#skipreview` [→ `#automerge` | `merge-async`]

`/yolo` drives a changeset to a PR that is green, worked through by the bots and approved through
`#skipreview` — **ready to merge, not merged**. With merge intent in the invocation it also lands
it. It is the runner in `.agents/skills/pr-lifecycle/references/runners.md` § _Runners_; this file
adds the loop's own rules, and `.agents/skills/pr-lifecycle/references/yolo-approve-land.md` holds the
two post-wrap procedures only `/yolo` runs — Approve and Land. Like every post-wrap procedure they
are never `[wf]` rows and carry no TODO
(`.agents/skills/pr-lifecycle/references/runners.md` § _Post-wrap_): their state is read from GitHub on every run.

**`/yolo` implies `#yolo`, from its first row to its last**
(`.agents/skills/behaviour-modifiers/references/yolo.md`). No question is asked at any point. Every one becomes a deferred answer that
the run picks, builds on and lists, and every tool output is bounded so no permission prompt stalls
the run. `/yolo #ask` lets it ask instead.

**Merge intent** is `#automerge`, as the `behaviour-modifiers` skill defines it
(`.agents/skills/behaviour-modifiers/SKILL.md` § _#automerge — merge intent_: what counts, what it
authorizes, what it never waives). This procedure does not redefine it. With it, this PR lands
through **Land** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_) once
Approve holds.

## The loop

Repeat until every row is ✅ or ➖, or a row halts ⛔:

1. **Grep the rows** before every row (the skill's one-liners). After the wrap, read them from the
   PR body, or from the wrap commit's message until a PR exists (step 1 _After the wrap_ of the
   step contract).
2. **Take the next row** (the skill's next-row grep) and run its command in full — `/yolo` adds no step
   and removes none — with the row's tags plus this invocation's tags, `#yolo` among them. Planning
   rows included: a requirements interview asks nothing. Each of its questions is a **Product**
   deferred answer, and `/yolo` is the top of the chain, so it picks its own recommendation.
3. **A ⛔ row ends the loop.** On the first pass, a row already ⛔ is run only when this invocation
   carries the developer's answer to it; otherwise the run stops on it. A row that halts during this
   run stops the run. A halt means **no `#skipreview`**.
4. **Verify before moving on.** The row must read ✅ or ➖ in the committed rows, with evidence
   in **Result**. A row left ⏳ is a halt: write it ⛔ with what is missing — its open TODOs stay
   open, and the next run resumes it at the first one.

### Decisions the invocation hands to the agent

- **An oversized, non-fluent test file the PR grew** (`/pr-wrap` step 4). Interactively the
  developer chooses between migrating it in this PR and handing it to a migration PR; under `/yolo`
  the PR's share of the file decides — lines this PR added or changed ≥ one third of the file's
  lines at the merge-base → migrate here, below → a `**Priority:** 1` record and no rewrite
  (`.agents/skills/testing/references/fluent-style.md` § _When a PR grows an oversized, non-fluent
  test file_). The decision and both numbers go in the report.

### Halts no invocation can pre-approve

Each is a boundary a step command sets on purpose. `/yolo` never answers it for the developer, and
`#yolo` does not turn it into a deferred answer. The row (or post-wrap procedure) halts ⛔ and the run ends without
`#skipreview`:

- **Nothing red** — the green row found no failing tests.
- **A deferral of planned scope.** A blanket invocation is not the developer's word on it.
- **Stack gates** — an ancestor stub, a leak in `origin/<base>..HEAD`, unplanned deletions, or
  validation gaps against the plan (the wrap row names the earlier row in **Result**).
- **⛔ unrecorded deferrals** found by the wrap row.
- **A code issue this PR added that will not close** after two fix attempts. It is never filed as
  debt to let the run finish.
- **Tests or type-check still red** when no quality fix exists. The answer is never a workaround.
- **`/fix-pr`'s own halts** — a flaky or infra check needs a retrigger (never retrigger
  unprompted); the same check fails on a **third** consecutive push; a fix for one failure keeps
  causing another.
- **A dirty start** — uncommitted tracked changes unrelated to this changeset, a detached HEAD, a
  `master` / `main` branch, or a PR that is merged or closed (use `/follow-up-branch`).

## After the rows — post-wrap

Once every row is ✅ or ➖ (the last is Wrap, which opened the PR ready), run, in order and without
writing a row or a TODO for any of them:

1. **`/fix-pr`** in full, with this invocation's tags, until its exit condition holds on the head
   SHA (and its Step 7 readiness check passed).
2. **Approve** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Approve_).
3. **Land** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_), only with merge intent.

A halt in any of them ends the run like a row halt — no `#skipreview` — and is reported under
**⛔ Needs you** in the summary, since there is no row to write it into. A re-run starts the
post-wrap again from `/fix-pr`; each procedure finds on GitHub what is already done.

## Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

With `#cursor-subagent` (or `#composer`), `#glm`, or `#coder` in the request, the implementation rows — those run with
`/green`, `/green-100`, `/code-restructuring`, `/pr-wrap`, `/fix-pr` — are run by the Cursor agent
(`agent -p`), driven by the smallest allowed subagents (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred): the profile's
offload skill (`.agents/profile/tooling.md` § _Implementation offload_). `#composer` uses `COMPOSER_MODEL`; `#glm` uses `glm-5p3-flash`;
`#coder` runs on a Coder workspace (`coder-remote` skill) and implies `#glm`. What changes:

- **Stays with the main agent**: readying the host (`cursor-agent.sh ensure <host>`, guiding the
  user through a missing Cursor agent CLI or login), re-grepping the rows between rows,
  planning rows, any stack cascade a split needs (run after the Wrap row closes, before the next
  row starts), and the **Approve** and **Land** procedures.
- **Offloaded**: each implementation row, one stage per row (G for green, W for wrap, F for the post-wrap `/fix-pr`;
  F resumes W's session). The driver's ✅ is verified against the committed row (F: the head SHA)
  and the checks before the loop moves on.

- **Questions**: the Cursor agent cannot ask either. It records the deferred answer, and its driver
  relays it to the main agent unchanged (`behaviour-modifiers/references/yolo.md` § 2). The main
  agent is the supervisor that answers or refines it.

Every row's command still runs in full, and every halt above is still a halt. Each stage takes the
skill's **row consent**: a halt comes back as the row's ⛔, written, committed and pushed by the
Cursor agent, and ends the loop as any halt does. Only on request —
never chosen on the agent's own initiative.
