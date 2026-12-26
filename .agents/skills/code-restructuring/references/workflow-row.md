# Workflow row, prerequisite run and offload

## Workflow row

`/code-restructuring` follows the step contract in `.agents/skills/pr-lifecycle/SKILL.md`.
It owns both rows of the restructure preset and runs them in order, closing each before it starts the
next:

| Row                                                                                                       | Steps here | Result on ✅                                                                                   |
| --------------------------------------------------------------------------------------------------------- | ---------- | ---------------------------------------------------------------------------------------------- |
| **Plan** — restructure changeset in plain language: target layout, callers, hand seams; recorded baseline | 1–4        | the baseline counts and the commit holding the changeset (`312/312 green, 41 moves @ abc1234`) |
| **Restructure** — write `plan.jsonl`, check and dry-run it, apply, baseline still green                   | 0, 5–8     | baseline vs after and the apply commit (`312 → 312 green @ def5678`)                           |

**Row TODOs** — each row seeds its own:

- Plan: green baseline recorded, with coverage (1) · code issues read (1.5) · dead code removed (2) ·
  seams mapped, in dependency order (3) · callers and hand seams listed (3.5) · changeset written, with its
  doc hits as Wrap-row TODOs (4)
- Restructure: executor built (0) · snapshot taken, `plan.jsonl` written from the layout (5–6) ·
  check and dry run clean, the plan corrected where they failed (7) · plan applied, baseline still
  green, visibility report reviewed (7) · hand seams edited (7) · resolved code issues and the spent
  plan deleted, changeset closed (8)

**The Plan row says _what_ moves; the Restructure row says _how_.** The Plan row writes the target
layout in plain language — every file and symbol that moves, from where to where, in dependency
order; the callers per package; the hand seams no operation reaches — and records the baseline. It
writes no `plan.jsonl`, and it runs no `restructure check --deep`, no dry run and no separate
coverage run. The Restructure row writes `plan.jsonl` from that layout, runs `restructure check` and
a dry run, corrects the plan where they fail, and applies it — all in one row. The reason is cost: on a
real stack (`#mh-node-out`), `check --deep` and the dry run each took about 21 minutes per node for a
34-operation plan, and the row that applies the plan must run the dry run again anyway. **The trade-off, accepted
by the developer:** nobody reviews the operations before they run. The dry run inside the
Restructure row and the recorded baseline are the guard.

Run as a feature changeset's _Restructure Prerequisite_ — named in its `## Prerequisites` (see the `deferred-work` skill) and invoked by `/green` **step 0.5**, before any implementation — it is part of that
changeset's Green row and closes no row of its own. The branch is then red by design; `.agents/skills/code-restructuring/references/baseline.md` § _1. Establish a green baseline — before touching anything_ holds the known-red carve-out.

The choices this skill puts to the developer — the dead code to delete (step 2), the caller-churn
option and the outliers (steps 3–4), the hand-edited unused imports (step 7) — are made by the row
and recorded in `## Decisions & Trade-offs` as well as the summary. Halts, beyond the skill's: a red
baseline outside the known-red carve-out (step 1), a known-red test that went green (step 1), a
split the vocabulary cannot express (_When this skill is the wrong tool_), a baseline that does not
hold after the apply (step 7).

## Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

With `#cursor-subagent` (or `#composer`), `#glm`, or `#coder` in the request, this command's work is done by the Cursor
agent (`agent -p`), driven by the smallest allowed subagent (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred) — the
profile's offload skill (`.agents/profile/tooling.md` § _Implementation offload_), stage G (with the `/code-restructuring` command in place of `/green`), with the
skill's **row consent**. `#composer` uses `COMPOSER_MODEL`; `#glm` uses `glm-5p3-flash`; `#coder` runs on a Coder workspace (`coder-remote` skill) and implies `#glm`. The main agent readies the host (guiding the user through a missing Cursor agent
CLI or login), runs the preflight, briefs the driver, reports a halt — the row's ⛔, written, committed and pushed by the Cursor agent — in its
end-of-turn summary, and verifies the result. Every step of this skill still runs; only who types changes. Under `/yolo-pr-stack` a Refactor node's `[G]` stage is exactly this.
Only on request — never chosen on the agent's own initiative. Every modifier this skill honours,
`#yolo` included, is defined once in the `behaviour-modifiers` skill
(`.agents/skills/behaviour-modifiers/SKILL.md`).

## Related

**Commands**: `/analyze-code-issues` (mandatory targeting pass), `/green` (runs this as a
prerequisite at step 0.5), `/plan-red`, `/plan-pr-stack`, `/wrap-context-docs`
**Skills**: `analyze-code-issues` (`.agents/skills/analyze-code-issues/SKILL.md`),
`deferred-work` (`.agents/skills/deferred-work/SKILL.md`)
